// SearchBarView.swift
// Retail Store Management System

import SwiftUI

struct SearchBarView: View {
    @Binding var text: String
    var placeholder: String = "Search"
    var onCommit: (() -> Void)? = nil

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(AppTheme.Colors.textTertiary)

            TextField(placeholder, text: $text)
                .font(AppTheme.Typography.body)
                .foregroundStyle(AppTheme.Colors.textPrimary)
                .autocorrectionDisabled()
                .onSubmit { onCommit?() }

            if !text.isEmpty {
                Button {
                    withAnimation(.easeOut(duration: 0.15)) { text = "" }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, 10)
        .background(AppTheme.Colors.backgroundSecondary)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                .strokeBorder(AppTheme.Colors.separator, lineWidth: 1)
        )
        .animation(.easeOut(duration: 0.15), value: text.isEmpty)
    }
}

#Preview {
    SearchBarView(text: .constant(""))
        .screenPadding()
}
