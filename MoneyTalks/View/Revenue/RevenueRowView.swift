//
//  RevenueRowView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 25.09.26.
//

import SwiftUI

public struct RevenueRowView: View {

    let revenue: Revenue
    @Environment(RuleRepository.self) private var ruleRepository
    @Environment(WalletRepository.self) private var walletRepository
    @Environment(RevenueRepository.self) private var revenueRepository

    @State private var isShowingRuleEditor = false
    @Environment(\.onRulesApplied) private var onRulesApplied

    public var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(revenue.beneficiaryOrPayer.isEmpty ? revenue.purpose : revenue.beneficiaryOrPayer)
                    .titleStyle()
                    .truncationMode(.tail)

                if !revenue.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    Text(revenue.note)
                        .subTitleStyle()
                        .truncationMode(.tail)
                }

                HStack(spacing: 4) {
                    Text(revenue.bookingDate, format: .dateTime.day().month(.twoDigits).year())
                        .subTitleStyle()
                    Text("·")
                        .subTitleStyle()
                    Text(revenue.bookingText)
                        .subTitleStyle()
                        .truncationMode(.tail)
                }
            }

            Spacer(minLength: 12)

            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: revenue.amount < 0 ? "arrow.down" : "arrow.up")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(revenue.amount < 0 ? Color.red : Color.green)
                    Text(revenue.amount, format: .currency(code: revenue.currency))
                        .font(.system(size: 14, weight: .semibold, design: .rounded).monospacedDigit())
                        .foregroundStyle(revenue.amount < 0 ? Color.red : Color.green)
                }
                if let wallet = revenue.wallet {
                    WalletPillView(wallet: wallet)
                }
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 2)
        .contextMenu {
            Button("Add Rule…") {
                isShowingRuleEditor = true
            }
        }
        .sheet(isPresented: $isShowingRuleEditor) {
            RuleEditorView(revenue: revenue, onRulesApplied: onRulesApplied)
        }
    }
}
