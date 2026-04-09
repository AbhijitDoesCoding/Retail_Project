// RSMSCard.swift
// Retail Store Management System
// Base card container component

import SwiftUI

struct RSMSCard<Content: View>: View {
    var padding: CGFloat = AppTheme.Spacing.md
    var backgroundColor: Color = AppTheme.Colors.backgroundPrimary
    var cornerRadius: CGFloat = AppTheme.Radius.lg
    @ViewBuilder let content: () -> Content

    var body: some View {
        content()
            .padding(padding)
            .background(backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(
                color: AppTheme.Shadow.card.color,
                radius: AppTheme.Shadow.card.radius,
                x: AppTheme.Shadow.card.x,
                y: AppTheme.Shadow.card.y
            )
    }
}
