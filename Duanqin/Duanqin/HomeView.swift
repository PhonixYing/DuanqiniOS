//
//  HomeView.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Query private var checkIns: [CheckInStatus]
    @Query private var holidays: [HolidayPlan]
    @Query private var templates: [ResponseTemplate]

    private var status: CheckInStatus? { checkIns.first }
    private var favoriteTemplates: [ResponseTemplate] {
        templates.filter { $0.isFavorite }.prefix(3).map { $0 }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                CheckInCard(status: status)
                holidayShield
                quickTemplates
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("断亲 · 边界")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("把联系降到你能承受的程度")
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
            Text("今天的原则：不解释、不内耗、不被拉进对话。")
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(AppTheme.muted)
        }
    }

    private var holidayShield: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("节日护盾", subtitle: "最小礼节，最低消耗")
            ForEach(holidays.prefix(2)) { holiday in
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(holiday.name)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                        Text(holiday.greetingShort)
                            .font(.system(size: 12))
                            .foregroundStyle(AppTheme.muted)
                    }
                    Spacer()
                    Pill(text: holiday.enabled ? "启用中" : "暂停", tint: holiday.enabled ? AppTheme.success : AppTheme.muted)
                }
                .appCardStyle()
            }
        }
    }

    private var quickTemplates: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader("快速话术", subtitle: "一句就够了")
            if favoriteTemplates.isEmpty {
                Text("收藏常用话术后会出现在这里。")
                    .font(.system(size: 12))
                    .foregroundStyle(AppTheme.muted)
                    .appCardStyle()
            } else {
                ForEach(favoriteTemplates) { template in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(template.title)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white)
                            Spacer()
                            Pill(text: template.tone, tint: AppTheme.accentSoft)
                        }
                        Text(template.content)
                            .font(.system(size: 12))
                            .foregroundStyle(AppTheme.muted)
                    }
                    .appCardStyle()
                }
            }
        }
    }
}

struct CheckInCard: View {
    @Environment(\.modelContext) private var modelContext
    let status: CheckInStatus?

    private var resolved: CheckInStatus {
        status ?? CheckInStatus()
    }

    private var state: CheckInState {
        resolved.state()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("心安通道")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(resolved.lastCheckInLabel())
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.muted)
                }
                Spacer()
                Pill(text: stateLabel, tint: stateColor)
            }

            Text(stateDescription)
                .font(.system(size: 12))
                .foregroundStyle(AppTheme.muted)

            HStack(spacing: 12) {
                PrimaryButton(title: "我安全", systemImage: "checkmark.shield") {
                    resolved.lastCheckIn = Date()
                    resolved.paused = false
                    if status == nil {
                        modelContext.insert(resolved)
                    }
                    Task {
                        try? await CloudKitManager.shared.updateStatus(resolved)
                    }
                }
                SecondaryButton(title: resolved.paused ? "恢复通道" : "暂停通道", systemImage: "pause.circle") {
                    resolved.paused.toggle()
                    if status == nil {
                        modelContext.insert(resolved)
                    }
                    Task {
                        try? await CloudKitManager.shared.updateStatus(resolved)
                    }
                }
            }
        }
        .appCardStyle()
    }

    private var stateLabel: String {
        switch state {
        case .green: return "已确认"
        case .amber: return "超时提醒"
        case .red: return "需升级"
        case .paused: return "暂停中"
        }
    }

    private var stateColor: Color {
        switch state {
        case .green: return AppTheme.success
        case .amber: return AppTheme.warning
        case .red: return AppTheme.danger
        case .paused: return AppTheme.muted
        }
    }

    private var stateDescription: String {
        switch state {
        case .green:
            return "观察者只会看到「近 3 天内已确认」的状态。"
        case .amber:
            return "系统优先提醒你确认，不直接通知观察者。"
        case .red:
            return "超过硬超时未确认，将触发委托联系人提醒。"
        case .paused:
            return "已暂停对外通道，对方仅看到「维护中」。"
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: CheckInStatus.self, inMemory: true)
}
