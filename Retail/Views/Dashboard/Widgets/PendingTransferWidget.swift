// PendingTransferWidget.swift
// Retail Store Management System

import SwiftUI

struct PendingTransferWidget: View {
    let transfers: [TransferOrder]

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                SectionHeader(title: "Pending Transfers",
                              actionLabel: "View All",
                              onAction: {})

                if transfers.isEmpty {
                    Text("No pending transfers.")
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                } else {
                    VStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(transfers.prefix(3)) { transfer in
                            TransferAlertRow(transfer: transfer)
                            if transfer.id != transfers.prefix(3).last?.id {
                                Divider()
                            }
                        }
                    }

                    if transfers.count > 3 {
                        Text("+\(transfers.count - 3) more pending")
                            .font(AppTheme.Typography.captionMedium)
                            .foregroundStyle(AppTheme.Colors.accentBlue)
                    }
                }
            }
        }
    }
}

private struct TransferAlertRow: View {
    let transfer: TransferOrder

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                    .fill(AppTheme.Colors.warningLight)
                    .frame(width: 34, height: 34)
                Image(systemName: "arrow.left.arrow.right.circle.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(AppTheme.Colors.warning)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(transfer.productName)
                    .font(AppTheme.Typography.bodyMedium)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .lineLimit(1)

                Text("\(transfer.fromStore) → \(transfer.toStore)  ·  Qty \(transfer.quantity)")
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
            }

            Spacer()

            Text(transfer.requestedAt.timeAgoDisplay)
                .font(AppTheme.Typography.micro)
                .foregroundStyle(AppTheme.Colors.textTertiary)
        }
    }
}
