// DomainTypes.swift
// Retail Store Management System
// Plain Swift value types for UI state — not persisted via SwiftData

import SwiftUI

// MARK: - User Role

enum UserRole: String, CaseIterable, Codable, Identifiable {
    case corporateAdmin      = "Corporate Admin"
    case boutiqueManager     = "Boutique Manager"
    case salesAssociate      = "Sales Associate"
    case inventoryController = "Inventory Controller"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var shortName: String {
        switch self {
        case .corporateAdmin:      return "Admin"
        case .boutiqueManager:     return "Manager"
        case .salesAssociate:      return "Associate"
        case .inventoryController: return "Inventory"
        }
    }

    var description: String {
        switch self {
        case .corporateAdmin:      return "Global oversight & analytics"
        case .boutiqueManager:     return "Store operations & team management"
        case .salesAssociate:      return "Clienteling & assisted selling"
        case .inventoryController: return "Stock, transfers & RFID"
        }
    }

    var sfSymbol: String {
        switch self {
        case .corporateAdmin:      return "building.2.fill"
        case .boutiqueManager:     return "chart.bar.fill"
        case .salesAssociate:      return "person.fill.badge.plus"
        case .inventoryController: return "barcode.viewfinder"
        }
    }

    var accentColor: Color {
        switch self {
        case .corporateAdmin:      return AppTheme.Colors.accentBlueDark
        case .boutiqueManager:     return AppTheme.Colors.accentBlue
        case .salesAssociate:      return Color(hex: "#2D8653")
        case .inventoryController: return Color(hex: "#7B4FA6")
        }
    }

    /// Whether this role has manager-level permissions
    var isManager: Bool {
        self == .corporateAdmin || self == .boutiqueManager
    }
}

// MARK: - Appointment Status

enum AppointmentStatus: String, Codable, CaseIterable {
    case scheduled  = "Scheduled"
    case confirmed  = "Confirmed"
    case completed  = "Completed"
    case cancelled  = "Cancelled"

    var color: Color {
        switch self {
        case .scheduled:  return AppTheme.Colors.accentBlue
        case .confirmed:  return AppTheme.Colors.success
        case .completed:  return AppTheme.Colors.textTertiary
        case .cancelled:  return AppTheme.Colors.destructive
        }
    }
}

// MARK: - Transfer Status

enum TransferStatus: String, Codable, CaseIterable {
    case pending   = "Pending"
    case inTransit = "In Transit"
    case received  = "Received"
    case cancelled = "Cancelled"

    var color: Color {
        switch self {
        case .pending:   return AppTheme.Colors.warning
        case .inTransit: return AppTheme.Colors.accentBlue
        case .received:  return AppTheme.Colors.success
        case .cancelled: return AppTheme.Colors.destructive
        }
    }
}

// MARK: - Client Tier

enum ClientTier: String, Codable, CaseIterable {
    case vip      = "VIP"
    case premier  = "Premier"
    case standard = "Standard"

    var color: Color {
        switch self {
        case .vip:      return AppTheme.Colors.tierVIP
        case .premier:  return AppTheme.Colors.tierPremier
        case .standard: return AppTheme.Colors.tierStandard
        }
    }

    var backgroundColor: Color {
        switch self {
        case .vip:      return Color(hex: "#FDF6E3")
        case .premier:  return AppTheme.Colors.accentBlueLight
        case .standard: return AppTheme.Colors.backgroundTertiary
        }
    }

    var sfSymbol: String {
        switch self {
        case .vip:      return "crown.fill"
        case .premier:  return "star.fill"
        case .standard: return "person.fill"
        }
    }
}

// MARK: - Approval Type

enum ApprovalType: String, Codable, CaseIterable {
    case transferRequest  = "Transfer Request"
    case discountOverride = "Discount Override"
    case timeOffRequest   = "Time-Off Request"
    case returnException  = "Return Exception"

    var sfSymbol: String {
        switch self {
        case .transferRequest:  return "arrow.left.arrow.right.circle.fill"
        case .discountOverride: return "tag.fill"
        case .timeOffRequest:   return "calendar.badge.clock"
        case .returnException:  return "arrow.uturn.left.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .transferRequest:  return AppTheme.Colors.accentBlue
        case .discountOverride: return AppTheme.Colors.warning
        case .timeOffRequest:   return Color(hex: "#7B4FA6")
        case .returnException:  return AppTheme.Colors.destructive
        }
    }
}

// MARK: - KPI Card

enum TrendDirection {
    case up, down, flat

    var sfSymbol: String {
        switch self {
        case .up:   return "arrow.up.right"
        case .down: return "arrow.down.right"
        case .flat: return "minus"
        }
    }

    var color: Color {
        switch self {
        case .up:   return AppTheme.Colors.success
        case .down: return AppTheme.Colors.destructive
        case .flat: return AppTheme.Colors.textTertiary
        }
    }
}

struct KPICard: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let delta: String
    let trend: TrendDirection
    let sfSymbol: String
    var subtitle: String? = nil
}

// MARK: - Shift Status

enum ShiftStatus: String, Codable {
    case onShift    = "On Shift"
    case offShift   = "Off Shift"
    case onBreak    = "On Break"
    case scheduled  = "Scheduled"

    var color: Color {
        switch self {
        case .onShift:   return AppTheme.Colors.success
        case .offShift:  return AppTheme.Colors.textTertiary
        case .onBreak:   return AppTheme.Colors.warning
        case .scheduled: return AppTheme.Colors.accentBlue
        }
    }
}

// MARK: - Product Category

enum ProductCategory: String, Codable, CaseIterable {
    case bags         = "Bags"
    case shoes        = "Shoes"
    case accessories  = "Accessories"
    case readyToWear  = "Ready-to-Wear"
    case jewellery    = "Jewellery"
    case fragrance    = "Fragrance"
    case watches      = "Watches"

    var sfSymbol: String {
        switch self {
        case .bags:        return "bag.fill"
        case .shoes:       return "shoeprints.fill"
        case .accessories: return "sparkles"
        case .readyToWear: return "tshirt.fill"
        case .jewellery:   return "diamond.fill"
        case .fragrance:   return "aqi.medium"
        case .watches:     return "applewatch"
        }
    }
}

// MARK: - Approval Item (UI model)

struct ApprovalItem: Identifiable {
    let id = UUID()
    let type: ApprovalType
    let requestedBy: String
    let requestedByInitials: String
    let detail: String
    let timestamp: Date
    var isProcessed: Bool = false
    var isApproved: Bool? = nil
}

// MARK: - Staff Member (UI model)

struct StaffMember: Identifiable {
    let id = UUID()
    let name: String
    let initials: String
    let role: UserRole
    var shiftStatus: ShiftStatus
    let shiftStart: Date?
    let shiftEnd: Date?
}

// MARK: - Scanned RFID Item

struct RFIDScannedItem: Identifiable {
    let id = UUID()
    let rfidTag: String
    let sku: String
    let productName: String
    let expectedLocation: String
    let foundLocation: String
    var hasDiscrepancy: Bool { expectedLocation != foundLocation }
}

// MARK: - Logistics Shipment

struct Shipment: Identifiable {
    let id = UUID()
    let carrier: String
    let trackingNumber: String
    let itemCount: Int
    let eta: Date
    let origin: String
    var isReceived: Bool = false
}

// MARK: - Cart Item (POS)

struct CartItem: Identifiable {
    let id = UUID()
    let product: ProductItem
    var quantity: Int
    var discountPercent: Double = 0

    var lineTotal: Double {
        product.price * Double(quantity) * (1 - discountPercent / 100)
    }
}

// MARK: - Product Item (UI model)

struct ProductItem: Identifiable {
    let id = UUID()
    let sku: String
    let name: String
    let category: ProductCategory
    let price: Double
    let stockQty: Int
    let description: String
    var isAvailable: Bool { stockQty > 0 }
}

// MARK: - Audit Zone

struct AuditZone: Identifiable {
    let id = UUID()
    let name: String
    let code: String
    let productCount: Int
    var isCompleted: Bool = false
}

// MARK: - Audit Entry

struct AuditEntry: Identifiable {
    let id = UUID()
    let sku: String
    let productName: String
    let systemQty: Int
    var physicalQty: Int
    var discrepancy: Int { physicalQty - systemQty }
    var hasDiscrepancy: Bool { discrepancy != 0 }
}

// MARK: - Planogram Zone

struct PlanogramZone: Identifiable {
    let id = UUID()
    let zoneName: String
    let floorSection: String
    let assignedAssociate: String
    let lastUpdated: Date
    var isCompliant: Bool
    let productCount: Int
    let notes: String
}

// MARK: - Tab Items

enum TabItem: String, CaseIterable {
    case dashboard
    case staffPlanning
    case visualMerchandising
    case approvals
    case clienteling
    case catalog
    case appointments
    case pos
    case rfidScanner
    case transfers
    case cycleCounts
    case logistics

    var label: String {
        switch self {
        case .dashboard:            return "Dashboard"
        case .staffPlanning:        return "Staff"
        case .visualMerchandising:  return "Visual"
        case .approvals:            return "Approvals"
        case .clienteling:          return "Clienteling"
        case .catalog:              return "Catalog"
        case .appointments:         return "Appointments"
        case .pos:                  return "Cart"
        case .rfidScanner:          return "RFID"
        case .transfers:            return "Transfers"
        case .cycleCounts:          return "Cycle Count"
        case .logistics:            return "Logistics"
        }
    }

    var sfSymbol: String {
        switch self {
        case .dashboard:            return "square.grid.2x2.fill"
        case .staffPlanning:        return "person.2.fill"
        case .visualMerchandising:  return "paintbrush.fill"
        case .approvals:            return "checkmark.seal.fill"
        case .clienteling:          return "person.crop.circle.badge.checkmark"
        case .catalog:              return "bag.fill"
        case .appointments:         return "calendar"
        case .pos:                  return "cart.fill"
        case .rfidScanner:          return "barcode.viewfinder"
        case .transfers:            return "arrow.left.arrow.right.circle.fill"
        case .cycleCounts:          return "checklist"
        case .logistics:            return "shippingbox.fill"
        }
    }

    static func tabs(for role: UserRole) -> [TabItem] {
        switch role {
        case .corporateAdmin, .boutiqueManager:
            return [.dashboard, .staffPlanning, .visualMerchandising, .approvals]
        case .salesAssociate:
            return [.dashboard, .clienteling, .catalog, .appointments, .pos]
        case .inventoryController:
            return [.dashboard, .rfidScanner, .transfers, .cycleCounts, .logistics]
        }
    }
}
