// POSViewModel.swift
// Retail Store Management System

import SwiftUI
import Observation

@Observable
final class POSViewModel {
    var cartItems: [CartItem] = []
    var linkedClient: Client? = nil
    var globalDiscountPercent: Double = 0
    var showChargeConfirmation = false
    var showSuccessAnimation = false
    var isProcessingPayment = false

    var subtotal: Double {
        cartItems.reduce(0) { $0 + $1.lineTotal }
    }

    var totalDiscount: Double {
        let lineDiscounts = cartItems.reduce(0) { $0 + (($1.product.price * Double($1.quantity)) - $1.lineTotal) }
        let globalDisc = subtotal * (globalDiscountPercent / 100)
        return lineDiscounts + globalDisc
    }

    var grandTotal: Double {
        max(0, subtotal * (1 - globalDiscountPercent / 100))
    }

    var itemCount: Int {
        cartItems.reduce(0) { $0 + $1.quantity }
    }

    func addToCart(_ product: ProductItem) {
        if let idx = cartItems.firstIndex(where: { $0.product.id == product.id }) {
            cartItems[idx].quantity += 1
        } else {
            cartItems.append(CartItem(product: product, quantity: 1))
        }
        HapticManager.light()
    }

    func removeFromCart(_ item: CartItem) {
        cartItems.removeAll { $0.id == item.id }
        HapticManager.light()
    }

    func updateQuantity(_ item: CartItem, quantity: Int) {
        guard let idx = cartItems.firstIndex(where: { $0.id == item.id }) else { return }
        if quantity <= 0 {
            cartItems.remove(at: idx)
        } else {
            cartItems[idx].quantity = quantity
        }
    }

    func updateLineDiscount(_ item: CartItem, percent: Double) {
        guard let idx = cartItems.firstIndex(where: { $0.id == item.id }) else { return }
        cartItems[idx].discountPercent = min(max(percent, 0), 100)
    }

    @MainActor
    func processPayment() async {
        isProcessingPayment = true
        try? await Task.sleep(nanoseconds: 1_200_000_000) // Simulate payment
        isProcessingPayment = false
        showChargeConfirmation = false
        showSuccessAnimation = true
        HapticManager.success()

        // Reset state after showing success
        try? await Task.sleep(nanoseconds: 2_500_000_000)
        clearCart()
        showSuccessAnimation = false
    }

    func clearCart() {
        withAnimation(.spring(response: 0.4)) {
            cartItems.removeAll()
            linkedClient = nil
            globalDiscountPercent = 0
        }
    }
}
