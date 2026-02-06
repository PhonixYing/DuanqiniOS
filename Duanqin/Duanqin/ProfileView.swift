//
//  ProfileView.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import SwiftUI
import SwiftData

struct ProfileView: View {
    @Query private var checkIns: [CheckInStatus]
    @State private var privacyMask = true
    @State private var lockOnLaunch = true
    @State private var hideNotifications = true

    private var status: CheckInStatus? { checkIns.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader("隐私与边界", subtitle: "让你敢用、放心用")

                VStack(alignment: .leading, spacing: 12) {
                    Toggle("快速遮罩界面", isOn: $privacyMask)
                    Toggle("启动时锁定", isOn: $lockOnLaunch)
                    Toggle("通知隐藏内容", isOn: $hideNotifications)
                }
                .toggleStyle(.switch)
                .appCardStyle()

                SectionHeader("心安通道设置", subtitle: "你决定谁能看到、看到多少")

                if let status {
                    CheckInSettingsCard(status: status)
                    NavigationLink {
                        ShareSetupView(status: status)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("分享只读状态页")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text("生成分享链接 + PIN")
                                    .font(.system(size: 12))
                                    .foregroundStyle(AppTheme.muted)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(AppTheme.muted)
                        }
                        .appCardStyle()
                    }
                } else {
                    Text("尚未启用心安通道")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.muted)
                        .appCardStyle()
                }

                SectionHeader("观察者模式", subtitle: "仅查看状态，不打扰")
                NavigationLink {
                    ObserverModeView()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("进入观察者模式")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white)
                            Text("接受分享后在此查看")
                                .font(.system(size: 12))
                                .foregroundStyle(AppTheme.muted)
                        }
                        Spacer()
                        Image(systemName: "eye.fill")
                            .foregroundStyle(AppTheme.accentSoft)
                    }
                    .appCardStyle()
                }

                SectionHeader("帮助与说明", subtitle: "保持边界，不升级冲突")
                VStack(alignment: .leading, spacing: 8) {
                    Text("• 心安通道只分享状态，不分享定位和健康细项。")
                    Text("• 观察者默认无法连续发送消息，可关闭关心请求。")
                    Text("• 遇到高风险情况请优先联系当地求助资源。")
                }
                .font(.system(size: 12))
                .foregroundStyle(AppTheme.muted)
                .appCardStyle()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("我")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct CheckInSettingsCard: View {
    @Bindable var status: CheckInStatus

    private let safeOptions = [24, 48, 72, 168]
    private let hardOptions = [3, 7, 10, 14]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("观察者：\(status.observerName)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Pill(text: status.paused ? "暂停中" : "启用中", tint: status.paused ? AppTheme.muted : AppTheme.success)
            }

            Picker("安全窗口", selection: $status.safeWindowHours) {
                ForEach(safeOptions, id: \.self) { hours in
                    Text("\(hours) 小时").tag(hours)
                }
            }
            .pickerStyle(.segmented)

            Picker("硬超时", selection: $status.hardTimeoutDays) {
                ForEach(hardOptions, id: \.self) { days in
                    Text("\(days) 天").tag(days)
                }
            }
            .pickerStyle(.segmented)

            Toggle("允许关心请求", isOn: $status.allowConcernRequests)
            Toggle("对观察者显示黄灯", isOn: $status.showAmberToObserver)
        }
        .appCardStyle()
        .onChange(of: status.safeWindowHours) { _, _ in
            sync()
        }
        .onChange(of: status.hardTimeoutDays) { _, _ in
            sync()
        }
        .onChange(of: status.allowConcernRequests) { _, _ in
            sync()
        }
        .onChange(of: status.showAmberToObserver) { _, _ in
            sync()
        }
    }

    private func sync() {
        Task {
            try? await CloudKitManager.shared.updateStatus(status)
        }
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: CheckInStatus.self, inMemory: true)
}
