// Haptics.swift
// Retail Store Management System
// Centralised haptic feedback manager

import UIKit

// MARK: - Haptic Manager

enum HapticManager {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }

    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }

    // Convenience methods
    static func success() { notification(.success) }
    static func error()   { notification(.error)   }
    static func warning() { notification(.warning) }
    static func light()   { impact(.light)         }
    static func heavy()   { impact(.heavy)         }
}
