//
//  Models.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import Foundation
import SwiftData

@Model
final class Relative {
    var id: UUID
    var name: String
    var relation: String
    var strategy: String
    var tags: [String]
    var notes: String
    var energyCost: Int
    var lastContact: Date?
    var boundaryChannel: String
    var forbiddenTopics: [String]
    var moneyRule: String
    var failPolicy: String

    init(
        id: UUID = UUID(),
        name: String,
        relation: String,
        strategy: String,
        tags: [String] = [],
        notes: String = "",
        energyCost: Int = 3,
        lastContact: Date? = nil,
        boundaryChannel: String = "仅文字",
        forbiddenTopics: [String] = [],
        moneyRule: String = "不借钱/不担保",
        failPolicy: String = "第一次提醒，第二次设限，第三次断联"
    ) {
        self.id = id
        self.name = name
        self.relation = relation
        self.strategy = strategy
        self.tags = tags
        self.notes = notes
        self.energyCost = energyCost
        self.lastContact = lastContact
        self.boundaryChannel = boundaryChannel
        self.forbiddenTopics = forbiddenTopics
        self.moneyRule = moneyRule
        self.failPolicy = failPolicy
    }
}

@Model
final class ResponseTemplate {
    var id: UUID
    var title: String
    var category: String
    var tone: String
    var content: String
    var isFavorite: Bool

    init(
        id: UUID = UUID(),
        title: String,
        category: String,
        tone: String,
        content: String,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.tone = tone
        self.content = content
        self.isFavorite = isFavorite
    }
}

@Model
final class HolidayPlan {
    var id: UUID
    var name: String
    var date: Date?
    var enabled: Bool
    var greetingShort: String
    var greetingLong: String

    init(
        id: UUID = UUID(),
        name: String,
        date: Date? = nil,
        enabled: Bool = true,
        greetingShort: String,
        greetingLong: String
    ) {
        self.id = id
        self.name = name
        self.date = date
        self.enabled = enabled
        self.greetingShort = greetingShort
        self.greetingLong = greetingLong
    }
}

@Model
final class CheckInStatus {
    var id: UUID
    var lastCheckIn: Date
    var safeWindowHours: Int
    var hardTimeoutDays: Int
    var paused: Bool
    var allowConcernRequests: Bool
    var showAmberToObserver: Bool
    var observerName: String
    var delegateName: String?
    var sharePin: String
    var shareExpiresAt: Date?
    var shareAlias: String

    init(
        id: UUID = UUID(),
        lastCheckIn: Date = Date(),
        safeWindowHours: Int = 72,
        hardTimeoutDays: Int = 7,
        paused: Bool = false,
        allowConcernRequests: Bool = true,
        showAmberToObserver: Bool = false,
        observerName: String = "父母",
        delegateName: String? = "可信联系人",
        sharePin: String = "",
        shareExpiresAt: Date? = nil,
        shareAlias: String = "我的状态"
    ) {
        self.id = id
        self.lastCheckIn = lastCheckIn
        self.safeWindowHours = safeWindowHours
        self.hardTimeoutDays = hardTimeoutDays
        self.paused = paused
        self.allowConcernRequests = allowConcernRequests
        self.showAmberToObserver = showAmberToObserver
        self.observerName = observerName
        self.delegateName = delegateName
        self.sharePin = sharePin
        self.shareExpiresAt = shareExpiresAt
        self.shareAlias = shareAlias
    }
}

enum CheckInState: String {
    case green
    case amber
    case red
    case paused
}

extension CheckInStatus {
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
