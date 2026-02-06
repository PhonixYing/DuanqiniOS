//
//  CloudKitManager.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import Foundation
import CloudKit
import CryptoKit

final class CloudKitManager: NSObject {
    static let shared = CloudKitManager()

    let container: CKContainer
    let privateDatabase: CKDatabase
    let sharedDatabase: CKDatabase

    private let recordNameKey = "duanqin.checkin.recordName"
    private let shareRecordNameKey = "duanqin.checkin.shareRecordName"
    private let safeWindowKey = "duanqin.checkin.safeWindowHours"
    private let hardTimeoutKey = "duanqin.checkin.hardTimeoutDays"
    private let pausedKey = "duanqin.checkin.paused"
    private let allowConcernKey = "duanqin.checkin.allowConcern"
    private let showAmberKey = "duanqin.checkin.showAmber"
    private let observerNameKey = "duanqin.checkin.observerName"
    private let delegateNameKey = "duanqin.checkin.delegateName"
    private let shareAliasKey = "duanqin.checkin.shareAlias"
    private let shareExpiresKey = "duanqin.checkin.shareExpires"
    private let sharePinKey = "duanqin.checkin.sharePin"

    private override init() {
        container = CKContainer.default()
        privateDatabase = container.privateCloudDatabase
        sharedDatabase = container.sharedCloudDatabase
    }

    func updateStatus(_ status: CheckInStatus) async throws {
        cacheStatus(status)
        _ = try await upsertRecord(status: status, pinHash: status.sharePin.isEmpty ? nil : Self.hashPin(status.sharePin))
    }

    func prepareShare(for status: CheckInStatus) async throws -> CKShare {
        cacheStatus(status)
        let pinHash = status.sharePin.isEmpty ? nil : Self.hashPin(status.sharePin)
        let record = try await upsertRecord(status: status, pinHash: pinHash)
        if let existing = try await fetchShare() {
            return existing
        }
        let share = CKShare(rootRecord: record)
        share[CKShare.SystemFieldKey.title] = "心安通道" as NSString
        share.publicPermission = .readOnly

        try await save(records: [record, share])
        UserDefaults.standard.set(share.recordID.recordName, forKey: shareRecordNameKey)
        return share
    }

    func fetchSharedStatuses() async throws -> [ObserverStatus] {
        let query = CKQuery(recordType: "CheckInStatus", predicate: NSPredicate(value: true))
        return try await withCheckedThrowingContinuation { continuation in
            var results: [ObserverStatus] = []
            let operation = CKQueryOperation(query: query)
            operation.recordMatchedBlock = { _, result in
                switch result {
                case .success(let record):
                    if let status = ObserverStatus(record: record) {
                        results.append(status)
                    }
                case .failure:
                    break
                }
            }
            operation.queryResultBlock = { result in
                switch result {
                case .success:
                    continuation.resume(returning: results)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
            self.sharedDatabase.add(operation)
        }
    }

    func generatePin() -> String {
        String(format: "%04d", Int.random(in: 0...9999))
    }

    func updateCheckInOnly(date: Date) async throws {
        let recordID = currentRecordID()
        let record = CKRecord(recordType: "CheckInStatus", recordID: recordID)
        let defaults = UserDefaults.standard
        record["lastCheckIn"] = date as NSDate
        record["safeWindowHours"] = (defaults.integer(forKey: safeWindowKey) == 0 ? 72 : defaults.integer(forKey: safeWindowKey)) as NSNumber
        record["hardTimeoutDays"] = (defaults.integer(forKey: hardTimeoutKey) == 0 ? 7 : defaults.integer(forKey: hardTimeoutKey)) as NSNumber
        record["paused"] = defaults.bool(forKey: pausedKey) as NSNumber
        record["allowConcernRequests"] = defaults.bool(forKey: allowConcernKey) as NSNumber
        record["showAmberToObserver"] = defaults.bool(forKey: showAmberKey) as NSNumber
        record["observerName"] = (defaults.string(forKey: observerNameKey) ?? "父母") as NSString
        record["delegateName"] = defaults.string(forKey: delegateNameKey) as NSString?
        record["shareAlias"] = (defaults.string(forKey: shareAliasKey) ?? "我的状态") as NSString
        if let expires = defaults.object(forKey: shareExpiresKey) as? Date {
            record["shareExpiresAt"] = expires as NSDate
        }
        if let pin = defaults.string(forKey: sharePinKey), !pin.isEmpty {
            record["pinHash"] = Self.hashPin(pin) as NSString
        }
        _ = try await save(record: record)
    }

    static func hashPin(_ pin: String) -> String {
        let digest = SHA256.hash(data: Data(pin.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    private func upsertRecord(status: CheckInStatus, pinHash: String?) async throws -> CKRecord {
        let recordID = currentRecordID()
        let record = CKRecord(recordType: "CheckInStatus", recordID: recordID)
        record["lastCheckIn"] = status.lastCheckIn as NSDate
        record["safeWindowHours"] = status.safeWindowHours as NSNumber
        record["hardTimeoutDays"] = status.hardTimeoutDays as NSNumber
        record["paused"] = status.paused as NSNumber
        record["allowConcernRequests"] = status.allowConcernRequests as NSNumber
        record["showAmberToObserver"] = status.showAmberToObserver as NSNumber
        record["observerName"] = status.observerName as NSString
        record["delegateName"] = status.delegateName as NSString?
        record["shareAlias"] = status.shareAlias as NSString
        record["shareExpiresAt"] = status.shareExpiresAt as NSDate?
        if let pinHash {
            record["pinHash"] = pinHash as NSString
        } else {
            record["pinHash"] = nil
        }
        return try await save(record: record)
    }

    private func fetchShare() async throws -> CKShare? {
        guard let recordName = UserDefaults.standard.string(forKey: shareRecordNameKey) else {
            return nil
        }
        let recordID = CKRecord.ID(recordName: recordName)
        let record = try await fetch(recordID: recordID)
        return record as? CKShare
    }

    private func currentRecordID() -> CKRecord.ID {
        if let name = UserDefaults.standard.string(forKey: recordNameKey) {
            return CKRecord.ID(recordName: name)
        }
        let name = "checkin-\(UUID().uuidString)"
        UserDefaults.standard.set(name, forKey: recordNameKey)
        return CKRecord.ID(recordName: name)
    }

    private func save(record: CKRecord) async throws -> CKRecord {
        try await withCheckedThrowingContinuation { continuation in
            privateDatabase.save(record) { saved, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let saved {
                    continuation.resume(returning: saved)
                } else {
                    continuation.resume(throwing: CKError(.internalError))
                }
            }
        }
    }

    private func save(records: [CKRecord]) async throws {
        try await withCheckedThrowingContinuation { continuation in
            let operation = CKModifyRecordsOperation(recordsToSave: records, recordIDsToDelete: nil)
            operation.savePolicy = .changedKeys
            operation.modifyRecordsResultBlock = { result in
                switch result {
                case .success:
                    continuation.resume()
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
            self.privateDatabase.add(operation)
        }
    }

    private func fetch(recordID: CKRecord.ID) async throws -> CKRecord {
        try await withCheckedThrowingContinuation { continuation in
            privateDatabase.fetch(withRecordID: recordID) { record, error in
                if let error {
                    continuation.resume(throwing: error)
                } else if let record {
                    continuation.resume(returning: record)
                } else {
                    continuation.resume(throwing: CKError(.unknownItem))
                }
            }
        }
    }

    private func cacheStatus(_ status: CheckInStatus) {
        let defaults = UserDefaults.standard
        defaults.set(status.safeWindowHours, forKey: safeWindowKey)
        defaults.set(status.hardTimeoutDays, forKey: hardTimeoutKey)
        defaults.set(status.paused, forKey: pausedKey)
        defaults.set(status.allowConcernRequests, forKey: allowConcernKey)
        defaults.set(status.showAmberToObserver, forKey: showAmberKey)
        defaults.set(status.observerName, forKey: observerNameKey)
        defaults.set(status.delegateName, forKey: delegateNameKey)
        defaults.set(status.shareAlias, forKey: shareAliasKey)
        defaults.set(status.shareExpiresAt, forKey: shareExpiresKey)
        defaults.set(status.sharePin, forKey: sharePinKey)
    }
}

struct ObserverStatus: Identifiable {
    let id: CKRecord.ID
    let lastCheckIn: Date
    let safeWindowHours: Int
    let hardTimeoutDays: Int
    let paused: Bool
    let shareAlias: String
    let pinHash: String?
    let expiresAt: Date?

    init?(record: CKRecord) {
        guard let lastCheckIn = record["lastCheckIn"] as? Date else {
            return nil
        }
        let safeWindow = (record["safeWindowHours"] as? NSNumber)?.intValue ?? 72
        let hardTimeout = (record["hardTimeoutDays"] as? NSNumber)?.intValue ?? 7
        let pausedValue = (record["paused"] as? NSNumber)?.intValue ?? 0
        self.id = record.recordID
        self.lastCheckIn = lastCheckIn
        self.safeWindowHours = safeWindow
        self.hardTimeoutDays = hardTimeout
        self.paused = pausedValue == 1
        self.shareAlias = (record["shareAlias"] as? String) ?? "共享状态"
        self.pinHash = record["pinHash"] as? String
        self.expiresAt = record["shareExpiresAt"] as? Date
    }

    func state(now: Date = Date()) -> CheckInState {
        if paused {
            return .paused
        }
        let safeDeadline = lastCheckIn.addingTimeInterval(TimeInterval(safeWindowHours * 3600))
        let hardDeadline = lastCheckIn.addingTimeInterval(TimeInterval(hardTimeoutDays * 24 * 3600))
        if now <= safeDeadline {
            return .green
        }
        if now <= hardDeadline {
            return .amber
        }
        return .red
    }

    func lastCheckInLabel(now: Date = Date()) -> String {
        let hours = Int(now.timeIntervalSince(lastCheckIn) / 3600)
        if hours <= 24 {
            return "近 24 小时内"
        }
        if hours <= 72 {
            return "近 3 天内"
        }
        if hours <= 168 {
            return "近 7 天内"
        }
        return "超过 7 天"
    }
}
