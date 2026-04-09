// ConfirmationSheet.swift
// Retail Store Management System

import SwiftUI

struct ConfirmationSheet: View {
    let title: String
    let message: String
    var confirmLabel: String = "Confirm"
    var cancelLabel: String = "Cancel"
    var isDestructive: Bool = false
    var isLoading: Bool = false
    let onConfirm: () -> Void
    @Binding var isPresented: Bool

    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            // Handle
            RoundedRectangle(cornerRadius: 2)
                .fill(AppTheme.Colors.separatorStrong)
                .frame(width: 36, height: 4)
                .padding(.top, AppTheme.Spacing.sm)

            VStack(spacing: AppTheme.Spacing.sm) {
                Text(title)
                    .font(AppTheme.Typography.subheadline)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(AppTheme.Typography.body)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal)

            VStack(spacing: AppTheme.Spacing.sm) {
                Button {
                    onConfirm()
                } label: {
                    ZStack {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(.circular)
                                .tint(.white)
                        } else {
                            Text(confirmLabel)
                                .font(AppTheme.Typography.bodyMedium)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppTheme.Spacing.md)
                    .background(isDestructive ? AppTheme.Colors.destructive : AppTheme.Colors.accentBlue)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                }
                .disabled(isLoading)

                Button {
                    isPresented = false
                } label: {
                    Text(cancelLabel)
                        .font(AppTheme.Typography.bodyMedium)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.md)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                        .background(AppTheme.Colors.backgroundSecondary)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                }
            }
            .padding(.horizontal)
            .padding(.bottom, AppTheme.Spacing.lg)
        }
        .background(AppTheme.Colors.backgroundPrimary)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.xl, style: .continuous))
        .presentationDetents([.height(280)])
        .presentationDragIndicator(.hidden)
    }
}
