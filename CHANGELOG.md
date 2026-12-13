# Changelog

## 2026-12-06 — Query cutover preparation and handoff

- Updated purchase reports to read normalized PO header/item tables; retained the legacy table.
- Preserved the prior query file before editing, separated view DDL, and added read-only inventory verification SQL.
- Added project development, issues, decisions, verification, deferred-work, and completion records; updated status and continuation notes.
- Verification was static file inspection only. No SQL was executed and no database or service was modified.

## 2026-12-05 — Audit and foundation

- Exported a self-contained full backup from live `mini_erp` and verified the export completed.
- Compared live counts with the dump for all nine base tables; all matched.
- Documented current schema, relationships, audit findings, backup instructions, and project status.
- Added a Git ignore policy for local backups and environment artifacts.
- No database schema or data was changed. No commit or push was made.
