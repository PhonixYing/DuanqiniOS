//
//  TemplatesView.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import SwiftUI
import SwiftData
import UIKit

struct TemplatesView: View {
    @Query private var templates: [ResponseTemplate]

    @State private var selectedCategory = "全部"
    @State private var selectedTone = "全部"

    private var categories: [String] {
        ["全部"] + Array(Set(templates.map { $0.category })).sorted()
    }

    private var tones: [String] {
        ["全部"] + Array(Set(templates.map { $0.tone })).sorted()
    }

    private var filtered: [ResponseTemplate] {
        templates.filter { item in
            (selectedCategory == "全部" || item.category == selectedCategory)
            && (selectedTone == "全部" || item.tone == selectedTone)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader("话术工作室", subtitle: "低冲突、不解释")
                filterBar
                ForEach(filtered) { template in
                    TemplateCard(template: template)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .background(AppTheme.background.ignoresSafeArea())
        .navigationTitle("话术")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("场景", selection: $selectedCategory) {
                ForEach(categories, id: \.self) { item in
                    Text(item)
                }
            }
            .pickerStyle(.segmented)

            Picker("语气", selection: $selectedTone) {
                ForEach(tones, id: \.self) { item in
                    Text(item)
                }
            }
            .pickerStyle(.segmented)
        }
    }
}

struct TemplateCard: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var template: ResponseTemplate

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(template.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    template.isFavorite.toggle()
                } label: {
                    Image(systemName: template.isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(template.isFavorite ? AppTheme.accent : AppTheme.muted)
                }
            }
            Text(template.content)
                .font(.system(size: 12))
                .foregroundStyle(AppTheme.muted)

            HStack(spacing: 8) {
                Pill(text: template.category, tint: AppTheme.accentSoft)
                Pill(text: template.tone, tint: AppTheme.accentSoft)
                Spacer()
                Button {
                    UIPasteboard.general.string = template.content
                } label: {
                    Label("复制", systemImage: "doc.on.doc")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(AppTheme.accentSoft)
                }
            }
        }
        .appCardStyle()
    }
}

#Preview {
    TemplatesView()
        .modelContainer(for: ResponseTemplate.self, inMemory: true)
}
