//
//  ContentView.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var isSeeded = false

    var body: some View {
        TabView {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("主页", systemImage: "sparkles")
            }

            NavigationStack {
                RelativesView()
            }
            .tabItem {
                Label("亲戚", systemImage: "person.2.fill")
            }

            NavigationStack {
                TemplatesView()
            }
            .tabItem {
                Label("话术", systemImage: "text.bubble.fill")
            }

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("我", systemImage: "shield.lefthalf.filled")
            }
        }
        .tint(AppTheme.accent)
        .background(AppTheme.background)
        .task {
            if !isSeeded {
                DataSeeder.seedIfNeeded(context: modelContext)
                isSeeded = true
            }
            QuickCheckInSync.applyIfNeeded(context: modelContext)
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Relative.self, ResponseTemplate.self, HolidayPlan.self, CheckInStatus.self], inMemory: true)
}
