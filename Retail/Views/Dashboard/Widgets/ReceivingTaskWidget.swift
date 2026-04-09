// ReceivingTaskWidget.swift
// Retail Store Management System

import SwiftUI

struct ReceivingTaskWidget: View {
    let shipments: [Shipment]

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                SectionHeader(title: "Inbound Receiving",
                              actionLabel: shipments.isEmpty ? nil : "Logistics",
                              onAction: {})

                if shipments.isEmpty {
                    Text("No inbound shipments expected today.")
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                } else {
                    VStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(shipments.prefix(3)) { shipment in
                            ShipmentRow(shipment: shipment)
                            if shipment.id != shipments.prefix(3).last?.id {
                                Divider()
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct ShipmentRow: View {
    let shipment: Shipment

    private var etaLabel: String {
        let hours = Int(shipment.eta.timeIntervalSinceNow / 3600)
        if hours < 0    { return "Overdue" }
        if hours < 1    { return "< 1 hr" }
        if hours < 24   { return "in \(hours)h" }
        return "in \(hours / 24)d"
    }

    private var etaColor: Color {
        let hours = Int(shipment.eta.timeIntervalSinceNow / 3600)
        if hours < 0    { return AppTheme.Colors.destructive }
        if hours < 4    { return AppTheme.Colors.warning }
        return AppTheme.Colors.textTertiary
    }

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                    .fill(AppTheme.Colors.accentBlueLight)
                    .frame(width: 34, height: 34)
                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.Colors.accentBlue)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(shipment.origin)
                    .font(AppTheme.Typography.bodyMedium)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .lineLimit(1)
                Text("\(shipment.carrier)  ·  \(shipment.itemCount) items")
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            Spacer()

            Text(etaLabel)
                .font(AppTheme.Typography.captionMedium)
                .foregroundStyle(etaColor)
        }
    }
}
