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
/// A rule matches a revenue when the BIC of the counterparty matches
/// completely or when the beneficiary/payer of the revenue contains the
/// beneficiary/payer of the rule.
@Model
final class Rule: Hashable {

    @Attribute(.unique) var id: UUID

    /// Part of the beneficiary/payer name of the revenue that has to be
    /// contained, e.g. "Telekom". An empty value never matches.
    var beneficiaryOrPayer: String

    /// Complete BIC of the counterparty, e.g. "BYLADEM1001". An empty value
    /// never matches.
    var bic: String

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
         bic: String = "",
         note: String = "",
         wallet: Wallet? = nil,
         createdAt: Date = Date()) {
        self.id = id
        self.beneficiaryOrPayer = beneficiaryOrPayer
        self.bic = bic
        self.note = note
        self.wallet = wallet
        // Full seconds only, so the date survives a backup round trip.
        self.createdAt = Date(timeIntervalSince1970: createdAt.timeIntervalSince1970.rounded(.down))
    }

    /// True if the revenue matches the criteria of the rule.
    func matches(_ revenue: Revenue) -> Bool {
        if matchesBIC(revenue) { return true }
        return matchesBeneficiaryOrPayer(revenue)
    }

    static func == (lhs: Rule, rhs: Rule) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    /// The BIC has to match completely. An empty BIC of the rule never
    /// matches, otherwise the rule would match every revenue.
    private func matchesBIC(_ revenue: Revenue) -> Bool {
        let ruleBIC = bic.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !ruleBIC.isEmpty else { return false }
        let revenueBIC = revenue.bic.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return revenueBIC == ruleBIC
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
