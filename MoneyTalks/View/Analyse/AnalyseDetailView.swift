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

    var body: some View {
        @Bindable var revenueRepository = revenueRepository

        VStack(spacing: 0) {
            RevenueTimeFilterView(filter: $revenueRepository.analyseFilter)
            Divider()

            if topGroups.isEmpty {
                ContentUnavailableView(
                    "No Data",
                    systemImage: "chart.bar.xaxis",
                    description: Text("No confirmed revenues match the selected time period.")
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(topGroups, id: \.wallet.id) { group in
                            AnalyseWalletGroupView(
                                wallet: group.wallet,
                                revenues: group.revenues,
                                currencyCode: currencyCode
                            )
                        }
                    }
                    .padding(16)
                }
            }
        }
        .frame(minWidth: 540, minHeight: 400)
    }

    // MARK: - Data

    /// Confirmed revenues within the selected date range.
    private var filteredRevenues: [Revenue] {
        revenueRepository.revenues.filter { revenue in
            revenue.walletConfirmed && revenue.wallet != nil && revenueRepository.analyseFilter.matches(revenue)
        }
    }

    /// Groups of revenues keyed by wallet, sorted by absolute combined amount
    /// descending, capped at the top 5.
    private var topGroups: [WalletGroup] {
        // Build a dict: walletID → (wallet, [Revenue])
        var byWallet: [UUID: WalletGroup] = [:]
        for revenue in filteredRevenues {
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

    let groceries = Wallet(name: "Groceries", imageName: "cart.fill",    isIncomming: false, color: .orange)
    let housing   = Wallet(name: "Housing",   imageName: "house.fill",   isIncomming: false, color: .blue)
    let travel    = Wallet(name: "Travel",    imageName: "airplane",     isIncomming: false, color: .purple)
    walletRepo.add(groceries)
    walletRepo.add(housing)
    walletRepo.add(travel)

    func makeRevenue(payer: String, amount: Double, wallet: Wallet, daysAgo: Double) -> Revenue {
        let r = Revenue(accountNumber: "DE00", bookingDate: Date(timeIntervalSinceNow: -daysAgo * 86400),
                        valueDate: Date(), bookingText: "LASTSCHRIFT", purpose: "Rechnung",
                        creditorIdentifier: nil, mandateReference: nil, endToEndReference: nil,
                        collectorReference: nil, originalDirectDebitAmount: nil,
                        directDebitReturnCosts: nil, beneficiaryOrPayer: payer,
                        iban: "DE01", bic: "TESTBIC", amount: Decimal(amount), currency: "EUR",
                        info: "", category: nil)
        r.wallet = wallet
        r.walletConfirmed = true
        return r
    }

    revenueRepo.add(makeRevenue(payer: "Rewe",         amount: -45.20, wallet: groceries, daysAgo: 2))
    revenueRepo.add(makeRevenue(payer: "Aldi",         amount: -32.80, wallet: groceries, daysAgo: 10))
    revenueRepo.add(makeRevenue(payer: "Vermieter",    amount: -900.0, wallet: housing,   daysAgo: 1))
    revenueRepo.add(makeRevenue(payer: "Lufthansa",    amount: -210.0, wallet: travel,    daysAgo: 5))
    revenueRepo.add(makeRevenue(payer: "Hotel Adlon",  amount: -180.0, wallet: travel,    daysAgo: 4))

    return AnalyseDetailView()
        .environment(revenueRepo)
        .environment(walletRepo)
        .modelContainer(container)
}
