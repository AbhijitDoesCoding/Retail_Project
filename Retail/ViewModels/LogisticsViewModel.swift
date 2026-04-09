// LogisticsViewModel.swift
// Retail Store Management System

import SwiftUI
import Observation

@Observable
final class LogisticsViewModel {
    var shipments: [Shipment] = []
    var isLoading = false

    var pendingShipments: [Shipment] {
        shipments.filter { !$0.isReceived }.sorted { $0.eta < $1.eta }
    }

    var receivedShipments: [Shipment] {
        shipments.filter { $0.isReceived }
    }

    private let mock = MockDataService.shared

    @MainActor
    func load() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 400_000_000)
        shipments = mock.shipments()
        isLoading = false
    }

    @MainActor
    func markReceived(_ shipment: Shipment) {
        guard let idx = shipments.firstIndex(where: { $0.id == shipment.id }) else { return }
        withAnimation(.spring(response: 0.4)) {
            shipments[idx].isReceived = true
        }
        HapticManager.success()
    }

    func etaLabel(for shipment: Shipment) -> String {
        let hours = Int(shipment.eta.timeIntervalSinceNow / 3600)
        if hours < 0    { return "Overdue" }
        if hours < 1    { return "< 1 hr"  }
        if hours < 24   { return "in \(hours)h" }
        return "in \(hours / 24)d"
    }
}
