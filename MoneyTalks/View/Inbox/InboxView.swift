//  ContentView.swift
//  MoneyTalks
//  Created by Holger Hinzberg on 25.09.26.

import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct InboxView: View {

    @Environment(RevenueRepository.self) private var repository
    @Environment(WalletRepository.self) private var walletRepository
    @Environment(RuleRepository.self) private var ruleRepository
    @Environment(CSVImportCoordinator.self) private var importCoordinator

    @State private var selectedRevenueID: Revenue.ID?
    @State private var isInspectorPresented = true
    @State private var isConfirmingConfirmAll = false
    @State private var rulesResultMessage: String?

    var body: some View {
        @Bindable var importCoordinator = importCoordinator
        @Bindable var repository = repository

        VStack(spacing: 0) {
            RevenueTimeFilterView(filter: $repository.inboxFilter)
            Divider()
            RevenueSearchFilterView(filter: $repository.inboxFilter)
            Divider()
            Group {
                if repository.revenues.isEmpty {
                    ContentUnavailableView("No Revenues",
                                           systemImage: "list.bullet.rectangle",
                                           description: Text("Use File ▸ Import CSV… to load transactions."))
                } else if repository.filteredInboxRevenues.isEmpty {
                    ContentUnavailableView("Inbox is Empty",
                                           systemImage: "tray",
                                           description: Text("All revenues are confirmed in the wallet or do not match the current filters."))
                } else {
                    List(selection: $selectedRevenueID) {
                        ForEach(repository.filteredInboxRevenues) { revenue in
                            RevenueRowView(revenue: revenue)
                                .tag(revenue.id)
                        }
                        .onDelete(perform: removeRevenues)
                    }
                    .environment(\.onRulesApplied) { count in
                        let label = count == 1 ? "wallet" : "wallets"
                        rulesResultMessage = "\(count) \(label) applied."
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(minWidth: 640, minHeight: 400)
        .safeAreaInset(edge: .bottom) {
            statusBar
        }
        .onChange(of: repository.filteredInboxRevenues) {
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
                    let count = ruleRepository.applyRules(to: repository.revenues,
                                                          using: repository)
                    let label = count == 1 ? "wallet" : "wallets"
                    rulesResultMessage = "\(count) \(label) applied."
                } label: {
                    Label("Run Rules", systemImage: "tag.fill")
                }
                .help("Apply all rules to inbox items")
                .disabled(ruleRepository.rules.isEmpty || repository.filteredInboxRevenues.isEmpty)
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    ruleRepository.removeWallets(from: repository.revenues,
                                                 using: repository)
                } label: {
                    Label("Remove all Wallets", systemImage: "tag.slash.fill")
                }
                .help("Remove all wallet assignments from inbox items")
                .disabled(repository.filteredInboxRevenues.allSatisfy { $0.wallet == nil })
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isConfirmingConfirmAll = true
                } label: {
                    Label("Confirm Wallets", systemImage: "checkmark")
                }
                .help("Confirm all revenues with an assigned wallet")
                .disabled(unconfirmedWithWalletCount == 0)
            }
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
        .fileImporter(isPresented: $importCoordinator.isImportingCSV,
                      allowedContentTypes: [.commaSeparatedText, .plainText],
                      allowsMultipleSelection: true,
                      onCompletion: importFiles)
        .alert("CSV Import Failed",
               isPresented: Binding(get: { importCoordinator.errorMessage != nil },
                                    set: { if !$0 { importCoordinator.errorMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(importCoordinator.errorMessage ?? "")
        }
        .alert("Items Skipped",
               isPresented: Binding(get: { importCoordinator.skippedItemsMessage != nil },
                                    set: { if !$0 { importCoordinator.skippedItemsMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(importCoordinator.skippedItemsMessage ?? "")
        }
        .alert("Confirm All Wallets?",
               isPresented: $isConfirmingConfirmAll) {
            Button("Confirm", role: .destructive) {
                confirmAllUnconfirmedWithWallet()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This marks \(unconfirmedWithWalletCount) revenue(s) with an assigned wallet as confirmed.")
        }
        .alert("Rules Applied",
               isPresented: Binding(get: { rulesResultMessage != nil },
                                    set: { if !$0 { rulesResultMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(rulesResultMessage ?? "")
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
        return repository.filteredInboxRevenues.first { $0.id == selectedRevenueID }
    }

    private func clearSelectionIfFilteredOut() {
        guard selectedRevenueID != nil, selectedRevenue == nil else { return }
        selectedRevenueID = nil
    }

    /// Resets the wallet filter when the filtered wallet no longer exists,
    /// otherwise the inbox would stay empty without a visible cause.
    private func clearFilterIfWalletWasDeleted() {
        guard let filterWalletID = repository.inboxFilter.walletID else { return }
        if !walletRepository.wallets.contains(where: { $0.id == filterWalletID }) {
            repository.inboxFilter.walletID = nil
        }
    }

    private func importFiles(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            importCoordinator.importRevenues(from: urls,
                                              into: repository,
                                              ruleRepository: ruleRepository)
        case .failure(let error):
            guard !Self.isCancellation(error) else { return }
            importCoordinator.errorMessage = error.localizedDescription
        }
    }

    private func removeRevenues(atOffsets offsets: IndexSet) {
        let inboxRevenues = repository.filteredInboxRevenues
        for offset in offsets where inboxRevenues.indices.contains(offset) {
            repository.remove(id: inboxRevenues[offset].id)
        }
    }

    private var unconfirmedWithWalletCount: Int {
        repository.revenues.filter { $0.wallet != nil && !$0.walletConfirmed }.count
    }

    @ViewBuilder
    private var statusBar: some View {
        HStack(spacing: 6) {
            let filtered = repository.filteredInboxRevenues
            let withoutWallet = filtered.filter { $0.wallet == nil }.count
            let itemLabel = filtered.count == 1 ? "item" : "items"
            Text("\(filtered.count) \(itemLabel)")
                .font(.callout)
                .foregroundStyle(.secondary)
            if withoutWallet > 0 {
                Text("·")
                    .font(.callout)
                    .foregroundStyle(.tertiary)
                Button {
                    selectFirstWithoutWallet()
                } label: {
                    Text("\(withoutWallet) without a wallet")
                        .font(.callout)
                        .foregroundStyle(.orange)
                        .underline()
                }
                .buttonStyle(.plain)
                .help("Jump to the first revenue without a wallet")
            }
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 7)
        .background(.bar)
        .overlay(alignment: .top) {
            Divider()
        }
    }

    private func selectFirstWithoutWallet() {
        guard let first = repository.filteredInboxRevenues.first(where: { $0.wallet == nil }) else { return }
        selectedRevenueID = first.id
        if !isInspectorPresented {
            isInspectorPresented = true
        }
    }

    private func confirmAllUnconfirmedWithWallet() {
        var changed = false
        for revenue in repository.revenues where revenue.wallet != nil && !revenue.walletConfirmed {
            revenue.walletConfirmed = true
            changed = true
        }
        if changed {
            try? repository.modelContext.save()
        }
    }

    private static func isCancellation(_ error: Error) -> Bool {
        (error as? CocoaError)?.code == .userCancelled
    }
}

#Preview {
    let container = try! ModelContainer(for: Revenue.self, Wallet.self, Rule.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    return InboxView()
        .environment(RevenueRepository(modelContext: container.mainContext))
        .environment(WalletRepository(modelContext: container.mainContext))
        .environment(RuleRepository(modelContext: container.mainContext))
        .environment(CSVImportCoordinator())
}
