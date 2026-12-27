//
//  RevenueSummaryBar.swift
//  MoneyTalks
//

import SwiftUI

/// A fixed bottom bar that shows one or more labelled currency amounts.
/// Used by RevenueView (single total) and AnalyseDetailView (Spent / Received / Net).
struct RevenueSummaryBar: View {

    struct Cell {
        let label: String
        let value: Decimal
        let color: Color
    }

    let cells: [Cell]
    let currencyCode: String

    var body: some View {
        HStack(spacing: 0) {
            ForEach(cells.indices, id: \.self) { index in
                summaryCell(cells[index])
                if index < cells.count - 1 {
                    Divider().frame(height: 28)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .background(.bar)
        .overlay(alignment: .top) { Divider() }
    }

    private func summaryCell(_ cell: Cell) -> some View {
        VStack(spacing: 1) {
            Text(cell.label)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
            Text(cell.value, format: .currency(code: currencyCode))
                .font(.system(size: 13, weight: .semibold, design: .rounded).monospacedDigit())
                .foregroundStyle(cell.color)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
    }
}

#Preview {
    RevenueSummaryBar(
        cells: [
            .init(label: "Spent",    value: -1340.00, color: .red),
            .init(label: "Received", value:  3200.00, color: .green),
            .init(label: "Net",      value:  1860.00, color: .green)
        ],
        currencyCode: "EUR"
    )
}
