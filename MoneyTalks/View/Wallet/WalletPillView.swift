//
//  WalletPillView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 18.10.26.
//

import SwiftUI

struct WalletPillView: View {

    let wallet: Wallet

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: wallet.imageName)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(wallet.color)
            Text(wallet.name)
                .subTitleStyle()
                .foregroundStyle(.primary)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 2)
        .background(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .fill(wallet.color.opacity(0.15))
                .overlay {
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .stroke(wallet.color.opacity(0.5), lineWidth: 1)
                }
        )
    }
}

#Preview {
    let wallet = Wallet(name: "Groceries", imageName: "cart.fill", isIncomming: false, color: .blue)
    return WalletPillView(wallet: wallet)
        .padding()
}
