// CycleCountViewModel.swift
// Retail Store Management System

import Foundation
import Observation

@Observable
final class CycleCountViewModel {
    var zones: [AuditZone] = []
    var selectedZone: AuditZone? = nil
    var auditEntries: [AuditEntry] = []
    var showReviewSheet = false
    var isSubmitting = false
    var isLoading = false

    var discrepantEntries: [AuditEntry] {
        auditEntries.filter { $0.hasDiscrepancy }
    }

    var isAuditComplete: Bool {
        !auditEntries.isEmpty
    }

    private let mock = MockDataService.shared

    @MainActor
    func load() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 400_000_000)
        zones = mock.auditZones()
        isLoading = false
    }

    @MainActor
    func selectZone(_ zone: AuditZone) {
        selectedZone = zone
        auditEntries = mock.auditEntries(for: zone)
        HapticManager.selection()
    }

    func updatePhysicalQty(for entry: AuditEntry, qty: Int) {
        guard let idx = auditEntries.firstIndex(where: { $0.id == entry.id }) else { return }
        auditEntries[idx].physicalQty = max(0, qty)
    }

    @MainActor
    func submitAudit() async {
        isSubmitting = true
        try? await Task.sleep(nanoseconds: 900_000_000)

        // Mark zone as completed
        if let zone = selectedZone, let idx = zones.firstIndex(where: { $0.id == zone.id }) {
            zones[idx].isCompleted = true
        }

        isSubmitting = false
        showReviewSheet = false
        selectedZone = nil
        auditEntries = []
        HapticManager.success()
    }
}
