// CatalogViewModel.swift
// Retail Store Management System

import Foundation
import Observation

@Observable
final class CatalogViewModel {
    var allProducts: [ProductItem] = []
    var searchText: String = ""
    var selectedCategory: ProductCategory? = nil
    var selectedProduct: ProductItem? = nil
    var isLoading = false

    var filteredProducts: [ProductItem] {
        var result = allProducts
        if !searchText.isEmpty {
            result = result.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.sku.localizedCaseInsensitiveContains(searchText) ||
                $0.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }
        }
        if let cat = selectedCategory {
            result = result.filter { $0.category == cat }
        }
        return result
    }

    private let mock = MockDataService.shared
    private var searchTask: Task<Void, Never>?

    @MainActor
    func load() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 500_000_000)
        allProducts = mock.products()
        isLoading = false
    }

    func onSearchChange() {
        searchTask?.cancel()
        searchTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 300_000_000) // 300ms debounce
            guard !Task.isCancelled else { return }
            allProducts = mock.products(query: searchText)
        }
    }
}
