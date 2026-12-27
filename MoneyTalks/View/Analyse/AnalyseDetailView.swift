//
//  AnalyseDetailView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 27.12.26.
//

import SwiftData
import SwiftUI

struct AnalyseDetailView: View {

    @Environment(RevenueRepository.self) private var revenueRepository
    @Environment(WalletRepository.self) private var walletRepository

    @State private var selectedRevenueID: Revenue.ID?
    @State private var isInspectorPresented = true

    var body: some View {
        @Bindable var revenueRepository = revenueRepository

        VStack(spacing: 0) {
            RevenueTimeFilterView(filter: $revenueRepository.analyseFilter)
            Divider()

            if outgoingGroups.isEmpty && incomingGroups.isEmpty {
                ContentUnavailableView(
                    "No Data",
                    systemImage: "chart.bar.xaxis",
                    description: Text("No confirmed revenues match the selected time period.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {

                        // MARK: Outgoing
                        if !outgoingGroups.isEmpty {
                            sectionHeader("Spent", systemImage: "arrow.down.circle.fill", color: .red)
                            VStack(spacing: 10) {
                                ForEach(outgoingGroups, id: \.wallet.id) { group in
                                    AnalyseWalletGroupView(
                                        wallet: group.wallet,
                                        revenues: group.revenues,
                                        currencyCode: currencyCode,
                                        selectedRevenueID: $selectedRevenueID
                                    )
                                }
                            }
                        }

                        // MARK: Incoming
                        if !incomingGroups.isEmpty {
                            sectionHeader("Received", systemImage: "arrow.up.circle.fill", color: .green)
                            VStack(spacing: 10) {
                                ForEach(incomingGroups, id: \.wallet.id) { group in
                                    AnalyseWalletGroupView(
                                        wallet: group.wallet,
                                        revenues: group.revenues,
                                        currencyCode: currencyCode,
                                        selectedRevenueID: $selectedRevenueID
                                    )
                                }
                            }
                        }
                    }
                    .padding(16)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            if !filteredRevenues.isEmpty {
                RevenueSummaryBar(
                    cells: [
                        .init(label: "Spent",    value: totalOutgoing, color: .red),
                        .init(label: "Received", value: totalIncoming, color: .green),
                        .init(label: "Net",      value: totalIncoming + totalOutgoing,
                              color: (totalIncoming + totalOutgoing) >= 0 ? .green : .red)
                    ],
                    currencyCode: currencyCode
                )
            }
        }
        .inspector(isPresented: Binding(
            get: { isInspectorPresented },
            set: { isInspectorPresented = $0 }
        )) {
            inspectorPanel
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    isInspectorPresented.toggle()
                } label: {
                    Label("Inspector", systemImage: "sidebar.trailing")
                }
                .help("Show or hide the inspector")
            }
        }
        .frame(minWidth: 540, minHeight: 400)
    }

    // MARK: - Inspector

    @ViewBuilder
    private var inspectorPanel: some View {
        if let revenue = selectedRevenue {
            RevenueDetailView(revenue: revenue)
                .inspectorColumnWidth(min: 280, ideal: 340, max: 440)
        } else {
            ContentUnavailableView(
                "No Selection",
                systemImage: "sidebar.trailing",
                description: Text("Select a revenue to see its details.")
            )
        }
    }

    private var selectedRevenue: Revenue? {
        guard let selectedRevenueID else { return nil }
        return filteredRevenues.first { $0.id == selectedRevenueID }
    }

    // MARK: - Section header

    private func sectionHeader(_ title: String, systemImage: String, color: Color) -> some View {
        Label(title, systemImage: systemImage)
            .font(.system(size: 12, weight: .semibold, design: .rounded))
            .foregroundStyle(color)
            .padding(.horizontal, 4)
    }

    // MARK: - Data

    /// All confirmed revenues in the selected date range that have a wallet.
    private var filteredRevenues: [Revenue] {
        revenueRepository.revenues.filter { revenue in
            revenue.walletConfirmed
                && revenue.wallet != nil
                && revenueRepository.analyseFilter.matches(revenue)
        }
    }

    /// Groups sorted by absolute total descending. Outgoing = wallet.isIncomming == false.
    private var outgoingGroups: [WalletGroup] {
        groups(from: filteredRevenues.filter { !($0.wallet?.isIncomming ?? false) })
    }

    /// Groups sorted by absolute total descending. Incoming = wallet.isIncomming == true.
    private var incomingGroups: [WalletGroup] {
        groups(from: filteredRevenues.filter { $0.wallet?.isIncomming ?? false })
    }

    private func groups(from revenues: [Revenue]) -> [WalletGroup] {
        var byWallet: [UUID: WalletGroup] = [:]
        for revenue in revenues {
            guard let wallet = revenue.wallet else { continue }
            if byWallet[wallet.id] == nil {
                byWallet[wallet.id] = WalletGroup(wallet: wallet, revenues: [])
            }
            byWallet[wallet.id]!.revenues.append(revenue)
        }
        return byWallet.values
            .sorted { abs($0.total) > abs($1.total) }
            .map { $0 }
    }

    private var totalOutgoing: Decimal {
        outgoingGroups.reduce(.zero) { $0 + $1.total }
    }

    private var totalIncoming: Decimal {
        incomingGroups.reduce(.zero) { $0 + $1.total }
    }

    private var currencyCode: String {
        filteredRevenues.first?.currency ?? "EUR"
    }
}

// MARK: - Supporting type

private struct WalletGroup {
    let wallet: Wallet
    var revenues: [Revenue]

    var total: Decimal {
        revenues.reduce(.zero) { $0 + $1.amount }
    }
}

// MARK: - Preview

#Preview {
    let container = try! ModelContainer(
        for: Revenue.self, Wallet.self, Rule.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    let walletRepo = WalletRepository(modelContext: container.mainContext)
    let revenueRepo = RevenueRepository(modelContext: container.mainContext)

    let groceries = Wallet(name: "Groceries", imageName: "cart.fill",  isIncomming: false, color: .orange)
    let housing   = Wallet(name: "Housing",   imageName: "house.fill", isIncomming: false, color: .blue)
    let travel    = Wallet(name: "Travel",    imageName: "airplane",   isIncomming: false, color: .purple)
    let salary    = Wallet(name: "Salary",    imageName: "banknote.fill", isIncomming: true, color: .green)
    walletRepo.add(groceries)
    walletRepo.add(housing)
    walletRepo.add(travel)
    walletRepo.add(salary)

    func makeRevenue(payer: String, amount: Double, wallet: Wallet, daysAgo: Double) -> Revenue {
        let r = Revenue(accountNumber: "DE00",
                        bookingDate: Date(timeIntervalSinceNow: -daysAgo * 86400),
                        valueDate: Date(), bookingText: "LASTSCHRIFT", purpose: "Rechnung",
                        creditorIdentifier: nil, mandateReference: nil, endToEndReference: nil,
                        collectorReference: nil, originalDirectDebitAmount: nil,
                        directDebitReturnCosts: nil, beneficiaryOrPayer: payer,
                        iban: "DE01", bic: "TESTBIC",
                        amount: Decimal(amount), currency: "EUR",
                        info: "", category: nil)
        r.wallet = wallet
        r.walletConfirmed = true
        return r
    }

    revenueRepo.add(makeRevenue(payer: "Rewe",        amount:   -45.20, wallet: groceries, daysAgo: 2))
    revenueRepo.add(makeRevenue(payer: "Aldi",        amount:   -32.80, wallet: groceries, daysAgo: 10))
    revenueRepo.add(makeRevenue(payer: "Vermieter",   amount:  -900.00, wallet: housing,   daysAgo: 1))
    revenueRepo.add(makeRevenue(payer: "Lufthansa",   amount:  -210.00, wallet: travel,    daysAgo: 5))
    revenueRepo.add(makeRevenue(payer: "Hotel Adlon", amount:  -180.00, wallet: travel,    daysAgo: 4))
    revenueRepo.add(makeRevenue(payer: "Arbeitgeber", amount: 3200.00,  wallet: salary,    daysAgo: 3))

    return AnalyseDetailView()
        .environment(revenueRepo)
        .environment(walletRepo)
        .modelContainer(container)
}
