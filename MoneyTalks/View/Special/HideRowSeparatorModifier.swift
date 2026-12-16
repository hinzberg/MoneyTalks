//
//  HideRowSeparatorModifier.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 09.10.26.
//

import SwiftUI

extension View {
    func hideRowSeparator(
        insets: EdgeInsets = EdgeInsets(top: 0, leading: 16, bottom: 0, trailing: 16)
    ) -> some View {
        self
            .listRowInsets(EdgeInsets())
            .padding(insets)
    }
}
