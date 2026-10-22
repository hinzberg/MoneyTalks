//
//  SchemaMigrationTests.swift
//  MoneyTalksTests
//
//  Created by Holger Hinzberg on 22.10.26.
//

import Foundation
import SwiftData
import Testing
@testable import MoneyTalks

/// The rules were added to the model schema. The store of an existing
/// installation has to survive that change, without losing any data.
@MainActor
struct SchemaMigrationTests {

    @Test func storeOfAnOlderVersionKeepsItsDataWhenRulesAreAdded() throws {
        let storeURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("\(UUID().uuidString).store")

        // The store as it was created before the rules existed.
        let oldContainer = try ModelContainer(
            for: Revenue.self, Wallet.self,
            configurations: ModelConfiguration(url: storeURL))
        let oldContext = oldContainer.mainContext
        let wallet = Wallet(name: "Girokonto", imageName: "banknote.fill", isIncomming: true)
        oldContext.insert(wallet)
        oldContext.insert(Revenue(accountNumber: "DE12345678901234567890",
                                  bookingDate: Date(timeIntervalSince1970: 1_760_000_000),
                                  valueDate: Date(timeIntervalSince1970: 1_760_000_000),
                                  bookingText: "FOLGELASTSCHRIFT",
                                  purpose: "Miete",
                                  creditorIdentifier: nil,
                                  mandateReference: nil,
                                  endToEndReference: "E2E-1",
                                  collectorReference: nil,
                                  originalDirectDebitAmount: nil,
                                  directDebitReturnCosts: nil,
                                  beneficiaryOrPayer: "Vermieter GmbH",
                                  iban: "DE02120300000000202051",
                                  bic: "BYLADEM1001",
                                  amount: -1000,
                                  currency: "EUR",
                                  info: "Umsatz gebucht",
                                  category: nil))
        try oldContext.save()

        // The store with the rules.
        let newContainer = try ModelContainer(
            for: Revenue.self, Wallet.self, Rule.self,
            configurations: ModelConfiguration(url: storeURL))
        let newContext = newContainer.mainContext

        #expect(try newContext.fetch(FetchDescriptor<Revenue>()).count == 1)
        #expect(try newContext.fetch(FetchDescriptor<Wallet>()).count == 1)
        #expect(try newContext.fetch(FetchDescriptor<Rule>()).isEmpty)
    }
}
