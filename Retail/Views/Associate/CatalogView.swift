// CatalogView.swift
// Retail Store Management System — Sales Associate Tab

import SwiftUI

struct CatalogView: View {
    @State private var vm = CatalogViewModel()
    @Environment(\.appConfiguration) private var config

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Search & category filter
                    VStack(spacing: AppTheme.Spacing.sm) {
                        SearchBarView(text: $vm.searchText)
                            .onChange(of: vm.searchText) { _, _ in vm.onSearchChange() }

                        categoryFilter
                    }
                    .screenPadding()
                    .padding(.vertical, AppTheme.Spacing.sm)
                    .background(AppTheme.Colors.backgroundSecondary)

                    if vm.isLoading {
                        Spacer()
                        ProgressView().tint(AppTheme.Colors.accentBlue)
                        Spacer()
                    } else if vm.filteredProducts.isEmpty {
                        Spacer()
                        EmptyStateView(
                            sfSymbol: "bag.slash",
                            title: "No Products Found",
                            subtitle: "Try a different search term or category."
                        )
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: AppTheme.Spacing.sm) {
                                ForEach(vm.filteredProducts) { product in
                                    ProductCard(product: product, config: config)
                                        .onTapGesture { vm.selectedProduct = product }
                                }
                            }
                            .screenPadding()
                            .padding(.vertical, AppTheme.Spacing.sm)
                        }
                    }
                }
            }
            .navigationTitle("Catalog")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $vm.selectedProduct) { product in
                ProductDetailSheet(product: product, config: config)
            }
        }
        .task { await vm.load() }
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.xs) {
                categoryChip("All", nil)
                ForEach(ProductCategory.allCases, id: \.self) { cat in
                    categoryChip(cat.rawValue, cat)
                }
            }
        }
    }

    private func categoryChip(_ label: String, _ cat: ProductCategory?) -> some View {
        Button(action: {
            HapticManager.selection()
            vm.selectedCategory = cat
        }) {
            Text(label)
                .font(AppTheme.Typography.captionMedium)
                .foregroundStyle(vm.selectedCategory == cat ? .white : AppTheme.Colors.textSecondary)
                .padding(.horizontal, AppTheme.Spacing.md)
                .padding(.vertical, 7)
                .background(vm.selectedCategory == cat ? AppTheme.Colors.accentBlue : AppTheme.Colors.backgroundPrimary)
                .clipShape(Capsule())
                .overlay(Capsule().strokeBorder(vm.selectedCategory == cat ? Color.clear : AppTheme.Colors.separator, lineWidth: 1))
                .animation(.spring(response: 0.3), value: vm.selectedCategory)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Product Card

private struct ProductCard: View {
    let product: ProductItem
    let config: AppConfiguration

    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            // Image placeholder
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous)
                    .fill(AppTheme.Colors.backgroundSecondary)
                    .frame(height: 130)

                Image(systemName: product.category.sfSymbol)
                    .font(.system(size: 36, weight: .thin))
                    .foregroundStyle(AppTheme.Colors.accentBlue.opacity(0.3))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(product.name)
                    .font(AppTheme.Typography.captionMedium)
                    .foregroundStyle(AppTheme.Colors.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)

                Text(product.price.currencyFormatted(symbol: config.currencySymbol))
                    .font(AppTheme.Typography.bodyMedium)
                    .foregroundStyle(AppTheme.Colors.textPrimary)

                StatusBadge(
                    text: product.isAvailable ? "In Stock (\(product.stockQty))" : "Out of Stock",
                    color: product.isAvailable ? AppTheme.Colors.success : AppTheme.Colors.destructive,
                    size: .small
                )
            }
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }
        .background(AppTheme.Colors.backgroundPrimary)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous))
        .shadow(color: AppTheme.Shadow.card.color, radius: AppTheme.Shadow.card.radius, y: AppTheme.Shadow.card.y)
    }
}

// MARK: - Product Detail Sheet

struct ProductDetailSheet: View {
    let product: ProductItem
    let config: AppConfiguration
    @Environment(\.dismiss) private var dismiss
    @State private var quantity: Int = 1

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                    // Large image placeholder
                    ZStack {
                        RoundedRectangle(cornerRadius: AppTheme.Radius.lg, style: .continuous)
                            .fill(AppTheme.Colors.backgroundSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: 220)

                        VStack(spacing: AppTheme.Spacing.sm) {
                            Image(systemName: product.category.sfSymbol)
                                .font(.system(size: 64, weight: .thin))
                                .foregroundStyle(AppTheme.Colors.accentBlue.opacity(0.4))
                            Text(product.category.rawValue)
                                .font(AppTheme.Typography.captionMedium)
                                .foregroundStyle(AppTheme.Colors.textTertiary)
                        }
                    }

                    // Details
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(product.name)
                                .font(AppTheme.Typography.headline)
                                .foregroundStyle(AppTheme.Colors.textPrimary)
                            Text("SKU: \(product.sku)")
                                .font(AppTheme.Typography.micro)
                                .foregroundStyle(AppTheme.Colors.textTertiary)
                        }

                        HStack {
                            Text(product.price.currencyFormatted(symbol: config.currencySymbol))
                                .font(AppTheme.Typography.displayMedium)
                                .foregroundStyle(AppTheme.Colors.textPrimary)
                            Spacer()
                            StatusBadge(
                                text: product.isAvailable ? "In Stock (\(product.stockQty))" : "Out of Stock",
                                color: product.isAvailable ? AppTheme.Colors.success : AppTheme.Colors.destructive
                            )
                        }

                        Text(product.description)
                            .font(AppTheme.Typography.body)
                            .foregroundStyle(AppTheme.Colors.textSecondary)
                            .lineSpacing(4)
                    }

                    // Add to Cart
                    RSMSCard {
                        VStack(spacing: AppTheme.Spacing.md) {
                            HStack {
                                Text("Quantity")
                                    .font(AppTheme.Typography.bodyMedium)
                                    .foregroundStyle(AppTheme.Colors.textPrimary)
                                Spacer()
                                HStack(spacing: AppTheme.Spacing.md) {
                                    Button {
                                        if quantity > 1 { quantity -= 1; HapticManager.light() }
                                    } label: {
                                        Image(systemName: "minus.circle.fill")
                                            .font(.system(size: 24))
                                            .foregroundStyle(quantity > 1 ? AppTheme.Colors.accentBlue : AppTheme.Colors.backgroundTertiary)
                                    }
                                    Text("\(quantity)")
                                        .font(.system(size: 17, weight: .semibold, design: .monospaced))
                                        .frame(minWidth: 28)
                                    Button {
                                        quantity += 1; HapticManager.light()
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 24))
                                            .foregroundStyle(AppTheme.Colors.accentBlue)
                                    }
                                }
                            }

                            Button {
                                HapticManager.success()
                                dismiss()
                            } label: {
                                Text("Add to Cart — \((product.price * Double(quantity)).currencyFormatted(symbol: config.currencySymbol))")
                                    .font(AppTheme.Typography.bodyMedium)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, AppTheme.Spacing.md)
                                    .foregroundStyle(.white)
                                    .background(product.isAvailable ? AppTheme.Colors.accentBlue : AppTheme.Colors.backgroundTertiary)
                                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                            }
                            .disabled(!product.isAvailable)
                        }
                    }
                }
                .screenPadding()
                .padding(.vertical, AppTheme.Spacing.md)
            }
            .background(AppTheme.Colors.backgroundSecondary.ignoresSafeArea())
            .navigationTitle("Product Detail")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
        }
    }
}
