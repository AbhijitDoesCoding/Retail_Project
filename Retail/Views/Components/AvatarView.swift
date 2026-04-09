// AvatarView.swift
// Retail Store Management System

import SwiftUI

struct AvatarView: View {
    let initials: String
    var size: CGFloat = 40
    var backgroundColor: Color = AppTheme.Colors.accentBlueLight
    var textColor: Color = AppTheme.Colors.accentBlue
    var ringColor: Color? = nil

    var body: some View {
        ZStack {
            Circle()
                .fill(backgroundColor)
                .frame(width: size, height: size)

            if let ring = ringColor {
                Circle()
                    .strokeBorder(ring, lineWidth: 2)
                    .frame(width: size, height: size)
            }

            Text(initials)
                .font(.system(size: size * 0.38, weight: .semibold, design: .default))
                .foregroundStyle(textColor)
        }
    }
}

// MARK: - Role avatar (uses role accent colour)
extension AvatarView {
    static func forRole(_ role: UserRole, initials: String, size: CGFloat = 40) -> AvatarView {
        AvatarView(
            initials: initials,
            size: size,
            backgroundColor: role.accentColor.opacity(0.12),
            textColor: role.accentColor,
            ringColor: nil
        )
    }
}

#Preview {
    HStack(spacing: 16) {
        AvatarView(initials: "CM")
        AvatarView(initials: "IF", size: 52, backgroundColor: AppTheme.Colors.tierVIP.opacity(0.12), textColor: AppTheme.Colors.tierVIP)
        AvatarView.forRole(.inventoryController, initials: "LB")
    }
    .padding()
}
