// DashboardView.swift
// Retail Store Management System

import SwiftUI

struct DashboardView: View {
    @Environment(\.appSession) private var session
    @Environment(\.appConfiguration) private var config
    @State private var vm = DashboardViewModel()

    private var mockClients: [Client] { MockDataService.shared.clients() }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                if vm.isLoading {
                    ScrollView {
                        DashboardSkeletonView()
                            .padding(.top, AppTheme.Spacing.md)
                    }
                } else {
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                            // Greeting header
                            greetingHeader
                                .screenPadding()
                                .padding(.top, AppTheme.Spacing.sm)

                            // KPI Cards grid
                            LazyVGrid(
                                columns: [GridItem(.flexible()), GridItem(.flexible())],
                                spacing: AppTheme.Spacing.sm
                            ) {
                                ForEach(vm.kpiCards) { card in
                                    KPICardWidget(card: card)
                                }
                            }
                            .screenPadding()

                            // Role-specific widgets
                            roleWidgets
                                .screenPadding()
                        }
                        .padding(.bottom, AppTheme.Spacing.xl)
                    }
                    .refreshable {
                        await vm.load(for: session.activeRole,
                                      associateId: session.currentUser?.id ?? "assoc-001")
                    }
                }
            }
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Section(session.activeRole.displayName) {
                            Button(role: .destructive) {
                                session.signOut()
                                HapticManager.light()
                            } label: {
                                Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                            }
                        }
                    } label: {
                        AvatarView(
                            initials: session.currentUser?.avatarInitials ?? "??",
                            size: 34,
                            backgroundColor: session.activeRole.accentColor.opacity(0.12),
                            textColor: session.activeRole.accentColor
                        )
                    }
                }
            }
        }
        .task {
            await vm.load(for: session.activeRole,
                          associateId: session.currentUser?.id ?? "assoc-001")
        }
    }

    // MARK: - Greeting Header

    private var greetingHeader: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(greetingText)
                .font(AppTheme.Typography.caption)
                .foregroundStyle(AppTheme.Colors.textTertiary)

            Text(session.currentUser?.name ?? "Welcome")
                .font(AppTheme.Typography.headline)
                .foregroundStyle(AppTheme.Colors.textPrimary)

            HStack(spacing: 4) {
                Image(systemName: "location.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(AppTheme.Colors.textTertiary)
                Text(config.storeName)
                    .font(AppTheme.Typography.caption)
                    .foregroundStyle(AppTheme.Colors.textTertiary)
            }
        }
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning," }
        if hour < 17 { return "Good afternoon," }
        return "Good evening,"
    }

    // MARK: - Role Widgets

    @ViewBuilder
    private var roleWidgets: some View {
        switch session.activeRole {
        case .corporateAdmin, .boutiqueManager:
            managerWidgets

        case .salesAssociate:
            associateWidgets

        case .inventoryController:
            inventoryWidgets
        }
    }

    // Manager
    @ViewBuilder
    private var managerWidgets: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            if let target = vm.salesTarget {
                SalesTargetWidget(target: target)
            }
            StaffOnShiftWidget(staff: vm.staffOnShift)
            VIPAppointmentWidget(appointments: vm.appointments, clients: mockClients)
        }
    }

    // Sales Associate
    @ViewBuilder
    private var associateWidgets: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            CommissionGoalWidget(cards: vm.kpiCards)
            PersonalAppointmentWidget(appointments: vm.appointments)
            ClientAlertWidget(alerts: vm.clientAlerts)
        }
    }

    // Inventory Controller
    @ViewBuilder
    private var inventoryWidgets: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            PendingTransferWidget(transfers: vm.transferAlerts)
            AuditDiscrepancyWidget(audits: vm.auditAlerts)
            ReceivingTaskWidget(shipments: vm.shipments)
        }
    }
}
