//
//  WalletEditorView.swift
//  MoneyTalks
//
//  Created by Holger Hinzberg on 05.10.26.
//

import SwiftUI
import SwiftData

struct WalletEditorView: View {

    private static let imageOptions: [(name: String, symbol: String)] = [
        ("Wallet",     "wallet.bifold"),
        ("Card",       "creditcard.fill"),
        ("Cash",       "banknote.fill"),
        ("Home",       "house.fill"),
        ("Car",        "car.fill"),
        ("Travel",     "airplane"),
        ("Shopping",   "cart.fill"),
        ("Gift",       "gift.fill")
    ]

    private let editingWallet: Wallet?
    private let onSave: (Wallet) -> Void

    @Environment(\.dismiss) private var dismiss

    @State private var name: String
    @State private var imageName: String
    @State private var color: Color
    @State private var isIncomming: Bool

    /// Creates a view that adds a new wallet.
    init(onSave: @escaping (Wallet) -> Void) {
        editingWallet = nil
        self.onSave = onSave
        _name = State(initialValue: "")
        _imageName = State(initialValue: Self.imageOptions[0].symbol)
        _color = State(initialValue: .blue)
        _isIncomming = State(initialValue: false)
    }

    /// Creates a view that edits an existing wallet. Cancel keeps the stored wallet unchanged.
    init(editing wallet: Wallet, onSave: @escaping (Wallet) -> Void) {
        editingWallet = wallet
        self.onSave = onSave
        _name = State(initialValue: wallet.name)
        _imageName = State(initialValue: wallet.imageName)
        _color = State(initialValue: wallet.color)
        _isIncomming = State(initialValue: wallet.isIncomming)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)

                Section("Symbol") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 4), spacing: 12) {
                        ForEach(Self.imageOptions, id: \.symbol) { option in
                            Button {
                                imageName = option.symbol
                            } label: {
                                VStack(spacing: 4) {
                                    Image(systemName: option.symbol)
                                        .font(.system(size: 20))
                                        .foregroundStyle(imageName == option.symbol ? .white : color)
                                        .frame(width: 44, height: 44)
                                        .background(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .fill(imageName == option.symbol ? color : color.opacity(0.12))
                                        )
                                    Text(option.name)
                                        .font(.system(size: 10, weight: .medium, design: .rounded))
                                        .foregroundStyle(imageName == option.symbol ? .primary : .secondary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }

                ColorPicker("Color", selection: $color, supportsOpacity: false)
                Toggle("Incoming", isOn: $isIncomming)
            }
            .formStyle(.grouped)
            .navigationTitle(editingWallet == nil ? "Add Wallet" : "Edit Wallet")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(editingWallet == nil ? "Add" : "Save") {
                        save()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .frame(width: 360, height: 400)
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let editedWallet = Wallet(id: editingWallet?.id ?? UUID(),
                                  name: trimmedName,
                                  imageName: imageName,
                                  isIncomming: isIncomming,
                                  color: color)
        onSave(editedWallet)
        dismiss()
    }
}

#Preview("Add") {
    WalletEditorView { _ in }
}

#Preview("Edit") {
    WalletEditorView(editing: Wallet(name: "Girokonto",
                                     imageName: "banknote.fill",
                                     isIncomming: true,
                                     color: .blue)) { _ in }
}
