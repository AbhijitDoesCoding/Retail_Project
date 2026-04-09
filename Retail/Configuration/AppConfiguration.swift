// AppConfiguration.swift
// Retail Store Management System
// Inject via .environment(\.appConfiguration, config) at the root

import SwiftUI

// MARK: - App Configuration

struct AppConfiguration {
    var brandName: String = "Maison"
    var storeName: String = "Flagship — Paris"
    var currency: String = "EUR"
    var currencySymbol: String = "€"
    var locale: Locale = Locale(identifier: "fr_FR")
    var accentColor: Color = AppTheme.Colors.accentBlue
    var accentColorLight: Color = AppTheme.Colors.accentBlueLight

    // Programmatic logo: brand initial in a styled container
    var brandInitial: String = "M"
}

// MARK: - Environment Key

private struct AppConfigurationKey: EnvironmentKey {
    static let defaultValue = AppConfiguration()
}

extension EnvironmentValues {
    var appConfiguration: AppConfiguration {
        get { self[AppConfigurationKey.self] }
        set { self[AppConfigurationKey.self] = newValue }
    }
}
