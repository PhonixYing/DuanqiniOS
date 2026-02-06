//
//  CheckInIntent.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import AppIntents

struct QuickCheckInIntent: AppIntent {
    static var title: LocalizedStringResource = "我安全"
    static var description = IntentDescription("快速更新心安通道状态。")
    static var openAppWhenRun = false

    func perform() async throws -> some IntentResult {
        let now = Date()
        await UserDefaults.standard.set(now, forKey: CheckInKeys.quickCheckInKey)
        try? await CloudKitManager.shared.updateCheckInOnly(date: now)
        return .result()
    }
}

struct CheckInShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: QuickCheckInIntent(),
            phrases: [
                AppShortcutPhrase("在 ${applicationName} 我安全"),
                AppShortcutPhrase("用 ${applicationName} 更新心安"),
                AppShortcutPhrase("在 ${applicationName} 打个安全点")
            ],
            shortTitle: "我安全",
            systemImageName: "checkmark.shield"
        )
    }

    static var shortcutTileColor: ShortcutTileColor {
        .red
    }
}
