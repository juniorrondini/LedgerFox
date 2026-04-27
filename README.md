# LedgerFox

![LedgerFox banner](assets/banner.png)

**LedgerFox** is a retro desktop financial manager built with **Visual FoxPro**. It is designed as a polished portfolio project for legacy desktop engineering: DBF data modeling, reusable PRG modules, source-driven forms, validation workflows, printable reports, backup/restore tools, and a clean Windows 98 / Windows XP business-app aesthetic.

The goal is not nostalgia alone. LedgerFox shows how a practical database-driven desktop application can be organized with modern repository discipline while preserving the character of classic FoxPro software.

![LedgerFox logo](assets/logo.png)

## Features

- Local demo authentication with admin/user roles and remembered username
- Dashboard with current balance, receivables, payables, monthly income, monthly expenses, and recent transactions
- Customer CRUD with search, edit/delete confirmation, notes, tax ID, and printable list
- Transaction CRUD with income/expense types, category, amount validation, due dates, paid status, customer links, month/type filters, and mark-as-paid workflow
- Category maintenance for income and expense classification
- Reports module with preview/print flows for cash flow, monthly summary, receivables, payables, customer statements, and expenses by category
- Backup, restore, and CSV export tools for DBF data
- Settings screen for company name, currency symbol, theme color, auto-backup preference, login requirement, and report footer
- DBF schema bootstrap with seed demo data
- Branded assets, favicon, README banner, and UI screenshots

## Screenshots

| Login | Dashboard |
|---|---|
| ![Login screen](screenshots/login.png) | ![Dashboard](screenshots/dashboard.png) |

| Customers | Transactions |
|---|---|
| ![Customers grid](screenshots/customers.png) | ![Transactions form](screenshots/transactions.png) |

| Reports |
|---|
| ![Reports page](screenshots/reports.png) |

## Tech Stack

- Visual FoxPro 9 style source code
- DBF/CDX/FPT local data files
- PRG-defined forms and application services
- Source-driven report preview and printer output
- PowerShell + System.Drawing for deterministic portfolio assets
- GitHub-ready documentation and repository organization

## Folder Structure

```text
LedgerFox/
|-- src/
|   |-- main.prg
|   `-- ledgerfox_app.prg
|-- forms/
|   |-- login.prg
|   |-- shell.prg
|   |-- dashboard.prg
|   |-- customers.prg
|   |-- transactions.prg
|   |-- categories.prg
|   |-- reports.prg
|   |-- backup.prg
|   `-- settings.prg
|-- reports/
|   `-- ledgerfox_reports.prg
|-- database/
|   |-- schema.prg
|   |-- data/
|   |-- backups/
|   `-- seed/
|-- assets/
|   |-- logo.png
|   |-- favicon.ico
|   `-- banner.png
|-- screenshots/
|-- docs/
|-- tools/
|   `-- generate_assets.ps1
|-- README.md
|-- LICENSE
`-- .gitignore
```

## How To Run

Requirements:

- Visual FoxPro 9.0 SP2 or a compatible Visual FoxPro runtime/development environment
- Windows desktop environment

Run from the Visual FoxPro command window:

```foxpro
CD E:\LedgerFox
DO src\main.prg
```

On first run, `database/schema.prg` creates the local DBF tables under `database/data` and seeds demo data.

Demo accounts:

| Username | Password | Role |
|---|---|---|
| `admin` | `admin` | admin |
| `demo` | `demo` | user |

Runtime DBF/CDX/FPT files are intentionally ignored by Git. The schema script is the source of truth, and local data can be regenerated.

## Why Visual FoxPro In 2026

Visual FoxPro still matters in 2026 because many businesses continue to depend on reliable desktop systems built around local data, fast forms, and DBF workflows. Maintaining or modernizing those systems requires a different skill set than greenfield web development: understanding indexed local tables, procedural and object-oriented FoxPro code, data-bound forms, reporting constraints, and safe file-based operations.

LedgerFox demonstrates that legacy technology can still be presented with strong engineering standards: readable source modules, reproducible setup, explicit data schema, practical validation, documentation, branding, and version control hygiene.

## Architecture Notes

- The entry point is `src/main.prg`.
- `LedgerFoxApp` centralizes paths, settings, login validation, ID creation, formatting, and logging.
- `database/schema.prg` creates all DBF tables and indexes.
- Forms are defined in PRG files to keep the portfolio readable without relying on binary SCX files.
- Reports are source-driven previews in `reports/ledgerfox_reports.prg`; they can print directly from the preview form.
- `tools/generate_assets.ps1` regenerates all PNG/ICO branding assets and screenshot mockups.

More detail is available in:

- [Architecture](docs/architecture.md)
- [Database Schema](docs/database-schema.md)
- [Reporting Notes](docs/reporting.md)

## Roadmap

- Add optional native FRX report layouts for teams that prefer the Visual FoxPro Report Designer
- Add richer audit log filtering and export
- Add account-ledger reconciliation workflow
- Add aging buckets for receivables and payables
- Add optional password hashing through an external COM/.NET helper for production scenarios
- Add automated smoke-test scripts for table bootstrap verification

## Author

Built by [Junior Rondini](https://github.com/juniorrondini).

## License

LedgerFox is released under the MIT License. See [LICENSE](LICENSE).

