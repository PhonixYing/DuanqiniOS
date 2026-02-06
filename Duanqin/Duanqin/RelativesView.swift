//
//  RelativesView.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import SwiftUI
import SwiftData

struct RelativesView: View {
    @Query(sort: \Relative.energyCost, order: .reverse) private var relatives: [Relative]
    @State private var showAdd = false
    @State private var searchText = ""

    private var filtered: [Relative] {
        if searchText.isEmpty {
            return relatives
        }
        return relatives.filter {
            $0.name.contains(searchText) || $0.relation.contains(searchText)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SectionHeader("关系档案", subtitle: "按消耗度优先展示")
                ForEach(filtered) { relative in
                    RelativeCard(relative: relative)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("亲戚")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAdd = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AppTheme.accent)
                }
            }
        }
        .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "搜索称谓或关系")
        .sheet(isPresented: $showAdd) {
            AddRelativeSheet()
        }
    }
}

struct RelativeCard: View {
    @Bindable var relative: Relative

    private var strategyColor: Color {
        switch relative.strategy {
        case "降频": return AppTheme.success
        case "设限": return AppTheme.warning
        default: return AppTheme.danger
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(relative.name)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(relative.relation)
                        .font(.system(size: 12))
                        .foregroundStyle(AppTheme.muted)
                }
                Spacer()
                Pill(text: relative.strategy, tint: strategyColor)
            }

            if !relative.tags.isEmpty {
                HStack(spacing: 8) {
                    ForEach(relative.tags.prefix(3), id: \.self) { tag in
                        Pill(text: tag, tint: AppTheme.accentSoft)
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text("边界卡")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                Text("渠道：\(relative.boundaryChannel) · 禁区：\(relative.forbiddenTopics.joined(separator: "、"))")
                    .font(.system(size: 12))
                    .foregroundStyle(AppTheme.muted)
                Text("金钱规则：\(relative.moneyRule)")
                    .font(.system(size: 12))
                    .foregroundStyle(AppTheme.muted)
            }
        }
        .appCardStyle()
    }
}

struct AddRelativeSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var name = ""
    @State private var relation = ""
    @State private var strategy = "设限"
    @State private var tags: [String] = []
    @State private var boundaryChannel = "仅文字"
    @State private var forbiddenTopics = ""
    @State private var moneyRule = "不借钱/不担保"
    @State private var failPolicy = "第一次提醒，第二次设限，第三次断联"

    private let tagOptions = ["催婚", "催育", "借钱", "比较", "情绪勒索"]
    private let strategies = ["降频", "设限", "断联"]
    private let channels = ["仅文字", "不接电话", "节日问候", "可选择性回复"]

    var body: some View {
        NavigationStack {
            Form {
                Section("基本信息") {
                    TextField("称谓", text: $name)
                    TextField("关系", text: $relation)
                    Picker("策略", selection: $strategy) {
                        ForEach(strategies, id: \.self) { item in
                            Text(item)
                        }
                    }
                }

                Section("标签与边界") {
                    Picker("联系渠道", selection: $boundaryChannel) {
                        ForEach(channels, id: \.self) { item in
                            Text(item)
                        }
                    }
                    TextField("禁区话题（用顿号分隔）", text: $forbiddenTopics)
                    TextField("金钱规则", text: $moneyRule)
                    TextField("升级策略", text: $failPolicy)
                }

                Section("常见标签") {
                    FlowTagSelector(options: tagOptions, selection: $tags)
                }
            }
            .navigationTitle("新增亲戚")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || relation.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let forbidden = forbiddenTopics
            .split(separator: "、")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        let item = Relative(
            name: name,
            relation: relation,
            strategy: strategy,
            tags: tags,
            notes: "",
            energyCost: 3,
            lastContact: nil,
            boundaryChannel: boundaryChannel,
            forbiddenTopics: forbidden,
            moneyRule: moneyRule,
            failPolicy: failPolicy
        )
        modelContext.insert(item)
    }
}

struct FlowTagSelector: View {
    let options: [String]
    @Binding var selection: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(options, id: \.self) { option in
                Toggle(isOn: Binding(
                    get: { selection.contains(option) },
                    set: { isOn in
                        if isOn {
                            selection.append(option)
                        } else {
                            selection.removeAll { $0 == option }
                        }
                    }
                )) {
                    Text(option)
                }
            }
        }
    }
}

#Preview {
    RelativesView()
        .modelContainer(for: Relative.self, inMemory: true)
}
