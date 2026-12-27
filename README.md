# MoneyTalks

**MoneyTalks** is a macOS app for personal finance tracking. It imports bank statement exports from German banks (Sparkasse/DKB), lets you classify transactions into named **Wallets**, and helps you understand where your money goes through a built-in spending analysis.

---

## Features

### Import
- Drag or open one or more CSV files exported from your bank (*File ▸ Import CSV…*, ⌘⇧I).
- Duplicate transactions are silently skipped — re-importing the same file is always safe.
- Supports UTF-8 and ISO-Latin-1 encodings, European number formatting, and both `dd.MM.yy` and `dd.MM.yyyy` date formats.

### Wallets
- Create named category buckets with a colour and an icon (Wallet, Card, Cash, Home, Car, Travel, Shopping, Gift).
- Mark a wallet as **Incoming** (e.g. salary) or **Outgoing** (e.g. groceries). This drives the Spent / Received split in the analysis.

### Rules
- Create rules that automatically assign a wallet to matching transactions.
- A rule matches by **counterparty IBAN** (exact) or **beneficiary/payer name** (case-insensitive substring). Either criterion alone is sufficient.
- Rules run automatically after every import and after every save. The last matching rule wins, so you can override broad rules with more specific ones.
- Run rules manually from the Inbox toolbar ("Run Rules") or the Rules view. Remove all wallet assignments from inbox items with "Remove all Wallets".

### Inbox
- Shows all unconfirmed transactions.
- Filter by date range, wallet, or free text. Quick-select buttons set "This Month", "Last 3 Months", or "Last 6 Months".
- The status bar shows how many items have no wallet yet as an orange link — tap it to jump straight to the first unassigned transaction.
- The sidebar badge shows the total unconfirmed count at all times.
- Select a transaction to open the detail inspector on the right; assign a wallet and confirm it there, or add a note.
- Bulk-confirm all transactions that already have a wallet with the "Confirm Wallets" toolbar button.

### Revenue
- Shows all confirmed transactions with the same filter and inspector as the Inbox.
- The status bar shows the item count and the running total (coloured red or green).

### Analyse
- Select a time period with the date filter at the top (same quick-select buttons as the Inbox).
- Transactions are grouped by wallet and split into **Spent** (outgoing wallets) and **Received** (incoming wallets) sections.
- Each wallet group is an expandable card showing the total and individual transactions sorted by absolute amount.
- A summary bar at the bottom shows total Spent, total Received, and Net for the period.
- Tap any transaction to open the detail inspector — you can reassign wallets or add notes without switching views.

### Backup & Restore
- Export a `.moneytalks` backup (*File ▸ Export Backup…*, ⌘⇧E) containing all wallets, revenues, and rules as JSON.
- Import a backup (*File ▸ Import Backup…*, ⌘⇧B) to merge data — items already present are skipped, nothing is overwritten.

### Settings
- **Info** — shows the booking date of the most recent revenue.
- **Backup** — export and import buttons.
- **Maintenance** — delete all revenues or all wallets (each requires confirmation).

---

## Requirements

- macOS 14 or later
- Xcode 16 or later (to build from source)

---

## Project Structure

```
MoneyTalks/
├── MoneyTalksApp.swift
├── BackupCoordinator.swift
├── CSVImportCoordinator.swift
├── Model/
│   ├── Revenue.swift            Transaction entity
│   ├── Wallet.swift             Category bucket entity
│   ├── Rule.swift               Auto-classification rule entity
│   ├── RevenueRepository.swift
│   ├── WalletRepository.swift
│   ├── RuleRepository.swift
│   ├── RevenueFilter.swift
│   ├── RevenueCSVImporter.swift
│   ├── BackupDocument.swift
│   └── BackupCodec.swift
└── View/
    ├── Analyse/   AnalyseDetailView, AnalyseWalletGroupView, AnalyseRevenueItemView
    ├── Inbox/     InboxView
    ├── Revenue/   RevenueView, RevenueDetailView, RevenueRowView,
    │              RevenueTimeFilterView, RevenueSearchFilterView
    ├── Rules/     RulesView, RuleEditorView, RuleRowView
    ├── Wallet/    WalletsView, WalletEditorView, WalletRowView, WalletPillView
    ├── Settings/  SettingsView
    ├── Sidebar/   NavigationManagerView, NavigationSidebarRowView
    └── Special/   CustomDisclosureStyle, CustomFontStyles, RulesAppliedAction, …
```

---

## Data Model

| Entity | Key fields |
|---|---|
| `Revenue` | `bookingDate`, `amount`, `beneficiaryOrPayer`, `iban`, `wallet`, `walletConfirmed` |
| `Wallet` | `name`, `imageName`, `colorHex`, `isIncomming` |
| `Rule` | `beneficiaryOrPayer` (substring), `iban` (exact), `wallet`, `note` |

Revenue IDs are derived deterministically via SHA-256 so the same bank transaction always maps to the same record.

---

## Backup Format

Backups are UTF-8 JSON files (extension `.moneytalks`). The current schema version is **2**. Version 1 backups (no rules array) are imported gracefully.

---

## Licence

Private project — Holger Hinzberg.
