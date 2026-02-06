//
//  Theme.swift
//  Duanqin
//
//  Created by dong hui li on 2026/2/4.
//

import SwiftUI

enum AppTheme {
    static let background = Color(red: 0.06, green: 0.07, blue: 0.09)
    static let surface = Color(red: 0.11, green: 0.12, blue: 0.16)
    static let card = Color(red: 0.14, green: 0.15, blue: 0.2)
    static let accent = Color(red: 0.86, green: 0.34, blue: 0.38)
    static let accentSoft = Color(red: 0.96, green: 0.74, blue: 0.76)
    static let success = Color(red: 0.33, green: 0.74, blue: 0.6)
    static let warning = Color(red: 0.94, green: 0.74, blue: 0.39)
    static let danger = Color(red: 0.93, green: 0.39, blue: 0.39)
    static let muted = Color(red: 0.62, green: 0.64, blue: 0.7)
}

extension View {
    func appCardStyle() -> some View {
        self
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(AppTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AppTheme.surface.opacity(0.6), lineWidth: 1)
            )
    }
}

