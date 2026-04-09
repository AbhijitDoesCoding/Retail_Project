// AppRootView.swift
// Retail Store Management System
// Navigation root: gates between Onboarding → Role Selector → Main App

import SwiftUI

struct AppRootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.appSession) private var session

    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView()
                    .transition(.opacity)
            } else if !session.isAuthenticated {
                RoleSelectorView()
                    .transition(.opacity)
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: hasCompletedOnboarding)
        .animation(.easeInOut(duration: 0.3), value: session.isAuthenticated)
    }
}

#Preview {
    AppRootView()
        .environment(\.appSession, AppSession())
        .environment(\.appConfiguration, AppConfiguration())
}
