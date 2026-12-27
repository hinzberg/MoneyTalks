//
//  AnalyseRevenueItemView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 27.12.26.
//

import SwiftUI

/// A single revenue line inside an expanded AnalyseWalletGroupView.
struct AnalyseRevenueItemView: View {

    let revenue: Revenue
    let currencyCode: String
    @Binding var selectedRevenueID: Revenue.ID?

    private var isSelected: Bool { selectedRevenueID == revenue.id }

    var body: some View {
        Button {
            selectedRevenueID = isSelected ? nil : revenue.id
        } label: {
            HStack(alignment: .center, spacing: 12) {
                // Indent to align with the group header text
                Spacer().frame(width: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(revenue.beneficiaryOrPayer.isEmpty ? revenue.purpose : revenue.beneficiaryOrPayer)
                        .font(.system(size: 13, weight: .regular, design: .rounded))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    HStack(spacing: 4) {
                        Text(revenue.bookingDate, format: .dateTime.day().month(.twoDigits).year())
                            .font(.system(size: 11, weight: .regular, design: .rounded))
                            .foregroundStyle(.secondary)
                        if !revenue.purpose.isEmpty && !revenue.beneficiaryOrPayer.isEmpty {
                            Text("·")
                                .font(.system(size: 11, weight: .regular, design: .rounded))
                                .foregroundStyle(.tertiary)
                            Text(revenue.purpose)
                                .font(.system(size: 11, weight: .regular, design: .rounded))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
                    }
                }

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: revenue.amount < 0 ? "arrow.down" : "arrow.up")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(revenue.amount < 0 ? Color.red : Color.green)
                    Text(revenue.amount, format: .currency(code: currencyCode))
                        .font(.system(size: 13, weight: .medium, design: .rounded).monospacedDigit())
                        .foregroundStyle(revenue.amount < 0 ? Color.red : Color.green)
                }
                .padding(.trailing, 16)
            }
            .padding(.vertical, 8)
            .padding(.leading, 16)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .background(isSelected ? Color.accentColor.opacity(0.1) : Color.clear)
    }
}
