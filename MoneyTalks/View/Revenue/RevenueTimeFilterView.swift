//
//  RevenueTimeFilterView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 16.12.26.
//

import SwiftData
import SwiftUI

/// Filter bar segment for the booking date range (From / To).
struct RevenueTimeFilterView: View {

    @Binding var filter: RevenueFilter

    /// Shown in the pickers while no explicit start or end date is set.
    private static let unboundedStartDate = Date(timeIntervalSince1970: 0)
    private static let unboundedEndDate = Date(timeIntervalSince1970: 4_102_444_800) // 2100-01-01

    var body: some View {
        HStack(spacing: 0) {
            // Date range pickers
            HStack(spacing: 6) {
                DatePicker("From", selection: startDateBinding, displayedComponents: .date)
                    .foregroundStyle(.secondary)
                clearButton("Remove start date") {
                    filter.startDate = nil
                }
            }

            Spacer().frame(width: 16)

            HStack(spacing: 6) {
                DatePicker("To", selection: endDateBinding, displayedComponents: .date)
                    .foregroundStyle(.secondary)
                clearButton("Remove end date") {
                    filter.endDate = nil
                }
            }

            Divider()
                .frame(height: 20)
                .padding(.horizontal, 16)

            // Quick-select buttons
            HStack(spacing: 8) {
                periodButton("All", help: "Remove the date filter and show all dates") {
                    filter.startDate = nil
                    filter.endDate = nil
                }
                periodButton("This Month", help: "Set date range to the current calendar month") {
                    applyThisMonth()
                }
                periodButton("Last 3 Months", help: "Set date range to the last 3 full months") {
                    applyLastMonths(3)
                }
                periodButton("Last 6 Months", help: "Set date range to the last 6 full months") {
                    applyLastMonths(6)
                }
            }

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    // MARK: - Quick-select actions

    private func applyThisMonth() {
        let calendar = Calendar.current
        let now = Date()
        let components = calendar.dateComponents([.year, .month], from: now)
        guard let firstDay = calendar.date(from: components),
              let firstDayNextMonth = calendar.date(byAdding: .month, value: 1, to: firstDay),
              let lastDay = calendar.date(byAdding: .day, value: -1, to: firstDayNextMonth)
        else { return }
        filter.startDate = firstDay
        filter.endDate = lastDay
    }

    private func applyLastMonths(_ count: Int) {
        let calendar = Calendar.current
        let now = Date()
        // Start: first day of the month that is `count` months ago.
        let currentMonthStart = calendar.dateComponents([.year, .month], from: now)
        guard let thisMonthFirst = calendar.date(from: currentMonthStart),
              let startMonthFirst = calendar.date(byAdding: .month, value: -count, to: thisMonthFirst),
              // End: last day of the current month.
              let nextMonthFirst = calendar.date(byAdding: .month, value: 1, to: thisMonthFirst),
              let lastDay = calendar.date(byAdding: .day, value: -1, to: nextMonthFirst)
        else { return }
        filter.startDate = startMonthFirst
        filter.endDate = lastDay
    }

    // MARK: - Bindings & helpers

    private var startDateBinding: Binding<Date> {
        Binding(
            get: { filter.startDate ?? Self.unboundedStartDate },
            set: { filter.startDate = $0 })
    }

    private var endDateBinding: Binding<Date> {
        Binding(
            get: { filter.endDate ?? Self.unboundedEndDate },
            set: { filter.endDate = $0 })
    }

    private func clearButton(_ help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "xmark.circle.fill")
        }
        .buttonStyle(.borderless)
        .foregroundStyle(.secondary)
        .help(help)
    }

    private func periodButton(_ title: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.callout)
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .background(.quaternary, in: Capsule())
        }
        .buttonStyle(.borderless)
        .help(help)
    }
}

#Preview {
    RevenueTimeFilterView(filter: .constant(RevenueFilter()))
}
