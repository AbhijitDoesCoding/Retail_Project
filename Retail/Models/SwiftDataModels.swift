// SwiftDataModels.swift
// Retail Store Management System
// All @Model classes for SwiftData persistence

import Foundation
import SwiftData

// MARK: - Store User

@Model
final class StoreUser {
    @Attribute(.unique) var id: String
    var name: String
    var email: String
    var roleRawValue: String
    var storeCode: String
    var avatarInitials: String
    var isActive: Bool
    var createdAt: Date

    var role: UserRole {
        get { UserRole(rawValue: roleRawValue) ?? .salesAssociate }
        set { roleRawValue = newValue.rawValue }
    }

    init(
        id: String = UUID().uuidString,
        name: String,
        email: String,
        role: UserRole,
        storeCode: String,
        isActive: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.roleRawValue = role.rawValue
        self.storeCode = storeCode
        self.isActive = isActive
        self.createdAt = createdAt

        // Compute initials from name
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            self.avatarInitials = "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        } else {
            self.avatarInitials = String(name.prefix(2)).uppercased()
        }
    }
}

// MARK: - Client

@Model
final class Client {
    @Attribute(.unique) var id: String
    var name: String
    var email: String
    var phone: String
    var tierRawValue: String
    var totalPurchaseValue: Double
    var lastVisitDate: Date?
    var notes: String
    var preferredAssociateId: String?
    var createdAt: Date

    var tier: ClientTier {
        get { ClientTier(rawValue: tierRawValue) ?? .standard }
        set { tierRawValue = newValue.rawValue }
    }

    var initials: String {
        let parts = name.split(separator: " ")
        if parts.count >= 2 {
            return "\(parts[0].prefix(1))\(parts[1].prefix(1))".uppercased()
        }
        return String(name.prefix(2)).uppercased()
    }

    init(
        id: String = UUID().uuidString,
        name: String,
        email: String,
        phone: String = "",
        tier: ClientTier = .standard,
        totalPurchaseValue: Double = 0,
        lastVisitDate: Date? = nil,
        notes: String = "",
        preferredAssociateId: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.phone = phone
        self.tierRawValue = tier.rawValue
        self.totalPurchaseValue = totalPurchaseValue
        self.lastVisitDate = lastVisitDate
        self.notes = notes
        self.preferredAssociateId = preferredAssociateId
        self.createdAt = createdAt
    }
}

// MARK: - Appointment Record

@Model
final class AppointmentRecord {
    @Attribute(.unique) var id: String
    var clientId: String
    var clientName: String
    var associateId: String
    var scheduledAt: Date
    var durationMinutes: Int
    var appointmentType: String   // "Styling", "Personal Shopping", "VIP Preview"
    var notes: String
    var statusRawValue: String

    var status: AppointmentStatus {
        get { AppointmentStatus(rawValue: statusRawValue) ?? .scheduled }
        set { statusRawValue = newValue.rawValue }
    }

    init(
        id: String = UUID().uuidString,
        clientId: String,
        clientName: String,
        associateId: String,
        scheduledAt: Date,
        durationMinutes: Int = 60,
        appointmentType: String,
        notes: String = "",
        status: AppointmentStatus = .scheduled
    ) {
        self.id = id
        self.clientId = clientId
        self.clientName = clientName
        self.associateId = associateId
        self.scheduledAt = scheduledAt
        self.durationMinutes = durationMinutes
        self.appointmentType = appointmentType
        self.notes = notes
        self.statusRawValue = status.rawValue
    }
}

// MARK: - Product

@Model
final class Product {
    @Attribute(.unique) var id: String
    var sku: String
    var name: String
    var categoryRawValue: String
    var price: Double
    var stockQty: Int
    var rfidTag: String
    var productDescription: String
    var storeCode: String
    var createdAt: Date

    var category: ProductCategory {
        get { ProductCategory(rawValue: categoryRawValue) ?? .accessories }
        set { categoryRawValue = newValue.rawValue }
    }

    var isAvailable: Bool { stockQty > 0 }

    init(
        id: String = UUID().uuidString,
        sku: String,
        name: String,
        category: ProductCategory,
        price: Double,
        stockQty: Int,
        rfidTag: String = "",
        productDescription: String = "",
        storeCode: String = "PAR001",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.sku = sku
        self.name = name
        self.categoryRawValue = category.rawValue
        self.price = price
        self.stockQty = stockQty
        self.rfidTag = rfidTag.isEmpty ? "RFID-\(UUID().uuidString.prefix(8))" : rfidTag
        self.productDescription = productDescription
        self.storeCode = storeCode
        self.createdAt = createdAt
    }
}

// MARK: - Transfer Order

@Model
final class TransferOrder {
    @Attribute(.unique) var id: String
    var fromStore: String
    var toStore: String
    var productId: String
    var productName: String
    var quantity: Int
    var statusRawValue: String
    var requestedAt: Date
    var completedAt: Date?
    var requestedByName: String
    var notes: String

    var status: TransferStatus {
        get { TransferStatus(rawValue: statusRawValue) ?? .pending }
        set { statusRawValue = newValue.rawValue }
    }

    init(
        id: String = UUID().uuidString,
        fromStore: String,
        toStore: String,
        productId: String,
        productName: String,
        quantity: Int,
        status: TransferStatus = .pending,
        requestedAt: Date = Date(),
        completedAt: Date? = nil,
        requestedByName: String,
        notes: String = ""
    ) {
        self.id = id
        self.fromStore = fromStore
        self.toStore = toStore
        self.productId = productId
        self.productName = productName
        self.quantity = quantity
        self.statusRawValue = status.rawValue
        self.requestedAt = requestedAt
        self.completedAt = completedAt
        self.requestedByName = requestedByName
        self.notes = notes
    }
}

// MARK: - Stock Audit

@Model
final class StockAudit {
    @Attribute(.unique) var id: String
    var productId: String
    var productName: String
    var sku: String
    var systemQty: Int
    var physicalQty: Int
    var auditedAt: Date
    var auditedByName: String
    var storeCode: String
    var zoneCode: String

    var discrepancy: Int { physicalQty - systemQty }
    var hasDiscrepancy: Bool { discrepancy != 0 }

    init(
        id: String = UUID().uuidString,
        productId: String,
        productName: String,
        sku: String,
        systemQty: Int,
        physicalQty: Int,
        auditedAt: Date = Date(),
        auditedByName: String,
        storeCode: String = "PAR001",
        zoneCode: String = "A1"
    ) {
        self.id = id
        self.productId = productId
        self.productName = productName
        self.sku = sku
        self.systemQty = systemQty
        self.physicalQty = physicalQty
        self.auditedAt = auditedAt
        self.auditedByName = auditedByName
        self.storeCode = storeCode
        self.zoneCode = zoneCode
    }
}

// MARK: - Sales Target

@Model
final class SalesTarget {
    @Attribute(.unique) var id: String
    var storeCode: String
    var period: String          // e.g. "2026-Q2", "2026-04"
    var targetAmount: Double
    var actualAmount: Double
    var updatedAt: Date

    var completionPercent: Double {
        guard targetAmount > 0 else { return 0 }
        return min((actualAmount / targetAmount) * 100, 100)
    }

    init(
        id: String = UUID().uuidString,
        storeCode: String,
        period: String,
        targetAmount: Double,
        actualAmount: Double,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.storeCode = storeCode
        self.period = period
        self.targetAmount = targetAmount
        self.actualAmount = actualAmount
        self.updatedAt = updatedAt
    }
}
