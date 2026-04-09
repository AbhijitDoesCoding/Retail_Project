// OnboardingView.swift
// Retail Store Management System

import SwiftUI

// MARK: - Onboarding Page Model

private struct OnboardingPage: Identifiable {
    let id = UUID()
    let sfSymbol: String
    let title: String
    let subtitle: String
    let accentColor: Color
}

// MARK: - Onboarding View

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.appConfiguration) private var config

    @State private var currentPage = 0
    @State private var appeared = false

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            sfSymbol: "sparkles",
            title: "Welcome to Maison",
            subtitle: "Your luxury retail command centre — everything you need, exactly where you need it.",
            accentColor: AppTheme.Colors.accentBlue
        ),
        OnboardingPage(
            sfSymbol: "person.2.fill",
            title: "Know Your Client",
            subtitle: "Clienteling tools to nurture VIP relationships, personalise every interaction, and anticipate every need.",
            accentColor: Color(hex: "#2D8653")
        ),
        OnboardingPage(
            sfSymbol: "shippingbox.fill",
            title: "Inventory Mastered",
            subtitle: "Real-time stock visibility, RFID scanning, and seamless transfers across every boutique worldwide.",
            accentColor: Color(hex: "#7B4FA6")
        )
    ]

    var body: some View {
        ZStack {
            AppTheme.Colors.backgroundPrimary.ignoresSafeArea()

            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    if currentPage < pages.count - 1 {
                        Button("Skip") {
                            completeOnboarding()
                        }
                        .font(AppTheme.Typography.bodyMedium)
                        .foregroundStyle(AppTheme.Colors.textTertiary)
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.top, AppTheme.Spacing.md)
                .frame(height: 44)

                // Swipeable page content
                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        OnboardingPageView(page: page)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.spring(response: 0.45, dampingFraction: 0.8), value: currentPage)

                // Dot indicators
                HStack(spacing: AppTheme.Spacing.xs) {
                    ForEach(0..<pages.count, id: \.self) { idx in
                        Capsule()
                            .fill(idx == currentPage
                                  ? pages[currentPage].accentColor
                                  : AppTheme.Colors.backgroundQuaternary)
                            .frame(width: idx == currentPage ? 20 : 6, height: 6)
                            .animation(.spring(response: 0.35), value: currentPage)
                    }
                }
                .padding(.bottom, AppTheme.Spacing.lg)

                // CTA Button
                Group {
                    if currentPage < pages.count - 1 {
                        Button {
                            withAnimation { currentPage += 1 }
                            HapticManager.selection()
                        } label: {
                            HStack {
                                Text("Continue")
                                Image(systemName: "arrow.right")
                            }
                            .font(AppTheme.Typography.bodyMedium)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppTheme.Spacing.md)
                            .background(pages[currentPage].accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                        }
                    } else {
                        Button {
                            completeOnboarding()
                        } label: {
                            HStack {
                                Text("Get Started")
                                Image(systemName: "arrow.right")
                            }
                            .font(AppTheme.Typography.bodyMedium)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AppTheme.Spacing.md)
                            .background(pages[currentPage].accentColor)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                        }
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
    }

    private func completeOnboarding() {
        HapticManager.success()
        withAnimation(.spring(response: 0.45)) {
            hasCompletedOnboarding = true
        }
    }
}

// MARK: - Individual Page View

private struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var appeared = false

    var body: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Spacer()

            // Large icon with gradient halo
            ZStack {
                Circle()
                    .fill(page.accentColor.opacity(0.08))
                    .frame(width: 160, height: 160)

                Circle()
                    .fill(page.accentColor.opacity(0.14))
                    .frame(width: 120, height: 120)

                Image(systemName: page.sfSymbol)
                    .font(.system(size: 56, weight: .thin))
                    .foregroundStyle(page.accentColor)
            }
            .scaleEffect(appeared ? 1 : 0.7)
            .opacity(appeared ? 1 : 0)

            // Text
            VStack(spacing: AppTheme.Spacing.sm) {
                Text(page.title)
                    .font(AppTheme.Typography.displayMedium)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .multilineTextAlignment(.center)

                Text(page.subtitle)
                    .font(AppTheme.Typography.body)
                    .foregroundStyle(AppTheme.Colors.textSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, AppTheme.Spacing.lg)
            }
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 16)

            Spacer()
            Spacer()
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.75)) {
                appeared = true
            }
        }
        .onDisappear { appeared = false }
    }
}
