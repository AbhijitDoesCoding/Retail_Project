// DashboardViewModel.swift
// Retail Store Management System

import Foundation
import Observation

@Observable
final class DashboardViewModel {
    var kpiCards: [KPICard] = []
    var appointments: [AppointmentRecord] = []
    var staffOnShift: [StaffMember] = []
    var transferAlerts: [TransferOrder] = []
    var auditAlerts: [StockAudit] = []
    var shipments: [Shipment] = []
    var salesTarget: SalesTarget?
    var clientAlerts: [(client: Client, alertMessage: String)] = []
    var isLoading = false

    private let mock = MockDataService.shared

    @MainActor
    func load(for role: UserRole, associateId: String = "assoc-001") async {
        isLoading = true
        // Simulate async fetch
        try? await Task.sleep(nanoseconds: 600_000_000)

        kpiCards    = mock.kpiCards(for: role)
        appointments = mock.appointments(associateId: associateId)
        staffOnShift = mock.staffOnShift()
        transferAlerts = mock.transferOrders().filter { $0.status == .pending }
        auditAlerts  = mock.auditDiscrepancies().filter { $0.hasDiscrepancy }
        shipments    = mock.shipments().filter { !$0.isReceived }
        salesTarget  = mock.salesTargets().first
        clientAlerts = mock.clientAlerts()

        isLoading = false
    }
}
