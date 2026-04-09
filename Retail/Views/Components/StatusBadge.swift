// StatusBadge.swift
// Retail Store Management System

import SwiftUI

struct StatusBadge: View {
    let text: String
    let color: Color
    var backgroundColor: Color? = nil
    var sfSymbol: String? = nil
    var size: BadgeSize = .regular

    enum BadgeSize { case small, regular }

    private var bg: Color { backgroundColor ?? color.opacity(0.12) }

    var body: some View {
        HStack(spacing: 3) {
            if let sym = sfSymbol {
                Image(systemName: sym)
                    .font(size == .small ? .system(size: 8, weight: .bold) : .system(size: 10, weight: .bold))
            }
            Text(text)
                .font(size == .small ? AppTheme.Typography.micro : AppTheme.Typography.captionMedium)
                .tracking(0.3)
        }
        .foregroundStyle(color)
        .padding(.horizontal, size == .small ? 6 : 8)
        .padding(.vertical, size == .small ? 3 : 4)
        .background(bg)
        .clipShape(Capsule())
    }
}

// MARK: - Convenience Initialisers

extension StatusBadge {
    static func tier(_ tier: ClientTier) -> StatusBadge {
        StatusBadge(text: tier.rawValue, color: tier.color, backgroundColor: tier.backgroundColor, sfSymbol: tier.sfSymbol)
    }

    static func transferStatus(_ status: TransferStatus) -> StatusBadge {
        StatusBadge(text: status.rawValue, color: status.color)
    }

    static func appointmentStatus(_ status: AppointmentStatus) -> StatusBadge {
        StatusBadge(text: status.rawValue, color: status.color)
    }

    static func shiftStatus(_ status: ShiftStatus) -> StatusBadge {
        StatusBadge(text: status.rawValue, color: status.color, size: .small)
    }
}

#Preview {
    VStack(spacing: 12) {
        StatusBadge.tier(.vip)
        StatusBadge.tier(.premier)
        StatusBadge.transferStatus(.inTransit)
        StatusBadge.appointmentStatus(.confirmed)
    }
    .padding()
}
