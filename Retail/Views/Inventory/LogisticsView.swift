// LogisticsView.swift
// Retail Store Management System — Inventory Controller Tab

import SwiftUI

struct LogisticsView: View {
    @State private var vm = LogisticsViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                if vm.isLoading {
                    ProgressView().tint(AppTheme.Colors.accentBlue)
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                            // Pending shipments
                            if !vm.pendingShipments.isEmpty {
                                SectionHeader(title: "Expected Inbound (\(vm.pendingShipments.count))")
                                    .screenPadding().padding(.top, AppTheme.Spacing.sm)

                                ForEach(vm.pendingShipments) { shipment in
                                    ShipmentCard(shipment: shipment, etaLabel: vm.etaLabel(for: shipment)) {
                                        vm.markReceived(shipment)
                                    }
                                    .transition(.asymmetric(insertion: .scale, removal: .move(edge: .trailing).combined(with: .opacity)))
                                }
                                .screenPadding()
                                .animation(.spring(response: 0.4), value: vm.pendingShipments.map { $0.id })
                            }

                            // Received shipments
                            if !vm.receivedShipments.isEmpty {
                                SectionHeader(title: "Received Today (\(vm.receivedShipments.count))")
                                    .screenPadding().padding(.top, AppTheme.Spacing.sm)

                                ForEach(vm.receivedShipments) { shipment in
                                    ShipmentCard(shipment: shipment, etaLabel: "Received", isReceived: true, onMarkReceived: nil)
                                }
                                .screenPadding()
                            }

                            if vm.pendingShipments.isEmpty && vm.receivedShipments.isEmpty {
                                EmptyStateView(sfSymbol: "shippingbox", title: "No Shipments", subtitle: "No inbound shipments scheduled at this time.")
                                    .screenPadding()
                            }
                        }
                        .padding(.bottom, AppTheme.Spacing.xl)
                    }
                    .refreshable { await vm.load() }
                }
            }
            .navigationTitle("Logistics")
            .navigationBarTitleDisplayMode(.large)
        }
        .task { await vm.load() }
    }
}

// MARK: - Shipment Card

private struct ShipmentCard: View {
    let shipment: Shipment
    let etaLabel: String
    var isReceived: Bool = false
    let onMarkReceived: (() -> Void)?

    private var etaColor: Color {
        guard !isReceived else { return AppTheme.Colors.success }
        let hours = Int(shipment.eta.timeIntervalSinceNow / 3600)
        if hours < 0  { return AppTheme.Colors.destructive }
        if hours < 4  { return AppTheme.Colors.warning }
        return AppTheme.Colors.textTertiary
    }

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                HStack {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        ZStack {
                            RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                                .fill(isReceived ? AppTheme.Colors.successLight : AppTheme.Colors.accentBlueLight)
                                .frame(width: 38, height: 38)
                            Image(systemName: isReceived ? "checkmark.circle.fill" : "shippingbox.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(isReceived ? AppTheme.Colors.success : AppTheme.Colors.accentBlue)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(shipment.origin).font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary)
                            Text(shipment.carrier).font(AppTheme.Typography.caption).foregroundStyle(AppTheme.Colors.textSecondary)
                        }
                    }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(etaLabel).font(AppTheme.Typography.captionMedium).foregroundStyle(etaColor)
                        Text("\(shipment.itemCount) items").font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                    }
                }

                HStack {
                    Image(systemName: "number").font(.system(size: 10)).foregroundStyle(AppTheme.Colors.textTertiary)
                    Text(shipment.trackingNumber)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                }

                if !isReceived, let action = onMarkReceived {
                    Button(action: action) {
                        Text("Mark as Received")
                            .font(AppTheme.Typography.captionMedium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .foregroundStyle(.white)
                            .background(AppTheme.Colors.success)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
                    }
                }
            }
        }
    }
}
