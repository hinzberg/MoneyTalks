//
//  RuleRowView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 22.10.26.
//

import SwiftUI

public struct RuleRowView: View {

    let rule: Rule

    public var body: some View {
        HStack(spacing: 12) {
            if let wallet = rule.wallet {
                WalletPillView(wallet: wallet)
            } else {
                Text("No Wallet")
                    .font(.caption)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.secondary.opacity(0.15), in: Capsule())
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(rule.beneficiaryOrPayer.isEmpty ? "(no name)" : rule.beneficiaryOrPayer)
                    .titleStyle()
                HStack(spacing: 4) {
                    if !rule.bic.isEmpty {
                        Text(rule.bic)
                            .subTitleStyle()
                    }
                    if !rule.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        if !rule.bic.isEmpty {
                            Text("·")
                                .subTitleStyle()
                        }
                        Text(rule.note)
                            .subTitleStyle()
                    }
                }
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 12)
        }
        .padding(EdgeInsets(top: 2, leading: 1, bottom: 2, trailing: 1))
    }
}
