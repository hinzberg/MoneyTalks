//  Wallet.swift
//  MoneyTalks
//  Created by Holger Hinzberg on 25.09.26.

import SwiftUI
import SwiftData

@Model
final class Wallet: Hashable {

    @Attribute(.unique) var id: UUID

    var name: String
    var imageName: String
    var colorHex: String
    var isIncomming : Bool

    /// All revenues assigned to this wallet. Deleting the wallet unassigns
    /// them (delete rule .nullify on Revenue.wallet).
    @Relationship(inverse: \Revenue.wallet)
    var revenues: [Revenue] = []

    /// All rules that assign this wallet to revenues. Deleting the wallet
    /// unassigns them (delete rule .nullify on Rule.wallet).
    @Relationship(inverse: \Rule.wallet)
    var rules: [Rule] = []

    var color: Color {
        get { Color(hex: colorHex) ?? .red }
        set { colorHex = newValue.toHex() ?? "#FF0000" }
    }

    init(id: UUID = UUID(), name: String, imageName: String, isIncomming: Bool, color : Color = Color.red) {
        self.id = id
        self.name = name
        self.imageName = imageName
        self.colorHex = color.toHex() ?? "#FF0000"
        self.isIncomming = isIncomming
    }

    static func == (lhs: Wallet, rhs: Wallet) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}



