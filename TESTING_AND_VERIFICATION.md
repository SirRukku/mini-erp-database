# Testing and Verification

## Evidence and scope

Azure SQL results below are **owner-reported** for `DP300-LAP_2026-12-25T22-30Z`. The audit inspected files only. It did not connect to a database or execute SQL. The migration source outside this working tree describes the initial schema, including the two original UNIQUE constraints. The supplied baseline inspection SQL is a query template, not saved execution output. No Azure result exports were available here.

## Inspection and integrity

| Purpose | Preconditions / SQL reference | Expected | Reported outcome | Cleanup and evidence |
|---|---|---|---|---|
| Object and key inventory | Intended lab; `azure_sql/01_phase0_4_inspection.sql` | 9 project tables, 1 view, 9 PKs, 12 FKs | Counts reported as expected; `sysdiagrams` is an SSMS support table | Read-only; owner report |
| Row reconciliation | Same script, count queries | 92 rows in inspected MySQL; compare Azure | MySQL 92, both ledgers empty; expected 102 was not recovered | Read-only; owner report |
| Index definitions | Same script, index catalog | Two unique filtered source indexes | Both filters confirmed after change | Read-only inspection; owner report |
| FK and CHECK validation | Same script, FK catalog and DBCC | 12 enabled, trusted FKs; no violations | Reported enabled and trusted; DBCC returned no violations | Read-only checks; owner report |
| Duplicate sources | Same script, grouped non-NULL references | Zero rows | No duplicates reported | Read-only; owner report |
| Stock comparison | Same script, balance query | Empty ledger gives zero; difference equals stored stock | 283 total stored units, zero ledger balance per product | Read-only; owner report |

Inspected MySQL counts are 8 customers, 5 vendors, 10 products, 15 sales orders, 30 sales lines, 8 legacy POs, 8 PO headers, 8 PO lines and 0 inventory transactions. Total 92. The Azure count results are not independently captured here. A successful constraint check does not prove business semantics or physical stock.

## Transaction tests

The owner reports the following results. `azure_sql/02_phase5_transaction_tests.sql` is an unexecuted template for equivalent checks, with an explicit disposable-database opt-in. Preconditions include an existing product and unused valid sale and received-PO source lines, no ambient transaction, and the documented constraints. Test quantities are illustrative. The template does not update product stock.

| Test | Expected / owner-reported outcome | Cleanup |
|---|---|---|
| Opening rollback | Row visible inside transaction; absent after rollback | Rollback |
| Opening commit | Row visible after commit; absent after deletion | Delete only captured test row |
| Sale | Negative quantity and valid sales item visible inside transaction | Template rolls back |
| Purchase Receipt | Positive quantity and valid PO item visible inside transaction | Template rolls back |
| Combined | Both movements visible in one transaction; none remain afterward | Rollback |

The owner reported successful movement tests. Individual cleanup details for the standalone Sale and Receipt tests were not supplied; rollback is the template's choice. A disconnected session after COMMIT can leave a marked test row. Use a disposable lab and review the marker before cleanup. Neither the original reported tests nor these templates prove automatic stock updates or a complete ledger.

## Earlier MySQL test copy

Older saved outputs under `test/` report a separate learning test with 10 assumed SNAPSHOT openings totaling 283, zero balance differences and 8 matching legacy/normalized POs. Those results are historical and do not describe the current inspected empty ledger. No SQL was rerun for this audit.
