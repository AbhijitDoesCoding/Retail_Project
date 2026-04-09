// TransfersViewModel.swift
// Retail Store Management System

import SwiftUI
import Observation

enum TransferDirection {
    case inbound, outbound
}

@Observable
final class TransfersViewModel {
    var transfers: [TransferOrder] = []
    var selectedDirection: TransferDirection = .inbound
    var showCreateSheet = false
    var isLoading = false

    // Create transfer form
    var newFromStore: String = "PAR001"
    var newToStore: String = ""
    var newProductName: String = ""
    var newQuantity: Int = 1
    var newNotes: String = ""

    let storeCodes = ["PAR001", "LON001", "MIL001", "NYC001", "TOK001", "DXB001", "SGP001"]

    var inboundTransfers: [TransferOrder] {
        transfers.filter { $0.toStore == "PAR001" }
    }

    var outboundTransfers: [TransferOrder] {
        transfers.filter { $0.fromStore == "PAR001" }
    }

    var displayedTransfers: [TransferOrder] {
        selectedDirection == .inbound ? inboundTransfers : outboundTransfers
    }

    private let mock = MockDataService.shared

    @MainActor
    func load() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 400_000_000)
        transfers = mock.transferOrders()
        isLoading = false
    }

    @MainActor
    func createTransfer() {
        let newTransfer = TransferOrder(
            fromStore: newFromStore,
            toStore: newToStore.isEmpty ? "LON001" : newToStore,
            productId: UUID().uuidString,
            productName: newProductName.isEmpty ? "New Product" : newProductName,
            quantity: newQuantity,
            status: .pending,
            requestedByName: "Lucas Bernard",
            notes: newNotes
        )
        withAnimation(.spring(response: 0.4)) {
            transfers.insert(newTransfer, at: 0)
        }
        showCreateSheet = false
        resetForm()
        HapticManager.success()
    }

    @MainActor
    func markReceived(_ transfer: TransferOrder) {
        guard let idx = transfers.firstIndex(where: { $0.id == transfer.id }) else { return }
        withAnimation(.spring(response: 0.38)) {
            transfers[idx].status = .received
            transfers[idx].completedAt = Date()
        }
        HapticManager.success()
    }

    private func resetForm() {
        newFromStore = "PAR001"
        newToStore = ""
        newProductName = ""
        newQuantity = 1
        newNotes = ""
    }
}
