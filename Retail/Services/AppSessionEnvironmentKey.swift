// AppSessionEnvironmentKey.swift
// Retail Store Management System
// EnvironmentKey so AppSession can be injected via .environment(\.appSession, session)

import SwiftUI

private struct AppSessionKey: EnvironmentKey {
    static let defaultValue: AppSession = AppSession()
}

extension EnvironmentValues {
    var appSession: AppSession {
        get { self[AppSessionKey.self] }
        set { self[AppSessionKey.self] = newValue }
    }
}
