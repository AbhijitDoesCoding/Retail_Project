// POSView.swift
// Retail Store Management System — Sales Associate Tab

import SwiftUI

struct POSView: View {
    @Environment(\.appConfiguration) private var config
    @State private var vm = POSViewModel()
    @State private var productSearchText: String = ""
    @State private var searchedProducts: [ProductItem] = MockDataService.shared.products()

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                if vm.showSuccessAnimation {
                    PaymentSuccessView()
                } else {
                    VStack(spacing: 0) {
                        // Product search bar
                        SearchBarView(text: $productSearchText)
                            .onChange(of: productSearchText) { _, q in
                                searchedProducts = MockDataService.shared.products(query: q)
                            }
                            .screenPadding()
                            .padding(.vertical, AppTheme.Spacing.sm)
                            .background(AppTheme.Colors.backgroundSecondary)

                        if vm.cartItems.isEmpty {
                            emptyCartPlaceholder
                        } else {
                            cartContent
                        }
                    }
                }

                if vm.isProcessingPayment {
                    LoadingOverlay(message: "Processing payment…")
                }
            }
            .navigationTitle("Cart")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !vm.cartItems.isEmpty {
                        Button(role: .destructive) { vm.clearCart() } label: {
                            Text("Clear")
                                .font(AppTheme.Typography.bodyMedium)
                                .foregroundStyle(AppTheme.Colors.destructive)
                        }
                    }
                }
            }
            .sheet(isPresented: $vm.showChargeConfirmation) {
                ConfirmationSheet(
                    title: "Confirm Payment",
                    message: "Charge \(vm.grandTotal.currencyFormatted(symbol: config.currencySymbol)) for \(vm.itemCount) item\(vm.itemCount == 1 ? "" : "s")?",
                    confirmLabel: "Charge \(vm.grandTotal.currencyFormatted(symbol: config.currencySymbol))",
                    isLoading: vm.isProcessingPayment,
                    onConfirm: { Task { await vm.processPayment() } },
                    isPresented: $vm.showChargeConfirmation
                )
            }
        }
    }

    // MARK: - Cart Content

    private var cartContent: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: AppTheme.Spacing.sm) {
                    SectionHeader(title: "Items in Cart (\(vm.itemCount))")
                        .screenPadding()
                        .padding(.top, AppTheme.Spacing.sm)

                    ForEach(vm.cartItems) { item in
                        CartItemRow(item: item, config: config,
                                    onIncrease: { vm.updateQuantity(item, quantity: item.quantity + 1) },
                                    onDecrease: { vm.updateQuantity(item, quantity: item.quantity - 1) },
                                    onRemove:   { vm.removeFromCart(item) })
                    }
                    .screenPadding()

                    // Quick add from search
                    if !productSearchText.isEmpty {
                        SectionHeader(title: "Quick Add").screenPadding().padding(.top, AppTheme.Spacing.sm)
                        ForEach(searchedProducts.prefix(3)) { product in
                            QuickAddRow(product: product, config: config) { vm.addToCart(product) }
                        }
                        .screenPadding()
                    }
                }
                .padding(.bottom, 160)
            }

            // Summary footer
            cartFooter
        }
    }

    // MARK: - Cart Footer

    private var cartFooter: some View {
        VStack(spacing: AppTheme.Spacing.sm) {
            Divider()
            VStack(spacing: AppTheme.Spacing.xs) {
                HStack {
                    Text("Subtotal").font(AppTheme.Typography.body).foregroundStyle(AppTheme.Colors.textSecondary)
                    Spacer()
                    Text(vm.subtotal.currencyFormatted(symbol: config.currencySymbol)).font(AppTheme.Typography.body).foregroundStyle(AppTheme.Colors.textPrimary)
                }
                if vm.totalDiscount > 0 {
                    HStack {
                        Text("Discount").font(AppTheme.Typography.body).foregroundStyle(AppTheme.Colors.success)
                        Spacer()
                        Text("-\(vm.totalDiscount.currencyFormatted(symbol: config.currencySymbol))").font(AppTheme.Typography.body).foregroundStyle(AppTheme.Colors.success)
                    }
                }
                HStack {
                    Text("Total").font(AppTheme.Typography.subheadline).foregroundStyle(AppTheme.Colors.textPrimary)
                    Spacer()
                    Text(vm.grandTotal.currencyFormatted(symbol: config.currencySymbol)).font(AppTheme.Typography.headline).foregroundStyle(AppTheme.Colors.textPrimary)
                }
            }
            .screenPadding()

            Button { vm.showChargeConfirmation = true; HapticManager.impact(.medium) } label: {
                Text("Charge \(vm.grandTotal.currencyFormatted(symbol: config.currencySymbol))")
                    .font(AppTheme.Typography.bodyMedium)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppTheme.Spacing.md)
                    .foregroundStyle(.white)
                    .background(AppTheme.Colors.accentBlue)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
            }
            .screenPadding()
        }
        .background(AppTheme.Colors.backgroundPrimary)
        .shadow(color: AppTheme.Shadow.card.color, radius: 8, y: -2)
    }

    // MARK: - Empty Cart

    private var emptyCartPlaceholder: some View {
        VStack {
            Spacer()
            EmptyStateView(sfSymbol: "cart", title: "Cart is Empty", subtitle: "Search for products above to add them to the cart.")
            // Quick product suggestions
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                SectionHeader(title: "Quick Add").screenPadding()
                ForEach(MockDataService.shared.products().prefix(4)) { product in
                    QuickAddRow(product: product, config: config) { vm.addToCart(product) }
                }
                .screenPadding()
            }
            Spacer()
        }
    }
}

// MARK: - Cart Item Row

private struct CartItemRow: View {
    let item: CartItem
    let config: AppConfiguration
    let onIncrease: () -> Void
    let onDecrease: () -> Void
    let onRemove: () -> Void

    var body: some View {
        RSMSCard(padding: AppTheme.Spacing.sm) {
            VStack(spacing: AppTheme.Spacing.sm) {
                HStack(spacing: AppTheme.Spacing.sm) {
                    ZStack {
                        RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                            .fill(AppTheme.Colors.backgroundSecondary)
                            .frame(width: 48, height: 48)
                        Image(systemName: item.product.category.sfSymbol)
                            .font(.system(size: 20, weight: .thin))
                            .foregroundStyle(AppTheme.Colors.accentBlue.opacity(0.5))
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.product.name).font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary).lineLimit(1)
                        Text(item.product.sku).font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                    }
                    Spacer()
                    Button(action: onRemove) {
                        Image(systemName: "trash").font(.system(size: 14)).foregroundStyle(AppTheme.Colors.destructive)
                    }
                }
                HStack {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        Button(action: onDecrease) { Image(systemName: "minus.circle.fill").font(.system(size: 22)).foregroundStyle(AppTheme.Colors.accentBlue) }
                        Text("\(item.quantity)").font(.system(size: 15, weight: .semibold, design: .monospaced)).frame(minWidth: 24)
                        Button(action: onIncrease) { Image(systemName: "plus.circle.fill").font(.system(size: 22)).foregroundStyle(AppTheme.Colors.accentBlue) }
                    }
                    Spacer()
                    Text(item.lineTotal.currencyFormatted(symbol: config.currencySymbol))
                        .font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary)
                }
            }
        }
    }
}

// MARK: - Quick Add Row

private struct QuickAddRow: View {
    let product: ProductItem; let config: AppConfiguration; let onAdd: () -> Void
    var body: some View {
        RSMSCard(padding: AppTheme.Spacing.sm) {
            HStack(spacing: AppTheme.Spacing.sm) {
                Image(systemName: product.category.sfSymbol).font(.system(size: 16)).foregroundStyle(AppTheme.Colors.accentBlue)
                VStack(alignment: .leading, spacing: 2) {
                    Text(product.name).font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary).lineLimit(1)
                    Text(product.price.currencyFormatted(symbol: config.currencySymbol)).font(AppTheme.Typography.caption).foregroundStyle(AppTheme.Colors.textSecondary)
                }
                Spacer()
                Button(action: { HapticManager.light(); onAdd() }) {
                    Image(systemName: "plus.circle.fill").font(.system(size: 22)).foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
        }
    }
}

// MARK: - Payment Success

private struct PaymentSuccessView: View {
    @State private var appeared = false
    var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            ZStack {
                Circle().fill(AppTheme.Colors.successLight).frame(width: 120, height: 120)
                Image(systemName: "checkmark.circle.fill").font(.system(size: 64, weight: .thin)).foregroundStyle(AppTheme.Colors.success)
            }
            .scaleEffect(appeared ? 1 : 0.5).opacity(appeared ? 1 : 0)
            Text("Payment Complete").font(AppTheme.Typography.headline).foregroundStyle(AppTheme.Colors.textPrimary)
            Text("Transaction processed successfully").font(AppTheme.Typography.body).foregroundStyle(AppTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AppTheme.Colors.backgroundPrimary)
        .onAppear { withAnimation(.spring(response: 0.5, dampingFraction: 0.65)) { appeared = true }; HapticManager.success() }
    }
}
