//
//  Rule.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 22.10.26.
//

import Foundation
import SwiftData

/// Rule that assigns a wallet to revenues of a certain counterparty.
///
/// A rule matches a revenue when the IBAN of the counterparty matches
/// exactly, or when the beneficiary/payer of the revenue contains the
/// beneficiary/payer string of the rule.
@Model
final class Rule: Hashable {

    @Attribute(.unique) var id: UUID

    /// Part of the beneficiary/payer name of the revenue that has to be
    /// contained, e.g. "Telekom". An empty value never matches.
    var beneficiaryOrPayer: String

    /// Complete IBAN of the counterparty, e.g. "DE02120300000000202051". An
    /// empty value never matches.
    var iban: String

    /// Note that is added to the revenue together with the wallet.
    var note: String

    /// The wallet that is assigned to matching revenues. Deleting the wallet
    /// keeps the rule, but it stops assigning anything.
    @Relationship(deleteRule: .nullify)
    var wallet: Wallet?

    /// Creation date, used to keep the order of the rules. The rule that was
    /// created first wins, if several rules match a revenue.
    var createdAt: Date

    init(id: UUID = UUID(),
         beneficiaryOrPayer: String = "",
         iban: String = "",
         note: String = "",
         wallet: Wallet? = nil,
         createdAt: Date = Date()) {
        self.id = id
        self.beneficiaryOrPayer = beneficiaryOrPayer
        self.iban = iban
        self.note = note
        self.wallet = wallet
        // Full seconds only, so the date survives a backup round trip.
        self.createdAt = Date(timeIntervalSince1970: createdAt.timeIntervalSince1970.rounded(.down))
    }

    /// True if the revenue matches the criteria of the rule.
    func matches(_ revenue: Revenue) -> Bool {
        if matchesIBAN(revenue) { return true }
        return matchesBeneficiaryOrPayer(revenue)
    }

    static func == (lhs: Rule, rhs: Rule) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    /// The IBAN has to match exactly (whitespace-trimmed, uppercased). An
    /// empty IBAN on the rule never matches, otherwise it would match every
    /// revenue that has no counterparty IBAN.
    private func matchesIBAN(_ revenue: Revenue) -> Bool {
        let ruleIBAN = iban.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !ruleIBAN.isEmpty else { return false }
        let revenueIBAN = revenue.iban.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return revenueIBAN == ruleIBAN
    }

    /// The beneficiary/payer of the revenue has to contain the
    /// beneficiary/payer of the rule. An empty value of the rule never
    /// matches, otherwise the rule would match every revenue.
    private func matchesBeneficiaryOrPayer(_ revenue: Revenue) -> Bool {
        let ruleName = beneficiaryOrPayer.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !ruleName.isEmpty else { return false }
        return revenue.beneficiaryOrPayer.localizedCaseInsensitiveContains(ruleName)
    }
}
