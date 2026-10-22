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

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(revenue.beneficiaryOrPayer.isEmpty ? revenue.purpose : revenue.beneficiaryOrPayer)
                        .titleStyle()
                    if !revenue.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(" - ")
                            .titleStyle()
                        Text(revenue.note)
                            .titleStyle()
                    }
                }
                HStack(spacing: 4) {
                    Text(revenue.bookingDate, format: .dateTime.day().month(.twoDigits).year())
                        .subTitleStyle()
                    Text("·")
                        .subTitleStyle()
                    Text(revenue.bookingText)
                        .subTitleStyle()
                }
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 12)
            VStack(alignment: .trailing, spacing: 4) {
                Text(revenue.amount, format: .currency(code: revenue.currency))
                    .foregroundStyle(revenue.amount < 0 ? .red : .green)
                    .titleStyle()
                if let wallet = revenue.wallet {
                    WalletPillView(wallet: wallet)
                }
            }
        }
        .padding(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
        .contextMenu {
            Button("Add Rule…") {
                isShowingRuleEditor = true
            }
        }
        .sheet(isPresented: $isShowingRuleEditor) {
            RuleEditorView(revenue: revenue)
        }
    }
}


