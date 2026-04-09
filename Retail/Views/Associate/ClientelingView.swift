// ClientelingView.swift
// Retail Store Management System — Sales Associate Tab

import SwiftUI

struct ClientelingView: View {
    @Environment(\.appConfiguration) private var config
    @State private var clients: [Client] = []
    @State private var searchText: String = ""
    @State private var selectedTier: ClientTier? = nil
    @State private var isLoading = true
    @State private var selectedClient: Client? = nil

    private var filteredClients: [Client] {
        var result = clients
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.email.localizedCaseInsensitiveContains(searchText)
            }
        }
        if let tier = selectedTier {
            result = result.filter { $0.tier == tier }
        }
        return result.sorted { $0.totalPurchaseValue > $1.totalPurchaseValue }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Sticky search + filter
                    VStack(spacing: AppTheme.Spacing.sm) {
                        SearchBarView(text: $searchText)
                        tierFilter
                    }
                    .screenPadding()
                    .padding(.vertical, AppTheme.Spacing.sm)
                    .background(AppTheme.Colors.backgroundSecondary)

                    if filteredClients.isEmpty && !isLoading {
                        Spacer()
                        EmptyStateView(
                            sfSymbol: "person.2.slash",
                            title: "No Clients Found",
                            subtitle: "Try adjusting your search or filter."
                        )
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: AppTheme.Spacing.sm) {
                                ForEach(filteredClients) { client in
                                    ClientRow(client: client, config: config)
                                        .onTapGesture { selectedClient = client }
                                        .shimmer(active: isLoading)
                                }
                            }
                            .screenPadding()
                            .padding(.vertical, AppTheme.Spacing.sm)
                        }
                    }
                }
            }
            .navigationTitle("Clienteling")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedClient) { client in
                ClientDetailSheet(client: client, config: config)
            }
        }
        .task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            clients = MockDataService.shared.clients()
            isLoading = false
        }
    }

    private var tierFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.xs) {
                filterChip("All", isSelected: selectedTier == nil, color: AppTheme.Colors.accentBlue) { selectedTier = nil }
                ForEach(ClientTier.allCases, id: \.self) { tier in
                    filterChip(tier.rawValue, isSelected: selectedTier == tier, color: tier.color) {
                        selectedTier = selectedTier == tier ? nil : tier
                    }
                }
            }
        }
    }

    private func filterChip(_ label: String, isSelected: Bool, color: Color, onTap: @escaping () -> Void) -> some View {
        Button(action: { HapticManager.selection(); onTap() }) {
            Text(label)
                .font(AppTheme.Typography.captionMedium)
                .foregroundStyle(isSelected ? .white : AppTheme.Colors.textSecondary)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, 7)
                .background(isSelected ? color : AppTheme.Colors.backgroundPrimary)
                .clipShape(Capsule())
                .overlay(Capsule().strokeBorder(isSelected ? Color.clear : AppTheme.Colors.separator, lineWidth: 1))
                .animation(.spring(response: 0.3), value: isSelected)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Client Row

private struct ClientRow: View {
    let client: Client
    let config: AppConfiguration

    var body: some View {
        RSMSCard(padding: AppTheme.Spacing.sm) {
            HStack(spacing: AppTheme.Spacing.md) {
                AvatarView(
                    initials: client.initials,
                    size: 46,
                    backgroundColor: client.tier.backgroundColor,
                    textColor: client.tier.color
                )

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: AppTheme.Spacing.xs) {
                        Text(client.name)
                            .font(AppTheme.Typography.bodyMedium)
                            .foregroundStyle(AppTheme.Colors.textPrimary)
                        StatusBadge.tier(client.tier)
                    }
                    Text(client.email)
                        .font(AppTheme.Typography.caption)
                        .foregroundStyle(AppTheme.Colors.textSecondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(client.totalPurchaseValue.currencyFormatted(symbol: config.currencySymbol))
                        .font(AppTheme.Typography.bodyMedium)
                        .foregroundStyle(AppTheme.Colors.textPrimary)
                    if let date = client.lastVisitDate {
                        Text(date.timeAgoDisplay)
                            .font(AppTheme.Typography.micro)
                            .foregroundStyle(AppTheme.Colors.textTertiary)
                    }
                }
            }
        }
    }
}

// MARK: - Client Detail Sheet

struct ClientDetailSheet: View {
    let client: Client
    let config: AppConfiguration
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.Spacing.lg) {
                    // Header
                    VStack(spacing: AppTheme.Spacing.sm) {
                        AvatarView(
                            initials: client.initials,
                            size: 72,
                            backgroundColor: client.tier.backgroundColor,
                            textColor: client.tier.color
                        )
                        Text(client.name)
                            .font(AppTheme.Typography.headline)
                            .foregroundStyle(AppTheme.Colors.textPrimary)
                        StatusBadge.tier(client.tier)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, AppTheme.Spacing.sm)

                    // Spend stat
                    RSMSCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Lifetime Spend")
                                    .font(AppTheme.Typography.captionMedium)
                                    .foregroundStyle(AppTheme.Colors.textTertiary)
                                Text(client.totalPurchaseValue.currencyFormatted(symbol: config.currencySymbol))
                                    .font(AppTheme.Typography.headline)
                                    .foregroundStyle(AppTheme.Colors.textPrimary)
                            }
                            Spacer()
                            Image(systemName: "eurosign.circle.fill")
                                .font(.system(size: 32, weight: .thin))
                                .foregroundStyle(AppTheme.Colors.accentBlueLight)
                        }
                    }

                    // Contact details
                    RSMSCard {
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                            detailRow(label: "Email",      value: client.email)
                            Divider()
                            detailRow(label: "Phone",      value: client.phone.isEmpty ? "—" : client.phone)
                            Divider()
                            detailRow(label: "Last Visit",
                                      value: client.lastVisitDate.map { $0.shortDateString } ?? "Never")
                            if !client.notes.isEmpty {
                                Divider()
                                detailRow(label: "Notes", value: client.notes)
                            }
                        }
                    }
                }
                .screenPadding()
                .padding(.bottom, AppTheme.Spacing.xl)
            }
            .background(AppTheme.Colors.backgroundSecondary.ignoresSafeArea())
            .navigationTitle("Client Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
        }
    }

    private func detailRow(label: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(AppTheme.Typography.micro)
                .foregroundStyle(AppTheme.Colors.textTertiary)
            Text(value)
                .font(AppTheme.Typography.body)
                .foregroundStyle(AppTheme.Colors.textPrimary)
        }
    }
}
