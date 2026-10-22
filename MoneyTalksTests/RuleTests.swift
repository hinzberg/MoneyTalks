//
//  RuleTests.swift
//  MoneyTalksTests
//
//  Created by Holger Hinzberg on 22.10.26.
//

import Foundation
import SwiftData
import SwiftUI
import Testing
@testable import MoneyTalks

@MainActor
struct RuleTests {

    private let container: ModelContainer
    private let revenueRepository: RevenueRepository
    private let walletRepository: WalletRepository
    private let ruleRepository: RuleRepository

    init() throws {
        container = try ModelContainer(
            for: Revenue.self, Wallet.self, Rule.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        revenueRepository = RevenueRepository(modelContext: container.mainContext)
        walletRepository = WalletRepository(modelContext: container.mainContext)
        ruleRepository = RuleRepository(modelContext: container.mainContext)
    }

    // MARK: - Matching

    @Test func ruleMatchesRevenueWithTheSameBIC() throws {
        let rule = Rule(bic: "BYLADEM1001")
        let revenue = makeRevenue(bic: "BYLADEM1001")

        #expect(rule.matches(revenue))
    }

    @Test func ruleMatchesRevenueWithTheSameBICIgnoringCaseAndSpaces() throws {
        let rule = Rule(bic: "byladem1001")
        let revenue = makeRevenue(bic: "BYLADEM1001 ")

        #expect(rule.matches(revenue))
    }

    @Test func ruleDoesNotMatchRevenueWithADifferentBIC() throws {
        let rule = Rule(bic: "BYLADEM1001")
        let revenue = makeRevenue(bic: "COBADEFFXXX")

        #expect(!rule.matches(revenue))
    }

    @Test func ruleMatchesRevenueWhoseBeneficiaryContainsTheNameOfTheRule() throws {
        let rule = Rule(beneficiaryOrPayer: "Telekom")
        let revenue = makeRevenue(beneficiaryOrPayer: "Telekom Deutschland GmbH")

        #expect(rule.matches(revenue))
    }

    @Test func ruleMatchesRevenueWhoseBeneficiaryContainsTheNameOfTheRuleIgnoringCase() throws {
        let rule = Rule(beneficiaryOrPayer: "telekom")
        let revenue = makeRevenue(beneficiaryOrPayer: "TELEKOM Deutschland GmbH")

        #expect(rule.matches(revenue))
    }

    @Test func ruleDoesNotMatchRevenueWithADifferentBeneficiary() throws {
        let rule = Rule(beneficiaryOrPayer: "Telekom")
        let revenue = makeRevenue(beneficiaryOrPayer: "Stadtwerke München")

        #expect(!rule.matches(revenue))
    }

    @Test func ruleWithoutCriteriaDoesNotMatchAnyRevenue() throws {
        let rule = Rule()
        let revenue = makeRevenue()

        #expect(!rule.matches(revenue))
    }

    // MARK: - Applying Rules

    @Test func applyingRuleAssignsWalletAndNoteToRevenueWithoutWallet() throws {
        let wallet = makeWallet()
        walletRepository.add(wallet)
        let rule = Rule(beneficiaryOrPayer: "Telekom", note: "Internet", wallet: wallet)
        ruleRepository.add(rule)

        let revenue = makeRevenue(beneficiaryOrPayer: "Telekom Deutschland GmbH")
        revenueRepository.add(revenue)

        let assignedCount = ruleRepository.applyRules(to: [revenue], using: revenueRepository)

        #expect(assignedCount == 1)
        #expect(revenue.wallet?.id == wallet.id)
        #expect(revenue.note == "Internet")
    }

    @Test func applyingRuleKeepsANoteThatWasWrittenByHand() throws {
        let wallet = makeWallet()
        let rule = Rule(beneficiaryOrPayer: "Telekom", note: "Internet", wallet: wallet)
        ruleRepository.add(rule)

        let revenue = makeRevenue(beneficiaryOrPayer: "Telekom Deutschland GmbH")
        revenue.note = "Eigene Notiz"
        revenueRepository.add(revenue)

        ruleRepository.applyRules(to: [revenue], using: revenueRepository)

        #expect(revenue.wallet?.id == wallet.id)
        #expect(revenue.note == "Eigene Notiz")
    }

    @Test func applyingRuleDoesNotChangeRevenuesThatAlreadyHaveAWallet() throws {
        let wallet = makeWallet()
        let otherWallet = makeWallet(name: "Tagesgeld")
        let rule = Rule(beneficiaryOrPayer: "Telekom", wallet: otherWallet)
        ruleRepository.add(rule)

        let revenue = makeRevenue(beneficiaryOrPayer: "Telekom Deutschland GmbH")
        revenue.wallet = wallet
        revenueRepository.add(revenue)

        let assignedCount = ruleRepository.applyRules(to: [revenue], using: revenueRepository)

        #expect(assignedCount == 0)
        #expect(revenue.wallet?.id == wallet.id)
    }

    @Test func ruleWithoutWalletAssignsNothing() throws {
        let rule = Rule(beneficiaryOrPayer: "Telekom")
        ruleRepository.add(rule)

        let revenue = makeRevenue(beneficiaryOrPayer: "Telekom Deutschland GmbH")
        revenueRepository.add(revenue)

        let assignedCount = ruleRepository.applyRules(to: [revenue], using: revenueRepository)

        #expect(assignedCount == 0)
        #expect(revenue.wallet == nil)
    }

    @Test func theFirstMatchingRuleWins() throws {
        let firstWallet = makeWallet(name: "Erste Wallet")
        let secondWallet = makeWallet(name: "Zweite Wallet")
        ruleRepository.add(Rule(beneficiaryOrPayer: "Telekom", wallet: firstWallet,
                                 createdAt: Date(timeIntervalSince1970: 1)))
        ruleRepository.add(Rule(beneficiaryOrPayer: "Telekom", wallet: secondWallet,
                                 createdAt: Date(timeIntervalSince1970: 2)))

        let revenue = makeRevenue(beneficiaryOrPayer: "Telekom Deutschland GmbH")
        revenueRepository.add(revenue)

        ruleRepository.applyRules(to: [revenue], using: revenueRepository)

        #expect(revenue.wallet?.id == firstWallet.id)
    }

    // MARK: - Repository

    @Test func addStoresRuleAndSaves() throws {
        let wallet = makeWallet()
        let rule = Rule(beneficiaryOrPayer: "Telekom", bic: "BYLADEM1001", note: "Internet", wallet: wallet)

        #expect(ruleRepository.add(rule))
        #expect(ruleRepository.rules.count == 1)
        #expect(ruleRepository.rules.first?.id == rule.id)
        #expect(ruleRepository.rules.first?.wallet?.id == wallet.id)
        #expect(ruleRepository.lastSaveErrorMessage == nil)
        #expect(container.mainContext.hasChanges == false)
    }

    @Test func addSkipsDuplicateRule() throws {
        let rule = Rule(beneficiaryOrPayer: "Telekom")

        #expect(ruleRepository.add(rule))
        #expect(!ruleRepository.add(rule))
        #expect(ruleRepository.rules.count == 1)
    }

    @Test func updateCopiesTheValuesOntoTheStoredRule() throws {
        let rule = Rule(beneficiaryOrPayer: "Telekom")
        ruleRepository.add(rule)

        var changed = Rule(id: rule.id, beneficiaryOrPayer: "Stadtwerke", bic: "COBADEFFXXX")
        changed.wallet = makeWallet(name: "Girokonto")
        #expect(ruleRepository.update(changed))

        let stored = try #require(ruleRepository.rules.first)
        #expect(stored.beneficiaryOrPayer == "Stadtwerke")
        #expect(stored.bic == "COBADEFFXXX")
        #expect(stored.wallet?.name == "Girokonto")
    }

    @Test func removeDeletesTheRule() throws {
        let rule = Rule(beneficiaryOrPayer: "Telekom")
        ruleRepository.add(rule)

        ruleRepository.remove(rule)

        #expect(ruleRepository.rules.isEmpty)
        #expect(container.mainContext.hasChanges == false)
    }

    @Test func deletingTheWalletKeepsTheRuleButUnassignsIt() throws {
        let wallet = makeWallet()
        walletRepository.add(wallet)
        let rule = Rule(beneficiaryOrPayer: "Telekom", wallet: wallet)
        ruleRepository.add(rule)

        walletRepository.remove(wallet)

        #expect(ruleRepository.rules.count == 1)
        #expect(ruleRepository.rules.first?.wallet == nil)
    }

    // MARK: - Helpers

    private func makeWallet(
        id: UUID = UUID(),
        name: String = "Girokonto",
        imageName: String = "banknote.fill",
        isIncomming: Bool = true,
        color: Color = .blue
    ) -> Wallet {
        Wallet(id: id, name: name, imageName: imageName, isIncomming: isIncomming, color: color)
    }

    private func makeRevenue(
        beneficiaryOrPayer: String = "Telekom Deutschland GmbH",
        bic: String = "BYLADEM1001"
    ) -> Revenue {
        var components = DateComponents()
        components.year = 2026
        components.month = 10
        components.day = 12
        let day = Calendar(identifier: .gregorian).date(from: components) ?? Date(timeIntervalSince1970: 0)

        return Revenue(
            accountNumber: "DE12345678901234567890",
            bookingDate: day,
            valueDate: day,
            bookingText: "FOLGELASTSCHRIFT",
            purpose: "Rechnung 4711",
            creditorIdentifier: nil,
            mandateReference: nil,
            endToEndReference: UUID().uuidString,
            collectorReference: nil,
            originalDirectDebitAmount: nil,
            directDebitReturnCosts: nil,
            beneficiaryOrPayer: beneficiaryOrPayer,
            iban: "DE02120300000000202051",
            bic: bic,
            amount: -49.90,
            currency: "EUR",
            info: "Umsatz gebucht",
            category: nil,
            note: "",
            walletConfirmed: false)
    }
}
