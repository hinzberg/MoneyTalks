//
//  RulesView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 21.10.26.
//

import SwiftData
import SwiftUI

struct RulesView: View {

    @Environment(RuleRepository.self) private var ruleRepository
    @Environment(RevenueRepository.self) private var revenueRepository
    @Environment(WalletRepository.self) private var walletRepository

    @State private var selectedRuleID: Rule.ID?
    @State private var editorTarget: RuleEditorTarget?
    @State private var rulesResultMessage: String?

    var body: some View {
        Group {
            if ruleRepository.rules.isEmpty {
                ContentUnavailableView("No Rules",
                                       systemImage: "arrow.forward.folder",
                                       description: Text("Right-click a revenue and choose \"Add Rule\" to create your first rule."))
            } else {
                List(selection: $selectedRuleID) {
                    ForEach(ruleRepository.rules) { rule in
                        RuleRowView(rule: rule)
                            .tag(rule.id)
                            .overlay {
                                DoubleClickDetector {
                                    beginEditing(rule)
                                }
                            }
                            .contextMenu {
                                Button("Edit") {
                                    beginEditing(rule)
                                }
                                Button("Apply Rules") {
                                    applyAllRules()
                                }
                                Button("Delete", role: .destructive) {
                                    delete(rule)
                                }
                            }
                    }
                    .onDelete(perform: removeRules)
                }
            }
        }
        .frame(minWidth: 640, minHeight: 400)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editorTarget = RuleEditorTarget(id: UUID())
                } label: {
                    Label("Add Rule", systemImage: "plus")
                }
                .help("Add a rule")
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    editSelectedRule()
                } label: {
                    Label("Edit Rule", systemImage: "pencil")
                }
                .help("Edit the selected rule")
                .disabled(selectedRule == nil)
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    applyAllRules()
                } label: {
                    Label("Apply Rules", systemImage: "arrow.triangle.2.circlepath")
                }
                .help("Apply all rules to inbox revenues")
            }
            ToolbarItem(placement: .primaryAction) {
                Button(role: .destructive) {
                    deleteSelectedRule()
                } label: {
                    Label("Delete Rule", systemImage: "trash")
                }
                .help("Delete the selected rule")
                .disabled(selectedRule == nil)
            }
        }
        .sheet(item: $editorTarget) { target in
            if let rule = target.rule {
                RuleEditorView(rule: rule)
            } else {
                RuleEditorView(revenue: emptyRevenue())
            }
        }
        .alert("Rules Applied",
               isPresented: Binding(get: { rulesResultMessage != nil },
                                    set: { if !$0 { rulesResultMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(rulesResultMessage ?? "")
        }
    }

    private var selectedRule: Rule? {
        guard let selectedRuleID else { return nil }
        return ruleRepository.rules.first { $0.id == selectedRuleID }
    }

    private func beginEditing(_ rule: Rule) {
        editorTarget = RuleEditorTarget(id: rule.id, rule: rule)
    }

    private func editSelectedRule() {
        guard let selectedRule else { return }
        beginEditing(selectedRule)
    }

    private func delete(_ rule: Rule) {
        ruleRepository.remove(rule)
        if selectedRuleID == rule.id {
            selectedRuleID = nil
        }
    }

    private func removeRules(atOffsets offsets: IndexSet) {
        let rules = ruleRepository.rules
        for offset in offsets.sorted(by: >) where rules.indices.contains(offset) {
            delete(rules[offset])
        }
    }

    private func deleteSelectedRule() {
        guard let selectedRule else { return }
        delete(selectedRule)
    }

    private func applyAllRules() {
        let count = ruleRepository.applyRules(to: revenueRepository.revenues, using: revenueRepository)
        let label = count == 1 ? "wallet" : "wallets"
        rulesResultMessage = "\(count) \(label) applied."
    }

    /// Provides empty prefill values when creating a rule without a revenue.
    private func emptyRevenue() -> Revenue {
        Revenue(accountNumber: "",
               bookingDate: Date(),
               valueDate: Date(),
               bookingText: "",
               purpose: "",
               creditorIdentifier: nil,
               mandateReference: nil,
               endToEndReference: nil,
               collectorReference: nil,
               originalDirectDebitAmount: nil,
               directDebitReturnCosts: nil,
               beneficiaryOrPayer: "",
               iban: "",
               bic: "",
               amount: 0,
               currency: "EUR",
               info: "",
               category: nil)
    }
}

/// Identifies which rule the editor sheet is working on. A nil rule means a new rule.
private struct RuleEditorTarget: Identifiable {

    let id: UUID
    let rule: Rule?

    init(id: UUID, rule: Rule? = nil) {
        self.id = id
        self.rule = rule
    }
}

#Preview {
    let container = try! ModelContainer(for: Revenue.self, Wallet.self, Rule.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let walletRepository = WalletRepository(modelContext: container.mainContext)
    let ruleRepository = RuleRepository(modelContext: container.mainContext)
    let wallet = Wallet(name: "Girokonto", imageName: "banknote.fill", isIncomming: true)
    walletRepository.add(wallet)
    ruleRepository.add(Rule(beneficiaryOrPayer: "Telekom", iban: "", note: "Internet", wallet: wallet))
    return RulesView()
        .modelContainer(container)
        .environment(ruleRepository)
        .environment(RevenueRepository(modelContext: container.mainContext))
        .environment(walletRepository)
}
