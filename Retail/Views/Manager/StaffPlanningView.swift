// StaffPlanningView.swift
// Retail Store Management System — Manager Tab

import SwiftUI

struct StaffPlanningView: View {
    @State private var vm = StaffPlanningViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                if vm.isLoading {
                    ProgressView()
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                            // Summary banner
                            summaryBanner
                                .screenPadding()
                                .padding(.top, AppTheme.Spacing.sm)

                            // Staff list
                            SectionHeader(title: "Today's Roster")
                                .screenPadding()

                            VStack(spacing: AppTheme.Spacing.sm) {
                                ForEach(vm.staff) { member in
                                    StaffRow(member: member) {
                                        vm.toggleStatus(for: member)
                                    }
                                }
                            }
                            .screenPadding()
                        }
                        .padding(.bottom, AppTheme.Spacing.xl)
                    }
                }
            }
            .navigationTitle("Staff Planning")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        vm.showAddShiftSheet = true
                        HapticManager.light()
                    } label: {
                        Image(systemName: "plus")
                    }
                    .tint(AppTheme.Colors.accentBlue)
                }
            }
            .sheet(isPresented: $vm.showAddShiftSheet) {
                AddShiftSheet(vm: vm)
            }
        }
        .task { await vm.load() }
    }

    private var summaryBanner: some View {
        RSMSCard {
            HStack(spacing: AppTheme.Spacing.lg) {
                statBlock(
                    value: "\(vm.staff.filter { $0.shiftStatus == .onShift }.count)",
                    label: "On Shift",
                    color: AppTheme.Colors.success
                )
                Divider().frame(height: 36)
                statBlock(
                    value: "\(vm.staff.filter { $0.shiftStatus == .onBreak }.count)",
                    label: "On Break",
                    color: AppTheme.Colors.warning
                )
                Divider().frame(height: 36)
                statBlock(
                    value: "\(vm.staff.filter { $0.shiftStatus == .scheduled }.count)",
                    label: "Scheduled",
                    color: AppTheme.Colors.accentBlue
                )
                Divider().frame(height: 36)
                statBlock(
                    value: "\(vm.staff.count)",
                    label: "Total",
                    color: AppTheme.Colors.textSecondary
                )
            }
            .frame(maxWidth: .infinity)
        }
    }

    private func statBlock(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(color)
            Text(label)
                .font(AppTheme.Typography.micro)
                .foregroundStyle(AppTheme.Colors.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Staff Row

private struct StaffRow: View {
    let member: StaffMember
    let onToggle: () -> Void

    var body: some View {
        RSMSCard(padding: AppTheme.Spacing.sm) {
            HStack(spacing: AppTheme.Spacing.md) {
                AvatarView.forRole(member.role, initials: member.initials)

                VStack(alignment: .leading, spacing: 2) {
                    Text(member.name)
                        .font(AppTheme.Typography.bodyMedium)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                    Text(member.role.displayName)
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    StatusBadge.shiftStatus(member.shiftStatus)

                    if let start = member.shiftStart, let end = member.shiftEnd {
                        Text("\(start.shortTimeString)–\(end.shortTimeString)")
                            .font(AppTheme.Typography.micro)
                            .foregroundStyle(AppTheme.Colors.textTertiary)
                    }
                }

                Button(action: onToggle) {
                    Image(systemName: member.shiftStatus == .onShift ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(member.shiftStatus == .onShift ? AppTheme.Colors.warning : AppTheme.Colors.success)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - Add Shift Sheet

private struct AddShiftSheet: View {
    @Bindable var vm: StaffPlanningViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Staff Member") {
                    TextField("Full Name", text: $vm.newShiftStaffName)

                    Picker("Role", selection: $vm.newShiftRole) {
                        ForEach(UserRole.allCases) { role in
                            Text(role.displayName).tag(role)
                        }
                    }
                }

                Section("Shift Hours") {
                    DatePicker("Start", selection: $vm.newShiftStart, displayedComponents: .hourAndMinute)
                    DatePicker("End",   selection: $vm.newShiftEnd,   displayedComponents: .hourAndMinute)
                }
            }
            .navigationTitle("Add Shift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { vm.showAddShiftSheet = false }
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") { vm.addShift() }
                        .fontWeight(.semibold)
                        .foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
