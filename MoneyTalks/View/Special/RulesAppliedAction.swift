//
//  RulesAppliedAction.swift
//  MoneyTalks
//

import SwiftUI

/// Environment key that carries a callback invoked whenever rules are applied
/// automatically after saving a rule. InboxView injects the closure so it can
/// show its "Rules Applied" alert regardless of which child view triggered the save.
private struct RulesAppliedActionKey: EnvironmentKey {
    static let defaultValue: ((Int) -> Void)? = nil
}

extension EnvironmentValues {
    var onRulesApplied: ((Int) -> Void)? {
        get { self[RulesAppliedActionKey.self] }
        set { self[RulesAppliedActionKey.self] = newValue }
    }
}
