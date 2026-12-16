//
//  RevenueSearchFilterView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 16.12.26.
//

import SwiftData
import SwiftUI

/// Filter bar segment for wallet selection and free-text search.
struct RevenueSearchFilterView: View {

    @Binding var filter: RevenueFilter

    @Environment(WalletRepository.self) private var walletRepository

    var body: some View {
        HStack(spacing: 0) {
            Picker("Wallet", selection: $filter.walletID) {
                Text("All Wallets").tag(Wallet.ID?.none)
                ForEach(walletRepository.wallets) { wallet in
                    Text(wallet.name).tag(Wallet.ID?.some(wallet.id))
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .overlay(alignment: .leading) {
                Text("Wallet")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .allowsHitTesting(false)
                    .offset(x: 6)
            }

            Spacer().frame(width: 16)

            TextField("Search", text: $filter.searchText)
                .textFieldStyle(.roundedBorder)
                .frame(minWidth: 160, maxWidth: 300)

            Spacer().frame(width: 16)

            Button("Clear Filters") {
                filter = RevenueFilter()
            }
            .buttonStyle(.bordered)
            .tint(.secondary)
            .help("Reset all filters")
            .disabled(!hasActiveFilters)

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private var hasActiveFilters: Bool {
        filter.startDate != nil
            || filter.endDate != nil
            || filter.walletID != nil
            || !filter.searchText.isEmpty
    }
}

#Preview {
    let container = try! ModelContainer(for: Revenue.self, Wallet.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    return RevenueSearchFilterView(filter: .constant(RevenueFilter()))
        .environment(WalletRepository(modelContext: container.mainContext))
}
