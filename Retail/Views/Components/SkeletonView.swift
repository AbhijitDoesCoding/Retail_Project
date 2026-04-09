// SkeletonView.swift
// Retail Store Management System

import SwiftUI

// MARK: - Shimmer View (shimmer overlay)

struct ShimmerView: View {
    @State private var phase: CGFloat = -1

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width

            LinearGradient(
                stops: [
                    .init(color: Color.white.opacity(0), location: 0),
                    .init(color: Color.white.opacity(0.55), location: 0.5),
                    .init(color: Color.white.opacity(0), location: 1)
                ],
                startPoint: .leading,
                endPoint: .trailing
            )
            .frame(width: width * 2)
            .offset(x: phase * width * 2)
        }
        .onAppear {
            withAnimation(
                .linear(duration: 1.2).repeatForever(autoreverses: false)
            ) {
                phase = 1
            }
        }
    }
}

// MARK: - Skeleton Block

struct SkeletonBlock: View {
    var height: CGFloat = 16
    var width: CGFloat? = nil
    var cornerRadius: CGFloat = AppTheme.Radius.sm

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(AppTheme.Colors.backgroundTertiary)
            .frame(width: width, height: height)
            .overlay(ShimmerView())
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
    }
}

// MARK: - Dashboard Skeleton (card-level placeholder)

struct DashboardSkeletonView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            ForEach(0..<3, id: \.self) { _ in
                RSMSCard {
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        SkeletonBlock(height: 12, width: 100)
                        SkeletonBlock(height: 28, width: 160)
                        SkeletonBlock(height: 12, width: 80)
                    }
                }
            }
        }
        .screenPadding()
    }
}

#Preview {
    DashboardSkeletonView()
        .background(AppTheme.Colors.backgroundSecondary)
}
