// RFIDViewModel.swift
// Retail Store Management System

import SwiftUI
import Observation

enum ScanSessionState {
    case idle, scanning, complete
}

@Observable
final class RFIDViewModel {
    var sessionState: ScanSessionState = .idle
    var scannedItems: [RFIDScannedItem] = []
    var scanProgress: Double = 0.0
    var isLoading = false

    var discrepancyItems: [RFIDScannedItem] {
        scannedItems.filter { $0.hasDiscrepancy }
    }

    var accurateItems: [RFIDScannedItem] {
        scannedItems.filter { !$0.hasDiscrepancy }
    }

    var accuracyPercent: Double {
        guard !scannedItems.isEmpty else { return 0 }
        return (Double(accurateItems.count) / Double(scannedItems.count)) * 100
    }

    private let mock = MockDataService.shared
    private var scanTask: Task<Void, Never>?

    @MainActor
    func startScan() {
        sessionState = .scanning
        scannedItems = []
        scanProgress = 0
        HapticManager.impact(.medium)

        scanTask = Task { @MainActor in
            let mockItems = mock.rfidScannedItems()
            for (index, item) in mockItems.enumerated() {
                try? await Task.sleep(nanoseconds: 500_000_000)
                guard !Task.isCancelled else { return }
                withAnimation(.spring(response: 0.3)) {
                    scannedItems.append(item)
                    scanProgress = Double(index + 1) / Double(mockItems.count)
                }
                HapticManager.impact(.soft)
            }
            try? await Task.sleep(nanoseconds: 400_000_000)
            sessionState = .complete
            HapticManager.notification(.success)
        }
    }

    func cancelScan() {
        scanTask?.cancel()
        sessionState = .idle
        scannedItems = []
        scanProgress = 0
    }

    func resetScan() {
        sessionState = .idle
        scannedItems = []
        scanProgress = 0
    }
}
