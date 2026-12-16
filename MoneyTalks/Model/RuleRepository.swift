//
//  RuleRepository.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 22.10.26.
//

import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class RuleRepository {

    private let modelContext: ModelContext

    /// All rules, oldest first. The rule that was created first wins, if
    /// several rules match a revenue.
    private(set) var rules: [Rule] = []
    private(set) var lastSaveErrorMessage: String?

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        let descriptor = FetchDescriptor<Rule>(sortBy: [SortDescriptor(\Rule.createdAt)])
        rules = (try? modelContext.fetch(descriptor)) ?? []
    }

    /// Adds the rule unless another one with the same id is already stored.
    /// - Returns: true if the rule was added, false if it was skipped as a duplicate.
    @discardableResult
    func add(_ rule: Rule) -> Bool {
        guard insert(rule) else { return false }
        save()
        return true
    }

    /// Adds all rules that are not stored yet, duplicates within the batch are skipped as well.
    /// - Returns: the number of added rules.
    @discardableResult
    func add(contentsOf newRules: [Rule]) -> Int {
        var addedCount = 0
        for rule in newRules {
            if insert(rule) {
                addedCount += 1
            }
        }
        if addedCount > 0 {
            save()
        }
        return addedCount
    }

    /// Copies the values of the given rule onto the stored rule with the same id.
    /// - Returns: true if a rule with that id was found and updated.
    @discardableResult
    func update(_ rule: Rule) -> Bool {
        guard let storedRule = rules.first(where: { $0.id == rule.id }) else { return false }
        storedRule.beneficiaryOrPayer = rule.beneficiaryOrPayer
        storedRule.iban = rule.iban
        storedRule.note = rule.note
        storedRule.wallet = rule.wallet
        save()
        return true
    }

    func remove(_ rule: Rule) {
        remove(id: rule.id)
    }

    func remove(id: Rule.ID) {
        guard let rule = rules.first(where: { $0.id == id }) else { return }
        rules.removeAll { $0.id == id }
        modelContext.delete(rule)
        save()
    }

    func remove(at index: Int) {
        guard rules.indices.contains(index) else { return }
        remove(id: rules[index].id)
    }

    func remove(atOffsets offsets: IndexSet) {
        let removedRules = offsets.compactMap { rules.indices.contains($0) ? rules[$0] : nil }
        for rule in removedRules {
            remove(rule)
        }
    }

    func removeAll() {
        for rule in rules {
            modelContext.delete(rule)
        }
        rules.removeAll()
        save()
    }

    /// Applies all rules to every unconfirmed inbox revenue. Each revenue is
    /// checked against every rule and the wallet of the last matching rule
    /// wins, so later rules can override earlier ones. walletConfirmed is
    /// never set by this method — confirmation is always a manual step.
    /// The rule's note is written only when the revenue has no existing note.
    /// - Returns: the number of revenues that had a wallet assigned or changed.
    @discardableResult
    func applyRules(to revenues: [Revenue], using revenueRepository: RevenueRepository) -> Int {
        let inboxRevenues = revenues.filter { !$0.walletConfirmed }
        var assignedCount = 0
        for revenue in inboxRevenues {
            var matchingWallet: Wallet? = nil
            var matchingNote: String = ""
            for rule in rules where rule.matches(revenue) {
                if let wallet = rule.wallet {
                    matchingWallet = wallet
                    matchingNote = rule.note
                }
            }
            guard let wallet = matchingWallet else { continue }
            let walletChanged = revenue.wallet?.id != wallet.id
            revenueRepository.setWallet(wallet, for: revenue)
            if !matchingNote.isEmpty, revenue.note.isEmpty {
                revenueRepository.setNote(matchingNote, for: revenue)
            }
            if walletChanged { assignedCount += 1 }
        }
        return assignedCount
    }

    /// Removes the wallet assignment from every unconfirmed inbox revenue.
    /// - Returns: the number of revenues that had their wallet cleared.
    @discardableResult
    func removeWallets(from revenues: [Revenue], using revenueRepository: RevenueRepository) -> Int {
        let inboxRevenues = revenues.filter { !$0.walletConfirmed && $0.wallet != nil }
        for revenue in inboxRevenues {
            revenueRepository.setWallet(nil, for: revenue)
        }
        return inboxRevenues.count
    }

    private func insert(_ rule: Rule) -> Bool {
        guard !rules.contains(where: { $0.id == rule.id }) else { return false }
        rules.append(rule)
        sortRules()
        modelContext.insert(rule)
        return true
    }

    /// Oldest rule first. Rules that were created in the same second are
    /// sorted by their id, so the order is stable.
    private func sortRules() {
        rules.sort { ($0.createdAt, $0.id.uuidString) < ($1.createdAt, $1.id.uuidString) }
    }

    private func save() {
        do {
            try modelContext.save()
            lastSaveErrorMessage = nil
        } catch {
            lastSaveErrorMessage = error.localizedDescription
        }
    }
}
