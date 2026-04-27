# Reporting Notes

LedgerFox uses source-driven report generation in `reports/ledgerfox_reports.prg`.

The report service builds printable report text from live DBF tables and displays it in `LedgerFoxReportPreviewForm`. This approach keeps reporting behavior easy to review in Git and avoids committing binary `.frx` report designer files.

Implemented reports:

- Cash flow report
- Monthly summary
- Receivables report
- Payables report
- Customer statement
- Expense by category
- Customer list printout

The preview form includes a Print button that sends the generated report body to the active Visual FoxPro printer target.

## Future FRX Option

For production Visual FoxPro environments, the same report service can be extended to prepare temporary cursors and call native `REPORT FORM ... PREVIEW` layouts. That would add pixel-perfect page layouts while preserving the current data-preparation code.

