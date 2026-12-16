//  WalletRowView.swift
//  MoneyTalks
//  Created by Holger Hinzberg on 06.10.26.

import SwiftUI

public struct WalletRowView: View {

    let wallet: Wallet

    public var body: some View {
        HStack(spacing: 12) {
            Image(systemName: wallet.imageName)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(wallet.color.opacity(0.85), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(wallet.name)
                    .titleStyle()
                Text(wallet.isIncomming ? "Incoming" : "Outgoing")
                    .subTitleStyle()
            }

            Spacer(minLength: 12)
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 2)
    }
}
