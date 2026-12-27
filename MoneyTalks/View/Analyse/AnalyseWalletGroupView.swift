//
//  AnalyseWalletGroupView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 27.12.26.
//

import SwiftUI

/// An expandable row that represents one wallet group in the analysis.
/// Shows the wallet identity, the combined amount, and — when expanded —
/// the individual revenue items of that group.
struct AnalyseWalletGroupView: View {

    let wallet: Wallet
    let revenues: [Revenue]
    let currencyCode: String
    @Binding var selectedRevenueID: Revenue.ID?

    @State private var isExpanded = false

    private var total: Decimal {
        revenues.reduce(.zero) { $0 + $1.amount }
    }

    private var sortedRevenues: [Revenue] {
        revenues.sorted { abs($0.amount) > abs($1.amount) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header row
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    // Wallet icon
                    Image(systemName: wallet.imageName)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white)
                        .frame(width: 32, height: 32)
                        .background(wallet.color.opacity(0.85), in: Circle())

                    // Wallet name
                    Text(wallet.name)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(.primary)

                    Spacer()

                    // Revenue count badge
                    Text("\(revenues.count)")
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(wallet.color)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(wallet.color.opacity(0.12), in: Capsule())

                    // Combined amount
                    HStack(spacing: 4) {
                        Image(systemName: total < 0 ? "arrow.down" : "arrow.up")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(total < 0 ? Color.red : Color.green)
                        Text(total, format: .currency(code: currencyCode))
                            .font(.system(size: 14, weight: .semibold, design: .rounded).monospacedDigit())
                            .foregroundStyle(total < 0 ? Color.red : Color.green)
                    }
                    .frame(minWidth: 100, alignment: .trailing)

                    // Expand chevron
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        .animation(.easeInOut(duration: 0.2), value: isExpanded)
                }
                .padding(.vertical, 10)
                .padding(.horizontal, 16)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)

            // Expanded revenue list
            if isExpanded {
                Divider()
                    .padding(.leading, 60)

                VStack(spacing: 0) {
                    ForEach(sortedRevenues) { revenue in
                        AnalyseRevenueItemView(
                            revenue: revenue,
                            currencyCode: currencyCode,
                            selectedRevenueID: $selectedRevenueID
                        )
                        if revenue.id != sortedRevenues.last?.id {
                            Divider()
                                .padding(.leading, 60)
                        }
                    }
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(wallet.color.opacity(0.25), lineWidth: 1)
        }
    }
}
