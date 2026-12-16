//
//  RuleEditorView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 22.10.26.
//

import SwiftData
import SwiftUI

/// Adds a new rule or edits an existing one. When a rule is saved it is
/// applied to all revenues that do not have a wallet yet.
struct RuleEditorView: View {

    /// The rule that is edited, nil when a new rule is created.
    private let editedRule: Rule?
    /// Called after save with the number of inbox revenues that had a wallet assigned or changed.
    private let onRulesApplied: ((Int) -> Void)?

    @Environment(RuleRepository.self) private var ruleRepository
    @Environment(WalletRepository.self) private var walletRepository
    @Environment(RevenueRepository.self) private var revenueRepository
    @Environment(\.dismiss) private var dismiss

    @State private var beneficiaryOrPayer: String
    @State private var iban: String
    @State private var note: String
    @State private var walletID: Wallet.ID?

    /// Creates a new rule, prefilled with the values of the revenue.
    init(revenue: Revenue, onRulesApplied: ((Int) -> Void)? = nil) {
        editedRule = nil
        self.onRulesApplied = onRulesApplied
        _beneficiaryOrPayer = State(initialValue: revenue.beneficiaryOrPayer)
        _iban = State(initialValue: revenue.iban.trimmingCharacters(in: .whitespacesAndNewlines))
        _note = State(initialValue: "")
        _walletID = State(initialValue: revenue.wallet?.id)
    }

    /// Edits the given rule.
    init(rule: Rule, onRulesApplied: ((Int) -> Void)? = nil) {
        editedRule = rule
        self.onRulesApplied = onRulesApplied
        _beneficiaryOrPayer = State(initialValue: rule.beneficiaryOrPayer)
        _iban = State(initialValue: rule.iban)
        _note = State(initialValue: rule.note)
        _walletID = State(initialValue: rule.wallet?.id)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Beneficiary / Payer", text: $beneficiaryOrPayer)
                TextField("IBAN", text: $iban)
                Picker("Wallet", selection: $walletID) {
                    Text("No Wallet").tag(Wallet.ID?.none)
                    ForEach(walletRepository.wallets) { wallet in
                        Text(wallet.name).tag(Wallet.ID?.some(wallet.id))
                    }
                }
                TextField("Note", text: $note)
            }
            .formStyle(.grouped)
            .navigationTitle(editedRule == nil ? "New Rule" : "Edit Rule")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(editedRule == nil ? "Add" : "Save") {
                        save()
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(!canSave)
                }
            }
        }
        .frame(width: 420, height: 280)
    }

    /// A rule without any criterion would never match a revenue.
    private var canSave: Bool {
        !beneficiaryOrPayer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !iban.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func save() {
        let wallet = walletID.flatMap { walletID in
            walletRepository.wallets.first { $0.id == walletID }
        }

        if let editedRule {
            let changed = Rule(id: editedRule.id,
                               beneficiaryOrPayer: beneficiaryOrPayer.trimmingCharacters(in: .whitespacesAndNewlines),
                               iban: iban.trimmingCharacters(in: .whitespacesAndNewlines),
                               note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                               wallet: wallet,
                               createdAt: editedRule.createdAt)
            ruleRepository.update(changed)
        } else {
            let rule = Rule(beneficiaryOrPayer: beneficiaryOrPayer.trimmingCharacters(in: .whitespacesAndNewlines),
                            iban: iban.trimmingCharacters(in: .whitespacesAndNewlines),
                            note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                            wallet: wallet)
            ruleRepository.add(rule)
        }

        let count = ruleRepository.applyRules(to: revenueRepository.revenues, using: revenueRepository)
        onRulesApplied?(count)
        dismiss()
    }
}

#Preview("New Rule") {
    let container = try! ModelContainer(for: Revenue.self, Wallet.self, Rule.self,
                                        configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let walletRepository = WalletRepository(modelContext: container.mainContext)
    let wallet = Wallet(name: "Girokonto", imageName: "banknote.fill", isIncomming: true)
    walletRepository.add(wallet)
    let revenue = Revenue(accountNumber: "DE12345678901234567890",
                          bookingDate: Date(),
                          valueDate: Date(),
                          bookingText: "FOLGELASTSCHRIFT",
                          purpose: "Rechnung 4711",
                          creditorIdentifier: nil,
                          mandateReference: nil,
                          endToEndReference: nil,
                          collectorReference: nil,
                          originalDirectDebitAmount: nil,
                          directDebitReturnCosts: nil,
                          beneficiaryOrPayer: "Telekom Deutschland GmbH",
                          iban: "DE02120300000000202051",
                          bic: "BYLADEM1001",
                          amount: -49.90,
                          currency: "EUR",
                          info: "Umsatz gebucht",
                          category: nil)
    revenue.wallet = wallet
    return RuleEditorView(revenue: revenue)
        .environment(RuleRepository(modelContext: container.mainContext))
        .environment(walletRepository)
        .environment(RevenueRepository(modelContext: container.mainContext))
}
