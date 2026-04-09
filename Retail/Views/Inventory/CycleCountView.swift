// CycleCountView.swift
// Retail Store Management System — Inventory Controller Tab

import SwiftUI

struct CycleCountView: View {
    @State private var vm = CycleCountViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                if vm.isLoading {
                    ProgressView().tint(AppTheme.Colors.accentBlue)
                } else if let zone = vm.selectedZone {
                    auditEntryView(zone: zone)
                } else {
                    zoneSelectionView
                }
            }
            .navigationTitle(vm.selectedZone == nil ? "Cycle Count" : vm.selectedZone!.name)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if vm.selectedZone != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { vm.selectedZone = nil; vm.auditEntries = [] } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "chevron.left")
                                Text("Zones")
                            }
                            .foregroundStyle(AppTheme.Colors.accentBlue)
                        }
                    }
                }
            }
            .sheet(isPresented: $vm.showReviewSheet) {
                AuditReviewSheet(vm: vm)
            }
        }
        .task { await vm.load() }
    }

    // MARK: - Zone Selection

    private var zoneSelectionView: some View {
        ScrollView {
            LazyVStack(spacing: AppTheme.Spacing.sm) {
                // Progress summary
                let completed = vm.zones.filter { $0.isCompleted }.count
                RSMSCard {
                    HStack(spacing: AppTheme.Spacing.lg) {
                        statBlock("\(completed)", "Completed", AppTheme.Colors.success)
                        Divider().frame(height: 36)
                        statBlock("\(vm.zones.count - completed)", "Remaining", AppTheme.Colors.warning)
                        Divider().frame(height: 36)
                        statBlock("\(vm.zones.count)", "Total Zones", AppTheme.Colors.textSecondary)
                    }
                    .frame(maxWidth: .infinity)
                }
                .screenPadding()
                .padding(.top, AppTheme.Spacing.sm)

                SectionHeader(title: "Select a Zone").screenPadding()

                ForEach(vm.zones) { zone in
                    ZoneSelectionRow(zone: zone) { vm.selectZone(zone) }
                }
                .screenPadding()
            }
            .padding(.bottom, AppTheme.Spacing.xl)
        }
    }

    private func statBlock(_ value: String, _ label: String, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.system(size: 22, weight: .bold)).foregroundStyle(color)
            Text(label).font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
        }.frame(maxWidth: .infinity)
    }

    // MARK: - Audit Entry View

    private func auditEntryView(zone: AuditZone) -> some View {
        ScrollView {
            LazyVStack(spacing: AppTheme.Spacing.sm) {
                SectionHeader(title: "\(zone.productCount) products in zone \(zone.code)")
                    .screenPadding().padding(.top, AppTheme.Spacing.sm)

                ForEach($vm.auditEntries) { $entry in
                    AuditEntryRow(entry: $entry)
                }
                .screenPadding()

                if !vm.auditEntries.isEmpty {
                    Button { vm.showReviewSheet = true; HapticManager.impact(.medium) } label: {
                        HStack {
                            Text("Review & Submit Audit")
                            if !vm.discrepantEntries.isEmpty {
                                StatusBadge(text: "\(vm.discrepantEntries.count) issues", color: AppTheme.Colors.destructive, size: .small)
                            }
                        }
                        .font(AppTheme.Typography.bodyMedium)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.md)
                        .foregroundStyle(.white)
                        .background(AppTheme.Colors.accentBlue)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                    }
                    .screenPadding()
                    .padding(.bottom, AppTheme.Spacing.xl)
                }
            }
        }
    }
}

// MARK: - Zone Selection Row

private struct ZoneSelectionRow: View {
    let zone: AuditZone; let onSelect: () -> Void
    var body: some View {
        Button(action: onSelect) {
            RSMSCard(padding: AppTheme.Spacing.sm) {
                HStack(spacing: AppTheme.Spacing.md) {
                    ZStack {
                        RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                            .fill(zone.isCompleted ? AppTheme.Colors.successLight : AppTheme.Colors.accentBlueLight)
                            .frame(width: 40, height: 40)
                        Text(zone.code).font(.system(size: 13, weight: .bold)).foregroundStyle(zone.isCompleted ? AppTheme.Colors.success : AppTheme.Colors.accentBlue)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(zone.name).font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary)
                        Text("\(zone.productCount) products").font(AppTheme.Typography.caption).foregroundStyle(AppTheme.Colors.textSecondary)
                    }
                    Spacer()
                    if zone.isCompleted {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(AppTheme.Colors.success)
                    } else {
                        Image(systemName: "chevron.right").font(.system(size: 13)).foregroundStyle(AppTheme.Colors.textTertiary)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Audit Entry Row

private struct AuditEntryRow: View {
    @Binding var entry: AuditEntry

    var body: some View {
        RSMSCard(padding: AppTheme.Spacing.sm) {
            HStack(spacing: AppTheme.Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(entry.productName).font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary).lineLimit(1)
                    Text(entry.sku).font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                }
                Spacer()

                // System qty (readonly)
                VStack(spacing: 1) {
                    Text("Sys").font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                    Text("\(entry.systemQty)").font(.system(size: 15, weight: .semibold, design: .monospaced)).foregroundStyle(AppTheme.Colors.textSecondary)
                }

                // Physical qty stepper
                VStack(spacing: 1) {
                    Text("Phys").font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                    HStack(spacing: 6) {
                        Button { if entry.physicalQty > 0 { entry.physicalQty -= 1; HapticManager.light() } } label: {
                            Image(systemName: "minus.circle.fill").font(.system(size: 18)).foregroundStyle(AppTheme.Colors.accentBlue)
                        }
                        Text("\(entry.physicalQty)").font(.system(size: 15, weight: .bold, design: .monospaced))
                            .foregroundStyle(entry.hasDiscrepancy ? AppTheme.Colors.destructive : AppTheme.Colors.textPrimary)
                            .frame(minWidth: 24)
                        Button { entry.physicalQty += 1; HapticManager.light() } label: {
                            Image(systemName: "plus.circle.fill").font(.system(size: 18)).foregroundStyle(AppTheme.Colors.accentBlue)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Audit Review Sheet

private struct AuditReviewSheet: View {
    @Bindable var vm: CycleCountViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                    if vm.discrepantEntries.isEmpty {
                        EmptyStateView(sfSymbol: "checkmark.seal.fill", title: "No Discrepancies", subtitle: "All physical counts match system records.")
                    } else {
                        SectionHeader(title: "Discrepancies (\(vm.discrepantEntries.count))").screenPadding()
                        ForEach(vm.discrepantEntries) { entry in
                            RSMSCard(padding: AppTheme.Spacing.sm) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(entry.productName).font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary)
                                        Text(entry.sku).font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 2) {
                                        Text("Sys: \(entry.systemQty) · Phys: \(entry.physicalQty)").font(AppTheme.Typography.caption).foregroundStyle(AppTheme.Colors.textSecondary)
                                        Text(entry.discrepancy > 0 ? "+\(entry.discrepancy)" : "\(entry.discrepancy)")
                                            .font(.system(size: 15, weight: .bold, design: .monospaced))
                                            .foregroundStyle(AppTheme.Colors.destructive)
                                    }
                                }
                            }
                            .screenPadding()
                        }
                    }

                    Button {
                        Task { await vm.submitAudit() }
                    } label: {
                        ZStack {
                            if vm.isSubmitting { ProgressView().progressViewStyle(.circular).tint(.white) }
                            else { Text("Submit Audit").font(AppTheme.Typography.bodyMedium) }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.md)
                        .foregroundStyle(.white)
                        .background(AppTheme.Colors.accentBlue)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                    }
                    .disabled(vm.isSubmitting)
                    .screenPadding()
                    .padding(.bottom, AppTheme.Spacing.xl)
                }
                .padding(.top, AppTheme.Spacing.md)
            }
            .background(AppTheme.Colors.backgroundSecondary.ignoresSafeArea())
            .navigationTitle("Audit Review").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Back") { dismiss() }.foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
        }
    }
}
