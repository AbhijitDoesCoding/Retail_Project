// ApprovalsViewModel.swift
// Retail Store Management System

import SwiftUI
import Observation

@Observable
final class ApprovalsViewModel {
    var items: [ApprovalItem] = []
    var isLoading = false
    var filterType: ApprovalType? = nil

    var filteredItems: [ApprovalItem] {
        let pending = items.filter { !$0.isProcessed }
        guard let type = filterType else { return pending }
        return pending.filter { $0.type == type }
    }

    var processedItems: [ApprovalItem] {
        items.filter { $0.isProcessed }
    }

    private let mock = MockDataService.shared

    @MainActor
    func load() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 400_000_000)
        items = mock.approvalItems()
        isLoading = false
    }

    @MainActor
    func approve(item: ApprovalItem) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
            items[idx].isApproved = true
            items[idx].isProcessed = true
        }
        HapticManager.success()
    }

    @MainActor
    func reject(item: ApprovalItem) {
        guard let idx = items.firstIndex(where: { $0.id == item.id }) else { return }
        withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
            items[idx].isApproved = false
            items[idx].isProcessed = true
        }
        HapticManager.error()
    }
}
