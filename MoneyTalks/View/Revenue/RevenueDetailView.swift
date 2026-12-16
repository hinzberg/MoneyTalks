//
//  RevenueDetailView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 25.09.26.
//

import SwiftData
import SwiftUI

struct RevenueDetailView: View {

    let revenue: Revenue

    @Environment(RevenueRepository.self) private var repository
    @Environment(WalletRepository.self) private var walletRepository

    @State private var isClassificationExpanded = true
    @State private var isBookingExpanded = true
    @State private var isCounterpartyExpanded = false
    @State private var isAmountExpanded = false
    @State private var isSEPAExpanded = false
    @State private var isNoteExpanded = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                DisclosureGroup("Classification", isExpanded: $isClassificationExpanded) {
                    LabeledContent("Category") { text(revenue.category) }

                    Picker("Wallet", selection: Binding(
                        get: { revenue.wallet },
                        set: { repository.setWallet($0, for: revenue) }
                    )) {
                        Label("No Wallet", systemImage: "minus.circle")
                            .tag(Optional<Wallet>.none)
                        ForEach(walletRepository.wallets) { wallet in
                            WalletLabel(wallet: wallet)
                                .tag(wallet as Wallet?)
                        }
                    }
                    .pickerStyle(.menu)

                    if revenue.walletConfirmed {
                        Label("Wallet Confirmed", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .transition(.opacity)
                    } else {
                        Button("Confirm Wallet") {
                            withAnimation(.easeInOut(duration: 0.25)) {
                                repository.setWalletConfirmed(true, for: revenue)
                            }
                        }
                        .disabled(revenue.wallet == nil)
                        .help(revenue.wallet == nil ? "Select a wallet to confirm this revenue" : "")
                        .transition(.opacity)
                    }
                }
                .labeledContentStyle(.inverted)
                .disclosureGroupStyle(CustomDisclosureStyle())
                .padding(.horizontal, 14)
                .padding(.top, 8)

                Divider().padding(.horizontal, 14)

                DisclosureGroup("Booking", isExpanded: $isBookingExpanded) {
                    LabeledContent("Account Number") { text(revenue.accountNumber) }
                    LabeledContent("Booking Date") { date(revenue.bookingDate) }
                    LabeledContent("Value Date") { date(revenue.valueDate) }
                    LabeledContent("Booking Text") { text(revenue.bookingText) }
                    LabeledContent("Info") { text(revenue.info) }
                    LabeledContent("Purpose") { text(revenue.purpose) }
                }
                .labeledContentStyle(.inverted)
                .disclosureGroupStyle(CustomDisclosureStyle())
                .padding(.horizontal, 14)

                Divider().padding(.horizontal, 14)

                DisclosureGroup("Counterparty", isExpanded: $isCounterpartyExpanded) {
                    LabeledContent("Beneficiary or Payer") { text(revenue.beneficiaryOrPayer) }
                    LabeledContent("IBAN") { text(revenue.iban) }
                    LabeledContent("BIC") { text(revenue.bic) }
                }
                .labeledContentStyle(.inverted)
                .disclosureGroupStyle(CustomDisclosureStyle())
                .padding(.horizontal, 14)

                Divider().padding(.horizontal, 14)

                DisclosureGroup("Amount", isExpanded: $isAmountExpanded) {
                    LabeledContent("Amount") { amount(revenue.amount) }
                    LabeledContent("Currency") { text(revenue.currency) }
                    LabeledContent("Original Amount") { amount(revenue.originalDirectDebitAmount) }
                    LabeledContent("Return Costs") { amount(revenue.directDebitReturnCosts) }
                }
                .labeledContentStyle(.inverted)
                .disclosureGroupStyle(CustomDisclosureStyle())
                .padding(.horizontal, 14)

                Divider().padding(.horizontal, 14)

                DisclosureGroup("SEPA", isExpanded: $isSEPAExpanded) {
                    LabeledContent("Creditor ID") { text(revenue.creditorIdentifier) }
                    LabeledContent("Mandate Reference") { text(revenue.mandateReference) }
                    LabeledContent("End-to-End Reference") { text(revenue.endToEndReference) }
                    LabeledContent("Collector Reference") { text(revenue.collectorReference) }
                }
                .labeledContentStyle(.inverted)
                .disclosureGroupStyle(CustomDisclosureStyle())
                .padding(.horizontal, 14)

                Divider().padding(.horizontal, 14)

                DisclosureGroup("Note", isExpanded: $isNoteExpanded) {
                    TextField("Add a note…", text: noteSelection, axis: .vertical)
                        .lineLimit(4...12)
                        .textFieldStyle(.roundedBorder)
                }
                .disclosureGroupStyle(CustomDisclosureStyle())
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
            }
        }
    }

    var noteSelection: Binding<String> {
        Binding(
            get: { revenue.note },
            set: { repository.setNote($0, for: revenue) }
        )
    }

    func text(_ value: String?) -> Text {
        guard let value, !value.isEmpty else { return Text("—") }
        return Text(value)
    }

    func date(_ value: Date) -> Text {
        Text(value, format: .dateTime.day().month(.twoDigits).year())
    }

    func amount(_ value: Decimal?) -> Text {
        guard let value else { return Text("—") }
        return Text(value, format: .currency(code: revenue.currency))
    }
}

private struct WalletLabel: View {

    let wallet: Wallet

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: wallet.imageName)
                .font(.caption)
                .foregroundStyle(.white)
                .frame(width: 16, height: 16)
                .background(wallet.color, in: Circle())
            Text(wallet.name)
        }
    }
}

#Preview {
    let container = try! ModelContainer(for: Revenue.self, Wallet.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let revenue = Revenue(
        accountNumber: "DE43443500600018309831",
        bookingDate: Date(timeIntervalSince1970: 1_790_745_600),
        valueDate: Date(timeIntervalSince1970: 1_790_832_000),
        bookingText: "FOLGELASTSCHRIFT",
        purpose: "Mobilfunk Kundenkonto 0032292074 RG 37167193000621/15.09.2026",
        creditorIdentifier: "DE93ZZZ00000078611",
        mandateReference: "DE000205000610000000000000001177739",
        endToEndReference: nil,
        collectorReference: nil,
        originalDirectDebitAmount: nil,
        directDebitReturnCosts: nil,
        beneficiaryOrPayer: "Telekom Deutschland GmbH",
        iban: "DE07512108001095000911",
        bic: "SOGEDEFFXXX",
        amount: -49.95,
        currency: "EUR",
        info: "Umsatz vorgemerkt",
        category: nil,
        note: "")
    let repository = RevenueRepository(modelContext: container.mainContext)
    repository.add(revenue)
    let walletRepository = WalletRepository(modelContext: container.mainContext)
    walletRepository.add(Wallet(name: "Girokonto", imageName: "banknote.fill", isIncomming: true, color: .blue))
    walletRepository.add(Wallet(name: "Kreditkarte", imageName: "creditcard.fill", isIncomming: false, color: .red))
    return RevenueDetailView(revenue: revenue)
        .environment(repository)
        .environment(walletRepository)
}
