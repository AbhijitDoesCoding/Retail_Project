// RFIDScannerView.swift
// Retail Store Management System — Inventory Controller Tab

import SwiftUI

struct RFIDScannerView: View {
    @State private var vm = RFIDViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                VStack(spacing: AppTheme.Spacing.lg) {
                    // Scanner UI
                    scannerPanel
                        .screenPadding()
                        .padding(.top, AppTheme.Spacing.sm)

                    // Results
                    if vm.sessionState != .idle {
                        resultsPanel
                    }

                    Spacer()
                }
                .padding(.bottom, AppTheme.Spacing.xl)
            }
            .navigationTitle("RFID Scanner")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Scanner Panel

    private var scannerPanel: some View {
        RSMSCard {
            VStack(spacing: AppTheme.Spacing.lg) {
                // Radar animation
                RadarView(isScanning: vm.sessionState == .scanning)
                    .frame(width: 160, height: 160)

                // State label
                Group {
                    switch vm.sessionState {
                    case .idle:
                        Text("Ready to Scan")
                            .font(AppTheme.Typography.subheadline)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    case .scanning:
                        VStack(spacing: AppTheme.Spacing.xs) {
                            Text("Scanning…")
                                .font(AppTheme.Typography.subheadline)
                                .foregroundStyle(AppTheme.Colors.accentBlue)
                            Text("\(vm.scannedItems.count) tags detected")
                                .font(AppTheme.Typography.caption)
                                .foregroundStyle(AppTheme.Colors.textTertiary)
                        }
                    case .complete:
                        VStack(spacing: AppTheme.Spacing.xs) {
                            Text("Scan Complete")
                                .font(AppTheme.Typography.subheadline)
                                .foregroundStyle(AppTheme.Colors.success)
                            Text("\(vm.scannedItems.count) items · \(String(format: "%.1f", vm.accuracyPercent))% accuracy")
                                .font(AppTheme.Typography.caption)
                                .foregroundStyle(AppTheme.Colors.textTertiary)
                        }
                    }
                }

                // Progress bar (scanning only)
                if vm.sessionState == .scanning {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3).fill(AppTheme.Colors.backgroundTertiary).frame(height: 4)
                            RoundedRectangle(cornerRadius: 3).fill(AppTheme.Colors.accentBlue)
                                .frame(width: geo.size.width * vm.scanProgress, height: 4)
                                .animation(.linear(duration: 0.3), value: vm.scanProgress)
                        }
                    }
                    .frame(height: 4)
                }

                // CTA
                HStack(spacing: AppTheme.Spacing.sm) {
                    if vm.sessionState == .scanning {
                        Button("Cancel") { vm.cancelScan() }
                            .font(AppTheme.Typography.bodyMedium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppTheme.Spacing.md)
                            .foregroundStyle(AppTheme.Colors.destructive)
                            .background(AppTheme.Colors.destructiveLight)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                    } else if vm.sessionState == .complete {
                        Button("New Scan") { vm.resetScan() }
                            .font(AppTheme.Typography.bodyMedium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppTheme.Spacing.md)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                            .background(AppTheme.Colors.backgroundSecondary)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                    } else {
                        Button("Start Scan") { vm.startScan() }
                            .font(AppTheme.Typography.bodyMedium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppTheme.Spacing.md)
                            .foregroundStyle(.white)
                            .background(AppTheme.Colors.accentBlue)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                    }
                }
            }
        }
    }

    // MARK: - Results Panel

    private var resultsPanel: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                if !vm.discrepancyItems.isEmpty {
                    SectionHeader(title: "Discrepancies (\(vm.discrepancyItems.count))")
                        .screenPadding()
                    VStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(vm.discrepancyItems) { item in
                            ScannedItemRow(item: item)
                        }
                    }
                    .screenPadding()
                }

                if !vm.accurateItems.isEmpty {
                    SectionHeader(title: "Verified (\(vm.accurateItems.count))")
                        .screenPadding()
                    VStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(vm.accurateItems) { item in
                            ScannedItemRow(item: item)
                        }
                    }
                    .screenPadding()
                }
            }
        }
    }
}

// MARK: - Radar Animation

private struct RadarView: View {
    let isScanning: Bool
    @State private var ripple1: CGFloat = 0
    @State private var ripple2: CGFloat = 0
    @State private var ripple3: CGFloat = 0

    var body: some View {
        ZStack {
            // Ripple rings
            ForEach([ripple1, ripple2, ripple3], id: \.self) { scale in
                Circle()
                    .stroke(AppTheme.Colors.accentBlue.opacity(0.15 * (1 - scale)), lineWidth: 1.5)
                    .scaleEffect(1 + scale)
            }

            // Core circle
            Circle()
                .fill(AppTheme.Colors.accentBlueLight)
                .frame(width: 80, height: 80)

            Image(systemName: "barcode.viewfinder")
                .font(.system(size: 36, weight: .thin))
                .foregroundStyle(isScanning ? AppTheme.Colors.accentBlue : AppTheme.Colors.textTertiary)
        }
        .onChange(of: isScanning) { _, scanning in
            if scanning { startRipples() }
        }
        .onAppear { if isScanning { startRipples() } }
    }

    private func startRipples() {
        withAnimation(.easeOut(duration: 1.4).repeatForever(autoreverses: false)) { ripple1 = 0.5 }
        withAnimation(.easeOut(duration: 1.4).delay(0.4).repeatForever(autoreverses: false)) { ripple2 = 0.5 }
        withAnimation(.easeOut(duration: 1.4).delay(0.8).repeatForever(autoreverses: false)) { ripple3 = 0.5 }
    }
}

// MARK: - Scanned Item Row

private struct ScannedItemRow: View {
    let item: RFIDScannedItem

    var body: some View {
        RSMSCard(padding: AppTheme.Spacing.sm) {
            HStack(spacing: AppTheme.Spacing.sm) {
                ZStack {
                    RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                        .fill(item.hasDiscrepancy ? AppTheme.Colors.destructiveLight : AppTheme.Colors.successLight)
                        .frame(width: 34, height: 34)
                    Image(systemName: item.hasDiscrepancy ? "exclamationmark.triangle.fill" : "checkmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(item.hasDiscrepancy ? AppTheme.Colors.destructive : AppTheme.Colors.success)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.productName).font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary).lineLimit(1)
                    Text(item.rfidTag).font(.system(size: 10, weight: .medium, design: .monospaced)).foregroundStyle(AppTheme.Colors.textTertiary)
                }

                Spacer()

                if item.hasDiscrepancy {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Expected: \(item.expectedLocation)").font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                        Text("Found: \(item.foundLocation)").font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.destructive)
                    }
                } else {
                    Text(item.foundLocation).font(AppTheme.Typography.captionMedium).foregroundStyle(AppTheme.Colors.success)
                }
            }
        }
    }
}
