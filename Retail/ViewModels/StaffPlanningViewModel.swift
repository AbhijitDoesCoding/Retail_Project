// StaffPlanningViewModel.swift
// Retail Store Management System

import SwiftUI
import Observation

@Observable
final class StaffPlanningViewModel {
    var staff: [StaffMember] = []
    var isLoading = false
    var showAddShiftSheet = false

    // New shift form state
    var newShiftStaffName: String = ""
    var newShiftRole: UserRole = .salesAssociate
    var newShiftStart: Date = Date.todayAt(hour: 9)
    var newShiftEnd: Date   = Date.todayAt(hour: 18)

    private let mock = MockDataService.shared

    @MainActor
    func load() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 400_000_000)
        staff = mock.staffOnShift()
        isLoading = false
    }

    @MainActor
    func addShift() {
        let newMember = StaffMember(
            name: newShiftStaffName.isEmpty ? "New Staff" : newShiftStaffName,
            initials: newShiftStaffName.initials,
            role: newShiftRole,
            shiftStatus: .scheduled,
            shiftStart: newShiftStart,
            shiftEnd: newShiftEnd
        )
        withAnimation(.spring(response: 0.4)) {
            staff.append(newMember)
        }
        showAddShiftSheet = false
        resetForm()
        HapticManager.success()
    }

    func toggleStatus(for member: StaffMember) {
        guard let idx = staff.firstIndex(where: { $0.id == member.id }) else { return }
        let next: ShiftStatus = staff[idx].shiftStatus == .onShift ? .onBreak : .onShift
        staff[idx].shiftStatus = next
        HapticManager.light()
    }

    private func resetForm() {
        newShiftStaffName = ""
        newShiftRole = .salesAssociate
        newShiftStart = Date.todayAt(hour: 9)
        newShiftEnd   = Date.todayAt(hour: 18)
    }
}
