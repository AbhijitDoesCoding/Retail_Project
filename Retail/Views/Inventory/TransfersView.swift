// TransfersView.swift
// Retail Store Management System — Inventory Controller Tab

import SwiftUI

struct TransfersView: View {
    @State private var vm = TransfersViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.backgroundSecondary.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Direction toggle
                    Picker("Direction", selection: $vm.selectedDirection) {
                        Text("Inbound").tag(TransferDirection.inbound)
                        Text("Outbound").tag(TransferDirection.outbound)
                    }
                    .pickerStyle(.segmented)
                    .screenPadding()
                    .padding(.vertical, AppTheme.Spacing.sm)
                    .background(AppTheme.Colors.backgroundSecondary)

                    if vm.isLoading {
                        Spacer(); ProgressView().tint(AppTheme.Colors.accentBlue); Spacer()
                    } else if vm.displayedTransfers.isEmpty {
                        Spacer()
                        EmptyStateView(sfSymbol: "arrow.left.arrow.right.circle", title: "No Transfers",
                                       subtitle: "No \(vm.selectedDirection == .inbound ? "inbound" : "outbound") transfers found.")
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: AppTheme.Spacing.sm) {
                                ForEach(vm.displayedTransfers) { transfer in
                                    TransferRow(transfer: transfer) {
                                        if transfer.status == .inTransit {
                                            vm.markReceived(transfer)
                                        }
                                    }
                                }
                            }
                            .screenPadding()
                            .padding(.vertical, AppTheme.Spacing.sm)
                        }
                    }
                }

                // FAB
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button { vm.showCreateSheet = true; HapticManager.light() } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 52, height: 52)
                                .background(AppTheme.Colors.accentBlue)
                                .clipShape(Circle())
                                .shadow(color: AppTheme.Colors.accentBlue.opacity(0.4), radius: 12, y: 4)
                        }
                        .padding(AppTheme.Spacing.lg)
                    }
                }
            }
            .navigationTitle("Transfers")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $vm.showCreateSheet) { CreateTransferSheet(vm: vm) }
        }
        .task { await vm.load() }
    }
}

// MARK: - Transfer Row

private struct TransferRow: View {
    let transfer: TransferOrder
    let onMarkReceived: () -> Void

    var body: some View {
        RSMSCard {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                HStack {
                    Text(transfer.productName).font(AppTheme.Typography.bodyMedium).foregroundStyle(AppTheme.Colors.textPrimary).lineLimit(1)
                    Spacer()
                    StatusBadge.transferStatus(transfer.status)
                }

                HStack(spacing: AppTheme.Spacing.xs) {
                    Text(transfer.fromStore).font(AppTheme.Typography.captionMedium).foregroundStyle(AppTheme.Colors.textSecondary)
                    Image(systemName: "arrow.right").font(.system(size: 10)).foregroundStyle(AppTheme.Colors.textTertiary)
                    Text(transfer.toStore).font(AppTheme.Typography.captionMedium).foregroundStyle(AppTheme.Colors.textSecondary)
                    Spacer()
                    Text("Qty \(transfer.quantity)").font(AppTheme.Typography.captionMedium).foregroundStyle(AppTheme.Colors.textPrimary)
                }

                HStack {
                    AvatarView(initials: transfer.requestedByName.initials, size: 18)
                    Text(transfer.requestedByName).font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                    Spacer()
                    Text(transfer.requestedAt.timeAgoDisplay).font(AppTheme.Typography.micro).foregroundStyle(AppTheme.Colors.textTertiary)
                }

                if transfer.status == .inTransit {
                    Button(action: onMarkReceived) {
                        Text("Mark Received")
                            .font(AppTheme.Typography.captionMedium)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .foregroundStyle(.white)
                            .background(AppTheme.Colors.success)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
                    }
                }
            }
        }
    }
}

// MARK: - Create Transfer Sheet

private struct CreateTransferSheet: View {
    @Bindable var vm: TransfersViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Route") {
                    Picker("From Store", selection: $vm.newFromStore) {
                        ForEach(vm.storeCodes, id: \.self) { Text($0).tag($0) }
                    }
                    Picker("To Store", selection: $vm.newToStore) {
                        ForEach(vm.storeCodes, id: \.self) { Text($0).tag($0) }
                    }
                }
                Section("Product") {
                    TextField("Product Name", text: $vm.newProductName)
                    Stepper("Quantity: \(vm.newQuantity)", value: $vm.newQuantity, in: 1...100)
                }
                Section("Notes") {
                    TextField("Optional notes…", text: $vm.newNotes, axis: .vertical).lineLimit(2, reservesSpace: true)
                }
            }
            .navigationTitle("New Transfer").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { vm.showCreateSheet = false }.foregroundStyle(AppTheme.Colors.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Create") { vm.createTransfer() }.fontWeight(.semibold).foregroundStyle(AppTheme.Colors.accentBlue)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
