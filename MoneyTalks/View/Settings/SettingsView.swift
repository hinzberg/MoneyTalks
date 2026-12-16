//
//  SettingsView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 05.10.26.
//

import SwiftData
import SwiftUI

struct SettingsView: View {

    @Environment(RevenueRepository.self) private var revenueRepository
    @Environment(WalletRepository.self) private var walletRepository
    @Environment(RuleRepository.self) private var ruleRepository
    @Environment(BackupCoordinator.self) private var backupCoordinator

    @State private var isConfirmingDeleteRevenues = false
    @State private var isConfirmingDeleteWallets = false

    var body: some View {
        Form {
            Section {
                if let newest = revenueRepository.revenues.first {
                    LabeledContent("Newest Revenue") {
                        Text(newest.bookingDate, format: .dateTime.day().month(.wide).year())
                            .foregroundStyle(.secondary)
                    }
                } else {
                    LabeledContent("Newest Revenue") {
                        Text("No revenues yet")
                            .foregroundStyle(.tertiary)
                    }
                }
            } header: {
                Text("Info")
            }

            Section {
                Button {
                    backupCoordinator.prepareExport(walletRepository: walletRepository,
                                                    revenueRepository: revenueRepository,
                                                    ruleRepository: ruleRepository)
                } label: {
                    Label("Export Backup…", systemImage: "arrow.up.doc")
                }
                .disabled(revenueRepository.revenues.isEmpty && walletRepository.wallets.isEmpty && ruleRepository.rules.isEmpty)

                Button {
                    backupCoordinator.isImporting = true
                } label: {
                    Label("Import Backup…", systemImage: "arrow.down.doc")
                }
            } header: {
                Text("Backup")
            } footer: {
                Text("A backup contains all wallets, revenues and rules as a .moneytalks file. Importing merges the data; items that already exist are skipped.")
            }

            Section {
                Button(role: .destructive) {
                    isConfirmingDeleteRevenues = true
                } label: {
                    Label("Delete All Revenues", systemImage: "trash")
                }
                .disabled(revenueRepository.revenues.isEmpty)

                Button(role: .destructive) {
                    isConfirmingDeleteWallets = true
                } label: {
                    Label("Delete All Wallets", systemImage: "trash")
                }
                .disabled(walletRepository.wallets.isEmpty)
            } header: {
                Text("Maintenance")
            } footer: {
                Text("Deleted items cannot be recovered.")
            }
        }
        .formStyle(.grouped)
        .frame(minWidth: 480, minHeight: 280)
        .alert("Delete All Revenues?", isPresented: $isConfirmingDeleteRevenues) {
            Button("Delete", role: .destructive) {
                revenueRepository.removeAll()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently deletes all \(revenueRepository.revenues.count) revenues. Wallets are not affected.")
        }
        .alert("Delete All Wallets?", isPresented: $isConfirmingDeleteWallets) {
            Button("Delete", role: .destructive) {
                walletRepository.removeAll()
                revenueRepository.clearOrphanedConfirmations()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This permanently deletes all \(walletRepository.wallets.count) wallets. Revenues assigned to them return to the Inbox.")
        }
    }
}

#Preview {
    let container = try! ModelContainer(for: Revenue.self, Wallet.self, Rule.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    return SettingsView()
        .environment(RevenueRepository(modelContext: container.mainContext))
        .environment(WalletRepository(modelContext: container.mainContext))
        .environment(RuleRepository(modelContext: container.mainContext))
        .environment(BackupCoordinator())
}
