//
//  ObserverModeView.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import SwiftUI

struct ObserverModeView: View {
    @State private var statuses: [ObserverStatus] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader("观察者模式", subtitle: "仅查看状态，不打扰对方")

                VStack(alignment: .leading, spacing: 8) {
                    Text("1. 接受分享链接后，状态会出现在这里。")
                    Text("2. 需要输入分享 PIN 才能解锁查看。")
                    Text("3. 若显示为空，请下拉刷新。")
                }
                .font(.system(size: 12))
                .foregroundStyle(AppTheme.muted)
                .appCardStyle()

                if isLoading {
                    Text("正在同步共享状态...")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.muted)
                        .appCardStyle()
                } else if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.danger)
                        .appCardStyle()
                } else if statuses.isEmpty {
                    Text("暂无共享状态。")
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.muted)
                        .appCardStyle()
                } else {
                    ForEach(statuses) { status in
                        ObserverStatusCard(status: status)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("观察者")
        .navigationBarTitleDisplayMode(.inline)
        .refreshable {
            await load()
        }
        .task {
            await load()
        }
    }

    private func load() async {
        isLoading = true
        errorMessage = nil
        do {
            statuses = try await CloudKitManager.shared.fetchSharedStatuses()
        } catch {
            errorMessage = "加载失败，请确认已登录 iCloud 并接受分享。"
        }
        isLoading = false
    }
}

struct ObserverStatusCard: View {
    let status: ObserverStatus
    @State private var pin = ""
    @State private var unlocked = false

    private var isExpired: Bool {
        if let expiresAt = status.expiresAt {
            return Date() > expiresAt
        }
        return false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(status.shareAlias)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(isExpired ? "已过期" : status.lastCheckInLabel())
                        .font(.system(size: 12))
                        .foregroundStyle(isExpired ? AppTheme.danger : AppTheme.muted)
                }
                Spacer()
                if unlocked && !isExpired {
                    Pill(text: stateLabel, tint: stateColor)
                } else {
                    Pill(text: "已锁定", tint: AppTheme.muted)
                }
            }

            if isExpired {
                Text("该分享已过期，请联系对方重新生成。")
                    .font(.system(size: 12))
                    .foregroundStyle(AppTheme.muted)
            } else if unlocked {
                Text(stateDescription)
                    .font(.system(size: 12))
                    .foregroundStyle(AppTheme.muted)
            } else {
                HStack {
                    TextField("输入 PIN", text: $pin)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                    Button("解锁") {
                        verifyPin()
                    }
                    .foregroundStyle(AppTheme.accentSoft)
                }
            }
        }
        .appCardStyle()
    }

    private func verifyPin() {
        guard let pinHash = status.pinHash else {
            unlocked = true
            return
        }
        let inputHash = CloudKitManager.hashPin(pin)
        unlocked = (inputHash == pinHash)
    }

    private var stateLabel: String {
        switch status.state() {
        case .green: return "已确认"
        case .amber: return "超时提醒"
        case .red: return "需升级"
        case .paused: return "暂停中"
        }
    }

    private var stateColor: Color {
        switch status.state() {
        case .green: return AppTheme.success
        case .amber: return AppTheme.warning
        case .red: return AppTheme.danger
        case .paused: return AppTheme.muted
        }
    }

    private var stateDescription: String {
        switch status.state() {
        case .green:
            return "对方在安全窗口内已确认。"
        case .amber:
            return "对方超过软超时未确认，但尚未升级。"
        case .red:
            return "对方超过硬超时未确认，建议按预案联系。"
        case .paused:
            return "对方已暂停通道，对外显示为维护中。"
        }
    }
}

#Preview {
    ObserverModeView()
}

