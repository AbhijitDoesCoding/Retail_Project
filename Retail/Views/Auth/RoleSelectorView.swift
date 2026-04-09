// RoleSelectorView.swift
// Retail Store Management System

import SwiftUI

struct RoleSelectorView: View {
    @Environment(\.appSession) private var session
    @Environment(\.appConfiguration) private var config

    @State private var selectedRole: UserRole? = nil
    @State private var isSigningIn = false

    private let columns = [
        GridItem(.flexible(), spacing: AppTheme.Spacing.md),
        GridItem(.flexible(), spacing: AppTheme.Spacing.md)
    ]

    var body: some View {
        ZStack {
            AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Header
                    VStack(spacing: AppTheme.Spacing.sm) {
                        // Logo
                        ZStack {
                            RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                                .fill(AppTheme.Colors.accentBlue)
                                .frame(width: 64, height: 64)

                            Text(String(config.brandName.prefix(1)))
                                .font(.system(size: 32, weight: .light, design: .serif))
                                .foregroundStyle(.white)
                        }

                        Text(config.brandName.uppercased())
                            .font(.system(size: 13, weight: .semibold, design: .default))
                            .foregroundStyle(AppTheme.Colors.textPrimary)
                            .kerning(3)

                        Text(config.storeName)
                            .font(AppTheme.Typography.caption)
                            .foregroundStyle(AppTheme.Colors.textTertiary)
                    }
                    .padding(.top, AppTheme.Spacing.xl)

                    // Dev mode badge
                    HStack(spacing: 4) {
                        Image(systemName: "hammer.fill")
                            .font(.system(size: 10))
                        Text("Development Mode — Role Selector")
                            .font(AppTheme.Typography.micro)
                    }
                    .foregroundStyle(AppTheme.Colors.warning)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(AppTheme.Colors.warningLight)
                    .clipShape(Capsule())

                    // Title
                    VStack(spacing: AppTheme.Spacing.xs) {
                        Text("Select a Role")
                            .font(AppTheme.Typography.headline)
                            .foregroundStyle(AppTheme.Colors.textPrimary)
                        Text("Choose the role you'd like to preview")
                            .font(AppTheme.Typography.caption)
                            .foregroundStyle(AppTheme.Colors.textTertiary)
                    }

                    // Role cards grid
                    LazyVGrid(columns: columns, spacing: AppTheme.Spacing.md) {
                        ForEach(UserRole.allCases) { role in
                            RoleCard(
                                role: role,
                                isSelected: selectedRole == role,
                                onTap: { selectedRole = role }
                            )
                        }
                    }
                    .padding(.horizontal, AppTheme.Spacing.md)

                    // Sign in button
                    Button {
                        guard let role = selectedRole else { return }
                        Task { await signIn(as: role) }
                    } label: {
                        ZStack {
                            if isSigningIn {
                                ProgressView()
                                    .progressViewStyle(.circular)
                                    .tint(.white)
                            } else {
                                HStack {
                                    Text(selectedRole == nil ? "Select a Role" : "Enter as \(selectedRole!.shortName)")
                                    if selectedRole != nil {
                                        Image(systemName: "arrow.right")
                                    }
                                }
                                .font(AppTheme.Typography.bodyMedium)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.md)
                        .background(selectedRole == nil ? AppTheme.Colors.backgroundTertiary : AppTheme.Colors.accentBlue)
                        .foregroundStyle(selectedRole == nil ? AppTheme.Colors.textTertiary : .white)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                        .animation(.spring(response: 0.3), value: selectedRole)
                    }
                    .disabled(selectedRole == nil || isSigningIn)
                    .padding(.horizontal, AppTheme.Spacing.md)
                    .padding(.bottom, AppTheme.Spacing.xl)
                }
            }
        }
    }

    @MainActor
    private func signIn(as role: UserRole) async {
        isSigningIn = true
        HapticManager.impact(.medium)
        await session.signIn(as: role)
        isSigningIn = false
    }
}

// MARK: - Role Card

private struct RoleCard: View {
    let role: UserRole
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            HapticManager.selection()
            onTap()
        }) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                // Icon
                ZStack {
                    RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                        .fill(role.accentColor.opacity(0.12))
                        .frame(width: 40, height: 40)

                    Image(systemName: role.sfSymbol)
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(role.accentColor)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(role.displayName)
                        .font(AppTheme.Typography.bodyMedium)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                        .multilineTextAlignment(.leading)

                    Text(role.description)
                        .font(AppTheme.Typography.micro)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }

                Spacer(minLength: 0)
            }
            .padding(AppTheme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
            .background(AppTheme.Colors.backgroundPrimary)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .strokeBorder(
                        isSelected ? role.accentColor : Color.clear,
                        lineWidth: 2
                    )
            )
            .shadow(
                color: isSelected ? role.accentColor.opacity(0.2) : AppTheme.Shadow.card.color,
                radius: isSelected ? 16 : AppTheme.Shadow.card.radius,
                y: AppTheme.Shadow.card.y
            )
            .scaleEffect(isSelected ? 0.97 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}
