//
//  QuickCheckInSync.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import Foundation
import SwiftData

@MainActor
enum QuickCheckInSync {
    static func applyIfNeeded(context: ModelContext) {
        guard let date = UserDefaults.standard.object(forKey: CheckInKeys.quickCheckInKey) as? Date else {
            return
        }
        let descriptor = FetchDescriptor<CheckInStatus>()
        if let status = try? context.fetch(descriptor).first {
            if status.lastCheckIn < date {
                status.lastCheckIn = date
                status.paused = false
            }
        }
    }
}
