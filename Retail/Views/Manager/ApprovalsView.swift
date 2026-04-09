// ApprovalsView.swift
// Retail Store Management System — Manager Tab

import SwiftUI

struct ApprovalsView: View {
    @State private var vm = ApprovalsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                if vm.isLoading {
                    ProgressView()
                } else if vm.filteredItems.isEmpty && vm.processedItems.isEmpty {
                    EmptyStateView(
                        sfSymbol: "checkmark.seal.fill",
                        title: "All Clear",
                        subtitle: "There are no pending approvals at this time."
                    )
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                            // Filter chips
                            filterChips
                                .screenPadding()
                                .padding(.top, AppTheme.Spacing.sm)

                            // Pending section
                            if !vm.filteredItems.isEmpty {
                                SectionHeader(title: "Pending (\(vm.filteredItems.count))")
                                    .screenPadding()

                                VStack(spacing: AppTheme.Spacing.sm) {
                                    ForEach(vm.filteredItems) { item in
                                        ApprovalItemRow(item: item) {
                                            vm.approve(item: item)
                                        } onReject: {
                                            vm.reject(item: item)
                                        }
                                        .transition(.asymmetric(
                                            insertion: .scale.combined(with: .opacity),
                                            removal: .move(edge: .trailing).combined(with: .opacity)
                                        ))
                                    }
                                }
                                .screenPadding()
                                .animation(.spring(response: 0.38, dampingFraction: 0.8), value: vm.filteredItems.map { $0.id })
                            }

                            // Processed section
                            if !vm.processedItems.isEmpty {
                                SectionHeader(title: "Processed")
                                    .screenPadding()
                                    .padding(.top, AppTheme.Spacing.sm)

                                VStack(spacing: AppTheme.Spacing.sm) {
                                    ForEach(vm.processedItems) { item in
                                        ProcessedItemRow(item: item)
                                    }
                                }
                                .screenPadding()
                            }
                        }
                        .padding(.bottom, AppTheme.Spacing.xl)
                    }
                }
            }
            .navigationTitle("Approvals")
            .navigationBarTitleDisplayMode(.large)
        }
        .task { await vm.load() }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.xs) {
                FilterChip(label: "All", isSelected: vm.filterType == nil) {
                    vm.filterType = nil
                }
                ForEach(ApprovalType.allCases, id: \.self) { type in
                    FilterChip(
                        label: type.rawValue,
                        isSelected: vm.filterType == type,
                        color: type.color
                    ) {
                        vm.filterType = vm.filterType == type ? nil : type
                    }
                }
            }
        }
    }
}

// MARK: - Approval Item Row

private struct ApprovalItemRow: View {
    let item: ApprovalItem
    let onApprove: () -> Void
    let onReject: () -> Void

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                HStack(spacing: AppTheme.Spacing.sm) {
                    ZStack {
                        RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                            .fill(item.type.color.opacity(0.12))
                            .frame(width: 36, height: 36)
                        Image(systemName: item.type.sfSymbol)
                            .font(.system(size: 16))
                            .foregroundStyle(item.type.color)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.type.rawValue)
                            .font(AppTheme.Typography.captionMedium)
                            .foregroundStyle(item.type.color)
                        Text(item.detail)
                            .font(AppTheme.Typography.bodyMedium)
                            .foregroundStyle(AppTheme.Colors.textPrimary)
                            .lineLimit(2)
                    }
                }

                HStack {
                    AvatarView(initials: item.requestedByInitials, size: 20)
                    Text(item.requestedBy)
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                    Spacer()
                    Text(item.timestamp.timeAgoDisplay)
                        .font(AppTheme.Typography.micro)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                }

                HStack(spacing: AppTheme.Spacing.sm) {
                    Button(action: onReject) {
                        Text("Reject")
                            .font(AppTheme.Typography.bodyMedium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .foregroundStyle(AppTheme.Colors.destructive)
                            .background(AppTheme.Colors.destructiveLight)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                    }

                    Button(action: onApprove) {
                        Text("Approve")
                            .font(AppTheme.Typography.bodyMedium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .foregroundStyle(.white)
                            .background(AppTheme.Colors.success)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                    }
                }
            }
        }
    }
}

// MARK: - Processed Item Row

private struct ProcessedItemRow: View {
    let item: ApprovalItem

    var body: some View {
        RSMSCard {
            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: item.isApproved == true ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(item.isApproved == true ? AppTheme.Colors.success : AppTheme.Colors.destructive)

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.detail)
                        .font(AppTheme.Typography.bodyMedium)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                        .lineLimit(1)
                    Text(item.isApproved == true ? "Approved" : "Rejected")
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(item.isApproved == true ? AppTheme.Colors.success : AppTheme.Colors.destructive)
                }

                Spacer()

                Text(item.timestamp.timeAgoDisplay)
                    .font(AppTheme.Typography.micro)
                    .foregroundStyle(AppTheme.Colors.textTertiary)
            }
        }
    }
}

// MARK: - Filter Chip

private struct FilterChip: View {
    let label: String
    let isSelected: Bool
    var color: Color = AppTheme.Colors.accentBlue
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            HapticManager.selection()
            onTap()
        }) {
            Text(label)
                .font(AppTheme.Typography.captionMedium)
                .foregroundStyle(isSelected ? .white : AppTheme.Colors.textSecondary)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, 7)
                .background(isSelected ? color : AppTheme.Colors.backgroundPrimary)
                .clipShape(Capsule())
                .overlay(
                    Capsule().strokeBorder(isSelected ? Color.clear : AppTheme.Colors.separator, lineWidth: 1)
                )
                .animation(.spring(response: 0.3), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}
