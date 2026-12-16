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
            .padding(.vertical, 2)
    }
}
