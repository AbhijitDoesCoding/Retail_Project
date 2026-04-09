// AppSession.swift
// Retail Store Management System
// Global auth/session state — injected via .environment at root

import Foundation
import Observation

// MARK: - App Session

@Observable
final class AppSession {
    var currentUser: StoreUser?
    var activeRole: UserRole = .salesAssociate
    var isAuthenticated: Bool = false

    // Simulates an async sign-in
    @MainActor
    func signIn(as role: UserRole) async {
        // Simulate network latency
        try? await Task.sleep(nanoseconds: 300_000_000) // 0.3s

        let mockUser = makeMockUser(for: role)
        self.currentUser = mockUser
        self.activeRole = role
        self.isAuthenticated = true
    }

    @MainActor
    func signOut() {
        self.currentUser = nil
        self.isAuthenticated = false
        self.activeRole = .salesAssociate
    }

    // MARK: - Permission Checks

    var canApproveRequests: Bool {
        activeRole == .corporateAdmin || activeRole == .boutiqueManager
    }

    var canAccessInventoryTools: Bool {
        activeRole == .inventoryController || activeRole == .corporateAdmin
    }

    var canViewAllStaff: Bool {
        activeRole.isManager
    }

    // MARK: - Private

    private func makeMockUser(for role: UserRole) -> StoreUser {
        switch role {
        case .corporateAdmin:
            return StoreUser(
                id: "admin-001",
                name: "Alexandre Dupont",
                email: "a.dupont@maison.com",
                role: role,
                storeCode: "HQ"
            )
        case .boutiqueManager:
            return StoreUser(
                id: "mgr-001",
                name: "Sophie Leclerc",
                email: "s.leclerc@maison.com",
                role: role,
                storeCode: "PAR001"
            )
        case .salesAssociate:
            return StoreUser(
                id: "assoc-001",
                name: "Camille Martin",
                email: "c.martin@maison.com",
                role: role,
                storeCode: "PAR001"
            )
        case .inventoryController:
            return StoreUser(
                id: "inv-001",
                name: "Lucas Bernard",
                email: "l.bernard@maison.com",
                role: role,
                storeCode: "PAR001"
            )
        }
    }
}
