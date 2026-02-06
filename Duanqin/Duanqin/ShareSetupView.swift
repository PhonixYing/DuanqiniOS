//
//  ShareSetupView.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import SwiftUI
import CloudKit
import UIKit

struct ShareSetupView: View {
    @Environment(\.dismiss) private var dismiss
    @Bindable var status: CheckInStatus

    @State private var pin: String = ""
    @State private var alias: String = ""
    @State private var expiryOption = 30
    @State private var isSharing = false
    @State private var share: CKShare?
    @State private var showShareSheet = false
    @State private var errorMessage: String?
    @State private var shareURL: URL?

    private let expiryOptions = [7, 30, 90, 0]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    SectionHeader("只读状态页", subtitle: "分享状态，不分享隐私细节")

                    VStack(alignment: .leading, spacing: 12) {
                        Text("对外展示名")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AppTheme.muted)
                        TextField("例如：我的状态", text: $alias)
                            .textFieldStyle(.roundedBorder)

                        Text("分享 PIN")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AppTheme.muted)
                        HStack {
                            Text(pin)
                                .font(.system(size: 18, weight: .semibold, design: .monospaced))
                                .foregroundStyle(.white)
                            Spacer()
                            Button("重新生成") {
                                pin = CloudKitManager.shared.generatePin()
                            }
                            .foregroundStyle(AppTheme.accentSoft)
                        }
                        Button {
                            UIPasteboard.general.string = pin
                        } label: {
                            Label("复制 PIN", systemImage: "doc.on.doc")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(AppTheme.accentSoft)
                        }
                    }
                    .appCardStyle()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("有效期")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(AppTheme.muted)
                        Picker("有效期", selection: $expiryOption) {
                            ForEach(expiryOptions, id: \.self) { days in
                                Text(days == 0 ? "不过期" : "\(days) 天").tag(days)
                            }
                        }
                        .pickerStyle(.segmented)
                        Text("分享链接仅用于观察状态，不含定位与健康细项。")
                            .font(.system(size: 12))
                            .foregroundStyle(AppTheme.muted)
                    }
                    .appCardStyle()

                    if let errorMessage {
                        Text(errorMessage)
                            .font(.system(size: 12))
                            .foregroundStyle(AppTheme.danger)
                            .appCardStyle()
                    }

                    PrimaryButton(title: isSharing ? "生成中..." : "生成分享链接", systemImage: "paperplane.fill") {
                        Task {
                            await generateShare()
                        }
                    }
                    .disabled(isSharing)

                    if let shareURL {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("分享链接")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(AppTheme.muted)
                            Text(shareURL.absoluteString)
                                .font(.system(size: 12))
                                .foregroundStyle(AppTheme.muted)
                                .lineLimit(2)
                            Button {
                                UIPasteboard.general.string = shareURL.absoluteString
                            } label: {
                                Label("复制链接", systemImage: "link")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(AppTheme.accentSoft)
                            }
                        }
                        .appCardStyle()
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle("分享状态")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("关闭") { dismiss() }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let share {
                    CloudSharingView(share: share, container: CloudKitManager.shared.container) {
                        showShareSheet = false
                    }
                }
            }
            .onAppear {
                if status.sharePin.isEmpty {
                    status.sharePin = CloudKitManager.shared.generatePin()
                }
                pin = status.sharePin
                alias = status.shareAlias
                if let expiresAt = status.shareExpiresAt {
                    let days = max(1, Calendar.current.dateComponents([.day], from: Date(), to: expiresAt).day ?? 30)
                    expiryOption = expiryOptions.contains(days) ? days : 30
                }
            }
        }
    }

    private func generateShare() async {
        errorMessage = nil
        isSharing = true
        status.sharePin = pin
        status.shareAlias = alias.isEmpty ? "我的状态" : alias
        if expiryOption == 0 {
            status.shareExpiresAt = nil
        } else {
            status.shareExpiresAt = Calendar.current.date(byAdding: .day, value: expiryOption, to: Date())
        }
        do {
            let share = try await CloudKitManager.shared.prepareShare(for: status)
            self.share = share
            self.shareURL = share.url
            showShareSheet = true
        } catch {
            errorMessage = "生成分享失败，请检查 iCloud 登录与网络。"
        }
        isSharing = false
    }
}
