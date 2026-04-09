// VisualMerchandisingView.swift
// Retail Store Management System — Manager Tab

import SwiftUI

struct VisualMerchandisingView: View {
    @State private var vm = VisualMerchandisingViewModel()
    @State private var selectedZone: PlanogramZone? = nil

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                if vm.isLoading {
                    ProgressView()
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                            // Compliance summary
                            complianceBanner
                                .screenPadding()
                                .padding(.top, AppTheme.Spacing.sm)

                            SectionHeader(title: "Floor Zones")
                                .screenPadding()

                            LazyVGrid(columns: columns, spacing: AppTheme.Spacing.sm) {
                                ForEach(vm.zones) { zone in
                                    ZoneCard(zone: zone) {
                                        selectedZone = zone
                                    }
                                }
                            }
                            .screenPadding()
                        }
                        .padding(.bottom, AppTheme.Spacing.xl)
                    }
                }
            }
            .navigationTitle("Visual Merchandising")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedZone) { zone in
                ZoneDetailSheet(zone: zone) {
                    vm.toggleCompliance(for: zone)
                    selectedZone = nil
                }
            }
        }
        .task { await vm.load() }
    }

    private var complianceBanner: some View {
        RSMSCard {
            HStack(spacing: AppTheme.Spacing.lg) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Store Compliance")
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                    Text("\(Int(vm.compliancePercent))%")
                        .font(AppTheme.Typography.displayMedium)
                        .foregroundStyle(vm.compliancePercent >= 80 ? AppTheme.Colors.success : AppTheme.Colors.warning)
                    Text("\(vm.compliantCount) of \(vm.totalCount) zones compliant")
                        .font(AppTheme.Typography.captionMedium)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                }
                Spacer()
                Image(systemName: "paintbrush.fill")
                    .font(.system(size: 36, weight: .thin))
                    .foregroundStyle(AppTheme.Colors.accentBlueLight)
            }
        }
    }
}

// MARK: - Zone Card

private struct ZoneCard: View {
    let zone: PlanogramZone
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                HStack {
                    Text("Zone \(zone.floorSection)")
                        .font(AppTheme.Typography.micro)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                    Spacer()
                    Circle()
                        .fill(zone.isCompliant ? AppTheme.Colors.success : AppTheme.Colors.destructive)
                        .frame(width: 8, height: 8)
                }

                Text(zone.zoneName)
                    .font(AppTheme.Typography.bodyMedium)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.leading)

                Text("\(zone.productCount) products")
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)

                HStack(spacing: 4) {
                    AvatarView(initials: zone.assignedAssociate.initials, size: 20)
                    Text(zone.assignedAssociate.split(separator: " ").first.map(String.init) ?? zone.assignedAssociate)
                        .font(AppTheme.Typography.micro)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                }

                Text(zone.lastUpdated.timeAgoDisplay)
                    .font(AppTheme.Typography.micro)
                    .foregroundStyle(AppTheme.Colors.textTertiary)
            }
            .padding(AppTheme.Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
            .background(AppTheme.Colors.backgroundPrimary)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .shadow(color: AppTheme.Shadow.card.color, radius: AppTheme.Shadow.card.radius, y: AppTheme.Shadow.card.y)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                    .strokeBorder(
                        zone.isCompliant ? Color.clear : AppTheme.Colors.destructive.opacity(0.3),
                        lineWidth: 1.5
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Zone Detail Sheet

private struct ZoneDetailSheet: View {
    let zone: PlanogramZone
    let onToggleCompliance: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                    // Status header
                    RSMSCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(zone.zoneName)
                                    .font(AppTheme.Typography.headline)
                                    .foregroundStyle(AppTheme.Colors.textPrimary)
                                Text("Floor Section \(zone.floorSection)  ·  \(zone.productCount) products")
                                    .font(AppTheme.Typography.caption)
                                    .foregroundStyle(AppTheme.Colors.textSecondary)
                            }
                            Spacer()
                            StatusBadge(
                                text: zone.isCompliant ? "Compliant" : "Non-Compliant",
                                color: zone.isCompliant ? AppTheme.Colors.success : AppTheme.Colors.destructive
                            )
                        }
                    }

                    // Details
                    RSMSCard {
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                            detailRow(label: "Assigned To", value: zone.assignedAssociate)
                            Divider()
                            detailRow(label: "Last Updated", value: zone.lastUpdated.shortDateString)
                            Divider()
                            detailRow(label: "Notes", value: zone.notes)
                        }
                    }

                    // Toggle compliance CTA
                    Button(action: onToggleCompliance) {
                        Text(zone.isCompliant ? "Mark as Non-Compliant" : "Mark as Compliant")
                            .font(AppTheme.Typography.bodyMedium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppTheme.Spacing.md)
                            .foregroundStyle(.white)
                            .background(zone.isCompliant ? AppTheme.Colors.destructive : AppTheme.Colors.success)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                    }
                }
                .screenPadding()
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .background(AppTheme.Colors.backgroundSecondary.ignoresSafeArea())
            .navigationTitle("Zone Detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
        }
    }

    private func detailRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(AppTheme.Typography.captionMedium)
                .foregroundStyle(AppTheme.Colors.textTertiary)
            Text(value)
                .font(AppTheme.Typography.body)
                .foregroundStyle(AppTheme.Colors.textPrimary)
        }
    }
}
