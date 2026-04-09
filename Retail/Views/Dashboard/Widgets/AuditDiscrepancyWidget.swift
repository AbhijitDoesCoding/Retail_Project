// AuditDiscrepancyWidget.swift
// Retail Store Management System

import SwiftUI

struct AuditDiscrepancyWidget: View {
    let audits: [StockAudit]

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                HStack {
                    SectionHeader(title: "Audit Discrepancies")
                    Spacer()
                    if !audits.isEmpty {
                        StatusBadge(text: "\(audits.count) flagged", color: AppTheme.Colors.destructive)
                    }
                }

                if audits.isEmpty {
                    HStack(spacing: AppTheme.Spacing.xs) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(AppTheme.Colors.success)
                        Text("No discrepancies found.")
                            .font(AppTheme.Typography.caption)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    }
                } else {
                    VStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(audits.prefix(3)) { audit in
                            DiscrepancyRow(audit: audit)
                            if audit.id != audits.prefix(3).last?.id {
                                Divider()
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct DiscrepancyRow: View {
    let audit: StockAudit

    private var deltaText: String {
        audit.discrepancy > 0 ? "+\(audit.discrepancy)" : "\(audit.discrepancy)"
    }

    private var deltaColor: Color {
        audit.discrepancy > 0 ? AppTheme.Colors.warning : AppTheme.Colors.destructive
    }

    var body: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                    .fill(AppTheme.Colors.destructiveLight)
                    .frame(width: 34, height: 34)
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(AppTheme.Colors.destructive)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(audit.productName)
                    .font(AppTheme.Typography.bodyMedium)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .lineLimit(1)
                Text("Zone \(audit.zoneCode)  ·  SKU \(audit.sku)")
                    .font(AppTheme.Typography.micro)
                    .foregroundStyle(AppTheme.Colors.textTertiary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 1) {
                Text(deltaText)
                    .font(.system(size: 15, weight: .bold, design: .monospaced))
                    .foregroundStyle(deltaColor)
                Text("vs sys")
                    .font(AppTheme.Typography.micro)
                    .foregroundStyle(AppTheme.Colors.textTertiary)
            }
        }
    }
}
