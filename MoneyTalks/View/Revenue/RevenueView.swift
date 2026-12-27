//  RevenueView.swift
//  MoneyTalks
//  Created by Holger Hinzberg on 21.10.26.

import SwiftData
import SwiftUI

struct RevenueView: View {

    @Environment(RevenueRepository.self) private var repository
    @Environment(WalletRepository.self) private var walletRepository

    @State private var selectedRevenueID: Revenue.ID?
    @State private var isInspectorPresented = true

    var body: some View {
        @Bindable var repository = repository

        VStack(spacing: 0) {
            RevenueTimeFilterView(filter: $repository.confirmedFilter)
            Divider()
            RevenueSearchFilterView(filter: $repository.confirmedFilter)
            Divider()
            Group {
                if repository.revenues.isEmpty {
                    ContentUnavailableView("No Revenues",
                                           systemImage: "list.bullet.rectangle",
                                           description: Text("Use File ▸ Import CSV… to load transactions."))
                } else if repository.filteredConfirmedRevenues.isEmpty {
                    ContentUnavailableView("No Revenues",
                                           systemImage: "tray",
                                           description: Text("No confirmed revenues match the current filters."))
                } else {
                    List(selection: $selectedRevenueID) {
                        ForEach(repository.filteredConfirmedRevenues) { revenue in
                            RevenueRowView(revenue: revenue)
                                .tag(revenue.id)
                        }
                        .onDelete(perform: removeRevenues)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 640, minHeight: 400)
        .safeAreaInset(edge: .bottom) {
            if !repository.filteredConfirmedRevenues.isEmpty {
                let revenues = repository.filteredConfirmedRevenues
                let total = revenues.reduce(Decimal.zero) { $0 + $1.amount }
                RevenueSummaryBar(
                    cells: [
                        .init(label: revenues.count == 1 ? "1 item" : "\(revenues.count) items",
                              value: total,
                              color: total < 0 ? .red : .green)
                    ],
                    currencyCode: currencyCode
                )
            }
        }
        .onChange(of: repository.filteredConfirmedRevenues) {
            clearSelectionIfFilteredOut()
        }
        .onChange(of: walletRepository.wallets) {
            clearFilterIfWalletWasDeleted()
        }
        .inspector(isPresented: Binding(get: { isInspectorPresented }, set: { isInspectorPresented = $0 })) {
            inspector
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isInspectorPresented.toggle()
                } label: {
                    Label("Inspector", systemImage: "sidebar.trailing")
                }
                .help("Show or hide the inspector")
                .keyboardShortcut("i", modifiers: .command)
            }
        }
    }

    @ViewBuilder
    private var inspector: some View {
        if let revenue = selectedRevenue {
            RevenueDetailView(revenue: revenue)
                .inspectorColumnWidth(min: 280, ideal: 340, max: 440)
        } else {
            ContentUnavailableView("No Selection",
                                   systemImage: "sidebar.trailing",
                                   description: Text("Select a revenue to see its details."))
        }
    }

    private var selectedRevenue: Revenue? {
        guard let selectedRevenueID else { return nil }
        return repository.filteredConfirmedRevenues.first { $0.id == selectedRevenueID }
    }

    private func clearSelectionIfFilteredOut() {
        guard selectedRevenueID != nil, selectedRevenue == nil else { return }
        selectedRevenueID = nil
    }

    /// Resets the wallet filter when the filtered wallet no longer exists,
    /// otherwise the list would stay empty without a visible cause.
    private func clearFilterIfWalletWasDeleted() {
        guard let filterWalletID = repository.confirmedFilter.walletID else { return }
        if !walletRepository.wallets.contains(where: { $0.id == filterWalletID }) {
            repository.confirmedFilter.walletID = nil
        }
    }

    private func removeRevenues(atOffsets offsets: IndexSet) {
        let confirmedRevenues = repository.filteredConfirmedRevenues
        for offset in offsets where confirmedRevenues.indices.contains(offset) {
            repository.remove(id: confirmedRevenues[offset].id)
        }
    }

    /// All revenues are expected to share the same currency; the first one
    /// of the list defines it.
    private var currencyCode: String {
        repository.filteredConfirmedRevenues.first?.currency ?? "EUR"
    }
}

#Preview {
    let container = try! ModelContainer(for: Revenue.self, Wallet.self, Rule.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    return RevenueView()
        .environment(RevenueRepository(modelContext: container.mainContext))
        .environment(WalletRepository(modelContext: container.mainContext))
        .environment(RuleRepository(modelContext: container.mainContext))
}
