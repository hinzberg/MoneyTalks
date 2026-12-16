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
                    .subTitleStyle()
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color.secondary.opacity(0.2))
                            .overlay {
                                RoundedRectangle(cornerRadius: 4, style: .continuous)
                                    .stroke(Color.secondary.opacity(0.4), lineWidth: 1)
                            }
                    )
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(rule.beneficiaryOrPayer.isEmpty ? "(no name)" : rule.beneficiaryOrPayer)
                    .titleStyle()
                    .truncationMode(.tail)

                if !rule.iban.isEmpty || !rule.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    HStack(spacing: 4) {
                        if !rule.iban.isEmpty {
                            Text(rule.iban)
                                .subTitleStyle()
                        }
                        if !rule.iban.isEmpty && !rule.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Text("·")
                                .subTitleStyle()
                        }
                        if !rule.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Text(rule.note)
                                .subTitleStyle()
                                .truncationMode(.tail)
                        }
                    }
                }
            }

            Spacer(minLength: 12)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 2)
    }
}
