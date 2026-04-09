// MockDataService.swift
// Retail Store Management System
// Seeded in-memory mock data for all roles

import Foundation

// MARK: - Mock Data Service

final class MockDataService {

    static let shared = MockDataService()
    private init() {}

    // MARK: - KPI Cards

    func kpiCards(for role: UserRole) -> [KPICard] {
        switch role {
        case .corporateAdmin:
            return [
                KPICard(title: "Global Revenue",  value: "€2.4M",  delta: "+8.3%",  trend: .up,   sfSymbol: "globe.europe.africa.fill"),
                KPICard(title: "Stores On-Target", value: "11/14",  delta: "+2",     trend: .up,   sfSymbol: "building.2.fill"),
                KPICard(title: "Avg Basket Size",  value: "€3,820", delta: "+12.1%", trend: .up,   sfSymbol: "bag.fill"),
                KPICard(title: "Returns Rate",     value: "2.1%",   delta: "-0.4%",  trend: .up,   sfSymbol: "arrow.uturn.left.circle.fill")
            ]
        case .boutiqueManager:
            return [
                KPICard(title: "Today's Revenue",  value: "€48,200", delta: "+6.2%",  trend: .up,   sfSymbol: "creditcard.fill"),
                KPICard(title: "Daily Target",     value: "€55,000", delta: "87.6%",  trend: .flat, sfSymbol: "target"),
                KPICard(title: "Transactions",     value: "23",      delta: "+4",     trend: .up,   sfSymbol: "arrow.right.circle.fill"),
                KPICard(title: "Avg Dwell Time",   value: "38 min",  delta: "-2 min", trend: .down, sfSymbol: "clock.fill")
            ]
        case .salesAssociate:
            return [
                KPICard(title: "My Sales Today",   value: "€12,400", delta: "+18.5%", trend: .up,   sfSymbol: "person.fill.checkmark"),
                KPICard(title: "Commission",        value: "€744",    delta: "+18.5%", trend: .up,   sfSymbol: "eurosign.circle.fill"),
                KPICard(title: "Monthly Goal",     value: "62%",     delta: "+7%",    trend: .up,   sfSymbol: "chart.bar.fill"),
                KPICard(title: "Units Sold",        value: "7",       delta: "+2",     trend: .up,   sfSymbol: "bag.badge.plus")
            ]
        case .inventoryController:
            return [
                KPICard(title: "Pending Transfers", value: "14",   delta: "+3",    trend: .down, sfSymbol: "arrow.left.arrow.right.circle.fill"),
                KPICard(title: "RFID Accuracy",     value: "98.2%",delta: "+0.4%", trend: .up,   sfSymbol: "barcode.viewfinder"),
                KPICard(title: "Audit Discrepancies",value: "6",   delta: "-2",    trend: .up,   sfSymbol: "exclamationmark.triangle.fill"),
                KPICard(title: "Inbound Today",     value: "3",    delta: "0",     trend: .flat, sfSymbol: "shippingbox.fill")
            ]
        }
    }

    // MARK: - Clients

    func clients() -> [Client] {
        [
            Client(id: "c001", name: "Isabelle Fontaine",   email: "i.fontaine@email.com",   phone: "+33 6 12 34 56 78", tier: .vip,      totalPurchaseValue: 145_000, lastVisitDate: Date.daysFromNow(-3)),
            Client(id: "c002", name: "Marco Benedetti",     email: "m.benedetti@email.com",  phone: "+39 333 123 4567",  tier: .vip,      totalPurchaseValue: 98_500,  lastVisitDate: Date.daysFromNow(-7)),
            Client(id: "c003", name: "Priya Patel",         email: "p.patel@email.com",      phone: "+44 7700 900123",   tier: .premier,  totalPurchaseValue: 42_000,  lastVisitDate: Date.daysFromNow(-14)),
            Client(id: "c004", name: "James Whitfield",     email: "j.whitfield@email.com",  phone: "+1 310 555 0199",   tier: .premier,  totalPurchaseValue: 31_200,  lastVisitDate: Date.daysFromNow(-21)),
            Client(id: "c005", name: "Mei Lin Zhang",       email: "m.zhang@email.com",      phone: "+86 138 0000 1234", tier: .vip,      totalPurchaseValue: 210_000, lastVisitDate: Date.daysFromNow(-1)),
            Client(id: "c006", name: "Amara Nwosu",         email: "a.nwosu@email.com",      phone: "+234 812 345 6789", tier: .standard, totalPurchaseValue: 8_400,   lastVisitDate: Date.daysFromNow(-30)),
            Client(id: "c007", name: "Sofia Eriksson",      email: "s.eriksson@email.com",   phone: "+46 70 123 45 67",  tier: .premier,  totalPurchaseValue: 55_800,  lastVisitDate: Date.daysFromNow(-5)),
            Client(id: "c008", name: "Viktor Petrov",       email: "v.petrov@email.com",     phone: "+7 916 123 4567",   tier: .vip,      totalPurchaseValue: 178_000, lastVisitDate: Date.daysFromNow(-2))
        ]
    }

    // MARK: - Appointments

    func appointments(associateId: String = "assoc-001") -> [AppointmentRecord] {
        [
            AppointmentRecord(id: "apt001", clientId: "c001", clientName: "Isabelle Fontaine",  associateId: associateId, scheduledAt: Date.todayAt(hour: 10, minute: 30), appointmentType: "Personal Shopping", status: .confirmed),
            AppointmentRecord(id: "apt002", clientId: "c005", clientName: "Mei Lin Zhang",      associateId: associateId, scheduledAt: Date.todayAt(hour: 14, minute: 0),  appointmentType: "VIP Preview",        status: .scheduled),
            AppointmentRecord(id: "apt003", clientId: "c007", clientName: "Sofia Eriksson",     associateId: associateId, scheduledAt: Date.todayAt(hour: 16, minute: 30), appointmentType: "Styling Session",    status: .scheduled),
            AppointmentRecord(id: "apt004", clientId: "c002", clientName: "Marco Benedetti",    associateId: associateId, scheduledAt: Date.daysFromNow(1), appointmentType: "Personal Shopping", status: .confirmed),
            AppointmentRecord(id: "apt005", clientId: "c003", clientName: "Priya Patel",        associateId: associateId, scheduledAt: Date.daysFromNow(2), appointmentType: "Styling Session",    status: .scheduled),
            AppointmentRecord(id: "apt006", clientId: "c008", clientName: "Viktor Petrov",      associateId: associateId, scheduledAt: Date.daysFromNow(-1), appointmentType: "VIP Preview",       status: .completed)
        ]
    }

    // MARK: - Staff

    func staffOnShift() -> [StaffMember] {
        [
            StaffMember( name: "Camille Martin",  initials: "CM", role: .salesAssociate,      shiftStatus: .onShift,   shiftStart: Date.todayAt(hour: 9),  shiftEnd: Date.todayAt(hour: 18)),
            StaffMember( name: "Jean-Paul Roux",  initials: "JR", role: .salesAssociate,      shiftStatus: .onBreak,   shiftStart: Date.todayAt(hour: 10), shiftEnd: Date.todayAt(hour: 19)),
            StaffMember( name: "Amélie Bouchard", initials: "AB", role: .salesAssociate,      shiftStatus: .onShift,   shiftStart: Date.todayAt(hour: 11), shiftEnd: Date.todayAt(hour: 20)),
            StaffMember( name: "Lucas Bernard",   initials: "LB", role: .inventoryController, shiftStatus: .onShift,   shiftStart: Date.todayAt(hour: 8),  shiftEnd: Date.todayAt(hour: 17)),
            StaffMember( name: "Nadia Karim",     initials: "NK", role: .salesAssociate,      shiftStatus: .scheduled, shiftStart: Date.todayAt(hour: 14), shiftEnd: Date.todayAt(hour: 22)),
            StaffMember( name: "Pierre Morel",    initials: "PM", role: .salesAssociate,      shiftStatus: .offShift,  shiftStart: nil, shiftEnd: nil)
        ]
    }

    // MARK: - Transfer Orders

    func transferOrders() -> [TransferOrder] {
        [
            TransferOrder(id: "tr001", fromStore: "PAR001", toStore: "LON001", productId: "p001", productName: "Le Sac Classique — Noir",    quantity: 2, status: .inTransit, requestedAt: Date.daysFromNow(-2), requestedByName: "Sophie Leclerc"),
            TransferOrder(id: "tr002", fromStore: "MIL001", toStore: "PAR001", productId: "p003", productName: "Escarpin Signature — Crème",  quantity: 4, status: .pending,   requestedAt: Date.daysFromNow(-1), requestedByName: "Marco Rossi"),
            TransferOrder(id: "tr003", fromStore: "PAR001", toStore: "NYC001", productId: "p007", productName: "Foulard en Soie — Bordeaux",  quantity: 6, status: .pending,   requestedAt: Date.hoursFromNow(-3),requestedByName: "Sophie Leclerc"),
            TransferOrder(id: "tr004", fromStore: "NYC001", toStore: "PAR001", productId: "p002", productName: "Portefeuille Compact — Camel", quantity: 3, status: .received,  requestedAt: Date.daysFromNow(-5), completedAt: Date.daysFromNow(-1), requestedByName: "Sarah Johnson"),
            TransferOrder(id: "tr005", fromStore: "TOK001", toStore: "PAR001", productId: "p009", productName: "Montre Prestige — Acier",     quantity: 1, status: .inTransit, requestedAt: Date.daysFromNow(-3), requestedByName: "Yuki Tanaka"),
            TransferOrder(id: "tr006", fromStore: "PAR001", toStore: "DXB001", productId: "p005", productName: "Sac Bandoulière — Cognac",    quantity: 2, status: .pending,   requestedAt: Date.hoursFromNow(-8),requestedByName: "Sophie Leclerc")
        ]
    }

    // MARK: - Audit Discrepancies

    func auditDiscrepancies() -> [StockAudit] {
        [
            StockAudit(id: "a001", productId: "p001", productName: "Le Sac Classique — Noir",     sku: "MSN-BAG-001-BK", systemQty: 8,  physicalQty: 6,  auditedByName: "Lucas Bernard", zoneCode: "A1"),
            StockAudit(id: "a002", productId: "p004", productName: "Manchette Or Blanc — 18k",    sku: "MSN-JWL-004-WG", systemQty: 3,  physicalQty: 4,  auditedByName: "Lucas Bernard", zoneCode: "B2"),
            StockAudit(id: "a003", productId: "p008", productName: "Parfum Signature — 100ml",    sku: "MSN-FRG-008-SG", systemQty: 15, physicalQty: 13, auditedByName: "Lucas Bernard", zoneCode: "C3"),
            StockAudit(id: "a004", productId: "p006", productName: "Ceinture Cuir — Marron",      sku: "MSN-ACC-006-BR", systemQty: 10, physicalQty: 10, auditedByName: "Lucas Bernard", zoneCode: "A2"),
            StockAudit(id: "a005", productId: "p010", productName: "Écharpe Cachemire — Ivoire",  sku: "MSN-ACC-010-IV", systemQty: 5,  physicalQty: 3,  auditedByName: "Lucas Bernard", zoneCode: "B1")
        ]
    }

    // MARK: - Products

    func products(query: String = "") -> [ProductItem] {
        let all: [ProductItem] = [
            ProductItem( sku: "MSN-BAG-001-BK", name: "Le Sac Classique — Noir",       category: .bags,        price: 4_850, stockQty: 6,  description: "The iconic structured bag in full-grain calfskin, finished with polished gold hardware. A cornerstone of the Maison's heritage."),
            ProductItem( sku: "MSN-BAG-002-CM", name: "Sac Cabas — Camel",              category: .bags,        price: 3_200, stockQty: 4,  description: "A generous tote in supple pebbled leather, perfect for the discerning professional."),
            ProductItem( sku: "MSN-SHO-003-CR", name: "Escarpin Signature — Crème",     category: .shoes,       price: 980,   stockQty: 8,  description: "A sculptural 85mm heel in smooth calf leather, a perennial Maison favourite."),
            ProductItem( sku: "MSN-JWL-004-WG", name: "Manchette Or Blanc — 18k",       category: .jewellery,   price: 6_400, stockQty: 4,  description: "Architectural 18k white gold cuff, hand-polished to mirror perfection."),
            ProductItem( sku: "MSN-BAG-005-CG", name: "Sac Bandoulière — Cognac",       category: .bags,        price: 2_650, stockQty: 5,  description: "A compact crossbody in hand-dyed vegetable-tanned leather."),
            ProductItem( sku: "MSN-ACC-006-BR", name: "Ceinture Cuir — Marron",         category: .accessories, price: 620,   stockQty: 10, description: "A refined leather belt with brushed silver buckle, cut from a single piece of calfskin."),
            ProductItem( sku: "MSN-ACC-007-BD", name: "Foulard en Soie — Bordeaux",     category: .accessories, price: 450,   stockQty: 12, description: "Printed silk twill in a signature Maison pattern, 90×90cm."),
            ProductItem( sku: "MSN-FRG-008-SG", name: "Parfum Signature — 100ml",       category: .fragrance,   price: 380,   stockQty: 13, description: "A woody-amber composition anchored by Haitian vetiver and Grasse jasmine absolute."),
            ProductItem( sku: "MSN-WTC-009-SL", name: "Montre Prestige — Acier",        category: .watches,     price: 15_800,stockQty: 1,  description: "Swiss-made automatic movement with 72-hour power reserve, sapphire crystal."),
            ProductItem( sku: "MSN-ACC-010-IV", name: "Écharpe Cachemire — Ivoire",     category: .accessories, price: 780,   stockQty: 3,  description: "Woven from Grade-A Mongolian cashmere, 200×70cm."),
            ProductItem( sku: "MSN-RTW-011-NV", name: "Blazer Structuré — Marine",      category: .readyToWear, price: 2_100, stockQty: 7,  description: "A precise single-breasted blazer in Italian double-faced wool crepe."),
            ProductItem( sku: "MSN-RTW-012-BK", name: "Pantalon Tailleur — Noir",       category: .readyToWear, price: 1_350, stockQty: 9,  description: "High-waisted tailored trouser in pure virgin wool, fully lined.")
        ]

        if query.isEmpty { return all }
        return all.filter {
            $0.name.localizedCaseInsensitiveContains(query) ||
            $0.sku.localizedCaseInsensitiveContains(query) ||
            $0.category.rawValue.localizedCaseInsensitiveContains(query)
        }
    }

    // MARK: - Approval Items

    func approvalItems() -> [ApprovalItem] {
        [
            ApprovalItem(type: .transferRequest,  requestedBy: "Camille Martin",  requestedByInitials: "CM", detail: "2× Le Sac Classique — Noir → LON001",        timestamp: Date.hoursFromNow(-1)),
            ApprovalItem(type: .discountOverride, requestedBy: "Jean-Paul Roux",  requestedByInitials: "JR", detail: "15% discount for Isabelle Fontaine (VIP)",    timestamp: Date.hoursFromNow(-2)),
            ApprovalItem(type: .timeOffRequest,   requestedBy: "Nadia Karim",     requestedByInitials: "NK", detail: "Annual leave — 14–18 Apr 2026",               timestamp: Date.hoursFromNow(-4)),
            ApprovalItem(type: .returnException,  requestedBy: "Amélie Bouchard", requestedByInitials: "AB", detail: "Return Écharpe Cachemire past 30-day window",  timestamp: Date.hoursFromNow(-6)),
            ApprovalItem(type: .transferRequest,  requestedBy: "Lucas Bernard",   requestedByInitials: "LB", detail: "6× Foulard en Soie → NYC001",                 timestamp: Date.daysFromNow(-1))
        ]
    }

    // MARK: - Sales Targets

    func salesTargets() -> [SalesTarget] {
        [
            SalesTarget(id: "st001", storeCode: "PAR001", period: "2026-04", targetAmount: 1_650_000, actualAmount: 872_400),
            SalesTarget(id: "st002", storeCode: "PAR001", period: "2026-Q2", targetAmount: 4_950_000, actualAmount: 872_400)
        ]
    }

    // MARK: - Shipments (Logistics)

    func shipments() -> [Shipment] {
        [
            Shipment( carrier: "DHL Express",  trackingNumber: "JD014600006XXXXXX", itemCount: 18, eta: Date.hoursFromNow(3),   origin: "Milan Warehouse"),
            Shipment( carrier: "Fedex",        trackingNumber: "7749XXXXXXXXXX",    itemCount: 4,  eta: Date.hoursFromNow(24),  origin: "Tokyo Boutique"),
            Shipment( carrier: "Chronopost",   trackingNumber: "CP0000XXXXXXFR",    itemCount: 7,  eta: Date.daysFromNow(2),    origin: "Lyon Distribution Centre"),
            Shipment( carrier: "UPS",          trackingNumber: "1Z999AA00XXXXXXX",  itemCount: 12, eta: Date.daysFromNow(-1),   origin: "New York Boutique", isReceived: true)
        ]
    }

    // MARK: - Planogram Zones

    func planogramZones() -> [PlanogramZone] {
        [
            PlanogramZone( zoneName: "Entrance Window",  floorSection: "A", assignedAssociate: "Amélie Bouchard", lastUpdated: Date.daysFromNow(-1),  isCompliant: true,  productCount: 6,  notes: "Spring collection. Rotate weekly."),
            PlanogramZone( zoneName: "Bag Wall",         floorSection: "A", assignedAssociate: "Camille Martin",  lastUpdated: Date.daysFromNow(-3),  isCompliant: false, productCount: 24, notes: "Restock Le Sac Classique — low on navy."),
            PlanogramZone( zoneName: "Fine Jewellery",   floorSection: "B", assignedAssociate: "Jean-Paul Roux",  lastUpdated: Date.hoursFromNow(-5), isCompliant: true,  productCount: 15, notes: "All items in locked vitrines."),
            PlanogramZone( zoneName: "RTW Rail",         floorSection: "B", assignedAssociate: "Nadia Karim",     lastUpdated: Date.daysFromNow(-2),  isCompliant: true,  productCount: 32, notes: "Size sorted left to right XS→XL."),
            PlanogramZone( zoneName: "Accessories Table",floorSection: "C", assignedAssociate: "Pierre Morel",   lastUpdated: Date.daysFromNow(-5),  isCompliant: false, productCount: 18, notes: "Needs restocking — 3 items OOS."),
            PlanogramZone( zoneName: "Fragrance Corner", floorSection: "C", assignedAssociate: "Amélie Bouchard", lastUpdated: Date.hoursFromNow(-2), isCompliant: true,  productCount: 8,  notes: "Testers topped up. All facings forward.")
        ]
    }

    // MARK: - Audit Zones

    func auditZones() -> [AuditZone] {
        [
            AuditZone( name: "Bag Wall",          code: "A1", productCount: 24),
            AuditZone( name: "Accessories Table", code: "A2", productCount: 18),
            AuditZone( name: "Fine Jewellery",    code: "B2", productCount: 15, isCompleted: true),
            AuditZone( name: "RTW Rail",          code: "B3", productCount: 32),
            AuditZone( name: "Fragrance Corner",  code: "C3", productCount: 8,  isCompleted: true),
            AuditZone( name: "Watch Cabinet",     code: "C4", productCount: 5)
        ]
    }

    // MARK: - RFID Scanned Items

    func rfidScannedItems() -> [RFIDScannedItem] {
        [
            RFIDScannedItem(rfidTag: "RFID-A3F092B1", sku: "MSN-BAG-001-BK", productName: "Le Sac Classique — Noir",    expectedLocation: "A1", foundLocation: "A1"),
            RFIDScannedItem(rfidTag: "RFID-B7D214E3", sku: "MSN-BAG-002-CM", productName: "Sac Cabas — Camel",           expectedLocation: "A1", foundLocation: "A1"),
            RFIDScannedItem(rfidTag: "RFID-C1E88F22", sku: "MSN-JWL-004-WG", productName: "Manchette Or Blanc — 18k",   expectedLocation: "B2", foundLocation: "C3"),
            RFIDScannedItem(rfidTag: "RFID-D4A703B8", sku: "MSN-ACC-007-BD", productName: "Foulard en Soie — Bordeaux", expectedLocation: "C3", foundLocation: "C3"),
            RFIDScannedItem(rfidTag: "RFID-E9F551D6", sku: "MSN-WTC-009-SL", productName: "Montre Prestige — Acier",    expectedLocation: "C4", foundLocation: "B2"),
            RFIDScannedItem(rfidTag: "RFID-F2B334A9", sku: "MSN-FRG-008-SG", productName: "Parfum Signature — 100ml",  expectedLocation: "C3", foundLocation: "C3")
        ]
    }

    // MARK: - Audit Entries

    func auditEntries(for zone: AuditZone) -> [AuditEntry] {
        let all: [AuditEntry] = [
            AuditEntry( sku: "MSN-BAG-001-BK", productName: "Le Sac Classique — Noir",    systemQty: 8,  physicalQty: 8),
            AuditEntry( sku: "MSN-BAG-002-CM", productName: "Sac Cabas — Camel",           systemQty: 4,  physicalQty: 4),
            AuditEntry( sku: "MSN-BAG-005-CG", productName: "Sac Bandoulière — Cognac",    systemQty: 5,  physicalQty: 3),
            AuditEntry( sku: "MSN-ACC-006-BR", productName: "Ceinture Cuir — Marron",      systemQty: 10, physicalQty: 10),
            AuditEntry( sku: "MSN-ACC-007-BD", productName: "Foulard en Soie — Bordeaux",  systemQty: 12, physicalQty: 14),
            AuditEntry( sku: "MSN-JWL-004-WG", productName: "Manchette Or Blanc — 18k",   systemQty: 3,  physicalQty: 3),
            AuditEntry( sku: "MSN-FRG-008-SG", productName: "Parfum Signature — 100ml",   systemQty: 15, physicalQty: 13)
        ]
        return all
    }

    // MARK: - Client Alerts

    func clientAlerts() -> [(client: Client, alertMessage: String)] {
        let cls = clients()
        return [
            (cls[0], "Birthday in 3 days — consider a personalised note"),
            (cls[4], "Viewed Montre Prestige 4× online — potential interest"),
            (cls[2], "No visit in 14 days — recapture opportunity"),
            (cls[6], "New Spring collection aligns with past purchase history")
        ]
    }
}
