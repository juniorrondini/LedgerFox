# LedgerFox Architecture

LedgerFox is intentionally source-first. Classic Visual FoxPro projects often hide important behavior in binary form/report files, which is practical inside the IDE but less useful for a public portfolio. This repository keeps the core application in readable `.prg` files so reviewers can inspect structure, workflows, validation, and DBF usage directly.

## Runtime Flow

1. `src/main.prg` configures the Visual FoxPro session.
2. `LedgerFoxApp.Bootstrap()` resolves repository paths, creates runtime folders, runs the schema bootstrap, opens shared tables, and loads settings.
3. `LedgerFoxLoginForm` authenticates local demo users unless login is disabled in settings.
4. `LedgerFoxShellForm` provides the desktop navigation frame.
5. Individual module forms open as source-defined VFP forms.

## Application Service

`src/ledgerfox_app.prg` centralizes cross-cutting behavior:

- Data path and backup path resolution
- Shared table opening
- Settings read/write
- Demo credential validation
- Role checks for admin-only actions
- ID generation
- Currency formatting
- Activity logging

Keeping this behavior out of individual forms reduces repeated code and keeps form modules focused on their workflows.

## Forms

The `forms/` folder contains the main user-facing modules:

- `login.prg` handles username/password login and remembered user state.
- `shell.prg` provides navigation and application lifetime control.
- `dashboard.prg` calculates operational totals from transactions.
- `customers.prg` implements customer CRUD, search, delete confirmation, and print-list handoff.
- `transactions.prg` implements financial entry CRUD, filters, validation, and mark-as-paid.
- `categories.prg` maintains classification data.
- `reports.prg` selects reports and launches preview/print flows.
- `backup.prg` handles DBF backup, restore, and CSV export.
- `settings.prg` persists application configuration.

## Reports

Reports are implemented in `reports/ledgerfox_reports.prg` as source-driven text previews. This keeps the report logic inspectable in Git and avoids binary FRX dependencies. A future iteration can add native FRX layouts while keeping the current report service as a testable data-preparation layer.

## Data

Runtime data lives under `database/data` and is ignored by Git. The DBF schema and seed records are reproducible from `database/schema.prg`.

