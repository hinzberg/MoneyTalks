//  NavigationSidebarRowView.swift
//  MoneyTalks
//  Created by Holger Hinzberg on 05.10.26.

import SwiftUI

struct SidebarRowView: View {
    let text: String
    let systemImage: String
    let count: Int?

    var body: some View {
        Label(text, systemImage: systemImage)
            .badge(badgeCount)
            .padding(.vertical, 2)
    }

    /// Returns the count as a Text badge when it is > 0, nil otherwise so
    /// no badge is shown for zero or absent counts.
    private var badgeCount: Text? {
        guard let count, count > 0 else { return nil }
        return Text("\(count)")
    }
}
