//
//  DuanqinApp.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import SwiftUI
import SwiftData

@main
struct DuanqinApp: App {
    var sharedModelContainer: ModelContainer = Self.makeContainer()

    private static func makeContainer() -> ModelContainer {
        let schema = Schema([
            Relative.self,
            ResponseTemplate.self,
            HolidayPlan.self,
            CheckInStatus.self,
        ])
        let configuration = ModelConfiguration(
            "DuanqinStore",
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true,
            groupContainer: .none,
            cloudKitDatabase: .none
        )

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // Reset the local store on schema mismatch during development.
            try? FileManager.default.removeItem(at: configuration.url)
            return (try? ModelContainer(for: schema, configurations: [configuration])) ?? {
                fatalError("Could not create ModelContainer: \(error)")
            }()
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
        .modelContainer(sharedModelContainer)
    }
}
