//
//  MoneyTalksApp.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 25.09.26.
//

import SwiftData
import SwiftUI

@main
struct MoneyTalksApp: App {

    @State private var repository: RevenueRepository
    @State private var walletRepository: WalletRepository
    @State private var ruleRepository: RuleRepository
    @State private var importCoordinator = CSVImportCoordinator()
    @State private var backupCoordinator = BackupCoordinator()

    private let modelContainer: ModelContainer
    private let modelContext: ModelContext

    init() {
        let container = Self.makeModelContainer()
        let context = ModelContext(container)
        modelContainer = container
        modelContext = context
        _repository = State(initialValue: RevenueRepository(modelContext: context))
        _walletRepository = State(initialValue: WalletRepository(modelContext: context))
        _ruleRepository = State(initialValue: RuleRepository(modelContext: context))
    }

    var body: some Scene {
        WindowGroup {
            NavigationManagerView()
                .modelContainer(modelContainer)
                .modelContext(modelContext)
                .environment(repository)
                .environment(walletRepository)
                .environment(ruleRepository)
                .environment(importCoordinator)
                .environment(backupCoordinator)
        }
        .commands {
            CommandGroup(after: .newItem) {
                Button("Import CSV…") {
                    importCoordinator.isImportingCSV = true
                }
                .keyboardShortcut("i", modifiers: [.command, .shift])
                Button("Export Backup…") {
                    backupCoordinator.prepareExport(walletRepository: walletRepository,
                                                    revenueRepository: repository,
                                                    ruleRepository: ruleRepository)
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])
                .disabled(repository.revenues.isEmpty && walletRepository.wallets.isEmpty)
                Button("Import Backup…") {
                    backupCoordinator.isImporting = true
                }
                .keyboardShortcut("b", modifiers: [.command, .shift])
            }
        }
    }

    /// Bump this whenever the model schema changes incompatibly. The on-disk
    /// store is then deleted once, so the user starts fresh and re-imports
    /// the CSV data or restores a .moneytalks backup.
    private static let schemaVersion = 2

    private static func makeModelContainer() -> ModelContainer {
        resetStoreIfSchemaChanged()
        do {
            return try ModelContainer(for: Revenue.self, Wallet.self, Rule.self)
        } catch {
            return try! ModelContainer(for: Revenue.self, Wallet.self, Rule.self,
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        }
    }

    private static func resetStoreIfSchemaChanged() {
        let defaults = UserDefaults.standard
        guard defaults.integer(forKey: "schemaVersion") != schemaVersion else { return }
        if let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first,
           let files = try? FileManager.default.contentsOfDirectory(at: support, includingPropertiesForKeys: nil) {
            for file in files
            where file.lastPathComponent.hasSuffix(".store")
                || file.lastPathComponent.hasSuffix(".store-wal")
                || file.lastPathComponent.hasSuffix(".store-shm") {
                try? FileManager.default.removeItem(at: file)
            }
        }
        defaults.set(schemaVersion, forKey: "schemaVersion")
    }
}