// VisualMerchandisingViewModel.swift
// Retail Store Management System

import SwiftUI
import Observation

@Observable
final class VisualMerchandisingViewModel {
    var zones: [PlanogramZone] = []
    var selectedZone: PlanogramZone? = nil
    var isLoading = false

    var compliantCount: Int  { zones.filter { $0.isCompliant }.count  }
    var totalCount: Int      { zones.count }
    var compliancePercent: Double {
        guard totalCount > 0 else { return 0 }
        return Double(compliantCount) / Double(totalCount) * 100
    }

    private let mock = MockDataService.shared

    @MainActor
    func load() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 400_000_000)
        zones = mock.planogramZones()
        isLoading = false
    }

    @MainActor
    func toggleCompliance(for zone: PlanogramZone) {
        guard let idx = zones.firstIndex(where: { $0.id == zone.id }) else { return }
        withAnimation(.spring(response: 0.35)) {
            zones[idx].isCompliant.toggle()
        }
        HapticManager.light()
    }
}
