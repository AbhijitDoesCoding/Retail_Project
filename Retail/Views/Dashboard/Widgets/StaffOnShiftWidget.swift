// StaffOnShiftWidget.swift
// Retail Store Management System

import SwiftUI

struct StaffOnShiftWidget: View {
    let staff: [StaffMember]

    var onShiftCount: Int {
        staff.filter { $0.shiftStatus == .onShift || $0.shiftStatus == .onBreak }.count
    }

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                HStack(alignment: .firstTextBaseline) {
                    Text("STAFF ON SHIFT")
                        .font(AppTheme.Typography.micro)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                        .kerning(0.8)
                    Spacer()
                    HStack(spacing: 4) {
                        Circle()
                            .fill(AppTheme.Colors.success)
                            .frame(width: 7, height: 7)
                        Text("\(onShiftCount) active")
                            .font(AppTheme.Typography.captionMedium)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.Spacing.md) {
                        ForEach(staff) { member in
                            StaffPillView(member: member)
                        }
                    }
                    .padding(.horizontal, 1)
                    .padding(.vertical, 2)
                }
            }
        }
    }
}

private struct StaffPillView: View {
    let member: StaffMember

    var body: some View {
        VStack(spacing: AppTheme.Spacing.xs) {
            ZStack(alignment: .bottomTrailing) {
                AvatarView.forRole(member.role, initials: member.initials, size: 44)
                Circle()
                    .fill(member.shiftStatus.color)
                    .frame(width: 11, height: 11)
                    .overlay(Circle().strokeBorder(.white, lineWidth: 2))
            }
            Text(member.name.split(separator: " ").first.map(String.init) ?? member.name)
                .font(AppTheme.Typography.micro)
                .foregroundStyle(AppTheme.Colors.textSecondary)
                .lineLimit(1)
        }
        .frame(width: 52)
    }
}
