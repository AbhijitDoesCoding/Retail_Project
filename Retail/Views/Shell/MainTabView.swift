// MainTabView.swift
// Retail Store Management System

import SwiftUI

struct MainTabView: View {
    @Environment(\.appSession) private var session
    @State private var selectedTab: TabItem = .dashboard

    private var tabs: [TabItem] {
        TabItem.tabs(for: session.activeRole)
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(tabs, id: \.self) { tab in
                tabContent(for: tab)
                    .tabItem {
                        Label(tab.label, systemImage: tab.sfSymbol)
                    }
                    .tag(tab)
            }
        }
        .tint(AppTheme.Colors.accentBlue)
        .onChange(of: session.activeRole) { _, _ in
            selectedTab = .dashboard
        }
    }

    @ViewBuilder
    private func tabContent(for tab: TabItem) -> some View {
        switch tab {
        case .dashboard:
            DashboardView()
        case .staffPlanning:
            StaffPlanningView()
        case .visualMerchandising:
            VisualMerchandisingView()
        case .approvals:
            ApprovalsView()
        case .clienteling:
            ClientelingView()
        case .catalog:
            CatalogView()
        case .appointments:
            AppointmentsView()
        case .pos:
            POSView()
        case .rfidScanner:
            RFIDScannerView()
        case .transfers:
            TransfersView()
        case .cycleCounts:
            CycleCountView()
        case .logistics:
            LogisticsView()
        }
    }
}
