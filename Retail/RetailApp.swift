//
// RetailApp.swift
// Retail Store Management System

import SwiftUI
import SwiftData

@main
struct RetailApp: App {

    @State private var session = AppSession()
    private let configuration = AppConfiguration()

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            StoreUser.self,
            Client.self,
            AppointmentRecord.self,
            Product.self,
            TransferOrder.self,
            StockAudit.self,
            SalesTarget.self
        ])
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false
        )
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(\.appSession, session)
                .environment(\.appConfiguration, configuration)
        }
        .modelContainer(sharedModelContainer)
    }
}
