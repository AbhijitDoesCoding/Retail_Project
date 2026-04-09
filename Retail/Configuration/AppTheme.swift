// AppTheme.swift
// Retail Store Management System
// Centralised design token system

import SwiftUI

// MARK: - App Theme Namespace

enum AppTheme {

    // MARK: Colors
    enum Colors {
        // Backgrounds
        static let backgroundPrimary   = Color.dynamic(light: Color(hex: "#FFFFFF"), dark: Color(hex: "#000000"))
        static let backgroundSecondary = Color.dynamic(light: Color(hex: "#F7F7F8"), dark: Color(hex: "#111111"))
        static let backgroundTertiary  = Color.dynamic(light: Color(hex: "#EFEFEF"), dark: Color(hex: "#1C1C1E"))
        static let backgroundQuaternary = Color.dynamic(light: Color(hex: "#E5E5EA"), dark: Color(hex: "#2C2C2E"))

        // Text
        static let textPrimary   = Color.dynamic(light: Color(hex: "#111111"), dark: Color(hex: "#FFFFFF"))
        static let textSecondary = Color.dynamic(light: Color(hex: "#6B6B6B"), dark: Color(hex: "#A0A0A5"))
        static let textTertiary  = Color.dynamic(light: Color(hex: "#ABABAB"), dark: Color(hex: "#636366"))
        static let textInverted  = Color.dynamic(light: Color(hex: "#FFFFFF"), dark: Color(hex: "#111111"))

        // Accent — Sophisticated subtle blue
        static let accentBlue      = Color.dynamic(light: Color(hex: "#3A6EA5"), dark: Color(hex: "#5B8CBE"))
        static let accentBlueLight = Color.dynamic(light: Color(hex: "#EAF1FA"), dark: Color(hex: "#1D2A38"))
        static let accentBlueDark  = Color.dynamic(light: Color(hex: "#1D4E89"), dark: Color(hex: "#7CADDD"))
        static let accentBlueMid   = Color.dynamic(light: Color(hex: "#2E5FA3"), dark: Color(hex: "#4D7BAE"))

        // Semantic
        static let success      = Color.dynamic(light: Color(hex: "#2D8653"), dark: Color(hex: "#32B36C"))
        static let successLight = Color.dynamic(light: Color(hex: "#E8F5EE"), dark: Color(hex: "#1A2620"))
        static let warning      = Color.dynamic(light: Color(hex: "#B8860B"), dark: Color(hex: "#D4B03C"))
        static let warningLight = Color.dynamic(light: Color(hex: "#FDF6E3"), dark: Color(hex: "#2A2518"))
        static let destructive  = Color.dynamic(light: Color(hex: "#C0392B"), dark: Color(hex: "#E04D3F"))
        static let destructiveLight = Color.dynamic(light: Color(hex: "#FDECEA"), dark: Color(hex: "#2A1A1A"))

        // Separators
        static let separator       = Color.dynamic(light: Color(hex: "#E0E0E0"), dark: Color(hex: "#38383A"))
        static let separatorStrong = Color.dynamic(light: Color(hex: "#C7C7CC"), dark: Color(hex: "#545458"))

        // Card shadow
        static let shadow = Color.dynamic(light: Color.black.opacity(0.06), dark: Color.black.opacity(0.3))

        // Tier colours
        static let tierVIP      = Color.dynamic(light: Color(hex: "#B8860B"), dark: Color(hex: "#D4B03C"))
        static let tierPremier  = Color.dynamic(light: Color(hex: "#3A6EA5"), dark: Color(hex: "#5B8CBE"))
        static let tierStandard = Color.dynamic(light: Color(hex: "#6B6B6B"), dark: Color(hex: "#A0A0A5"))
    }

    // MARK: Spacing
    enum Spacing {
        static let xs: CGFloat  = 4
        static let sm: CGFloat  = 8
        static let md: CGFloat  = 16
        static let lg: CGFloat  = 24
        static let xl: CGFloat  = 32
        static let xxl: CGFloat = 48
    }

    // MARK: Radius
    enum Radius {
        static let sm: CGFloat  = 8
        static let md: CGFloat  = 12
        static let lg: CGFloat  = 16
        static let xl: CGFloat  = 24
        static let pill: CGFloat = 999
    }

    // MARK: Typography
    enum Typography {
        static let displayLarge  = Font.system(size: 34, weight: .bold,   design: .default)
        static let displayMedium = Font.system(size: 28, weight: .bold,   design: .default)
        static let headline      = Font.system(size: 20, weight: .semibold, design: .default)
        static let subheadline   = Font.system(size: 17, weight: .semibold, design: .default)
        static let body          = Font.system(size: 17, weight: .regular,  design: .default)
        static let bodyMedium    = Font.system(size: 15, weight: .medium,   design: .default)
        static let caption       = Font.system(size: 13, weight: .regular,  design: .default)
        static let captionMedium = Font.system(size: 12, weight: .medium,   design: .default)
        static let micro         = Font.system(size: 11, weight: .semibold, design: .default)
    }

    // MARK: Shadow
    enum Shadow {
        static let card    = ShadowConfig(color: AppTheme.Colors.shadow, radius: 12, x: 0, y: 4)
        static let subtle  = ShadowConfig(color: AppTheme.Colors.shadow, radius: 4,  x: 0, y: 2)
        static let strong  = ShadowConfig(color: Color.black.opacity(0.12), radius: 24, x: 0, y: 8)
    }
}

// MARK: - Shadow Config Helper
struct ShadowConfig {
    let color: Color
    let radius: CGFloat
    let x: CGFloat
    let y: CGFloat
}

// MARK: - View Extensions for Theme

extension View {
    /// Applies the standard card style
    func rsmsCard(padding: CGFloat = AppTheme.Spacing.md) -> some View {
        self
            .padding(padding)
            .background(AppTheme.Colors.backgroundPrimary)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
            .shadow(
                color: AppTheme.Shadow.card.color,
                radius: AppTheme.Shadow.card.radius,
                x: AppTheme.Shadow.card.x,
                y: AppTheme.Shadow.card.y
            )
    }

    /// Standard horizontal screen padding
    func screenPadding() -> some View {
        self.padding(.horizontal, AppTheme.Spacing.md)
    }
}
