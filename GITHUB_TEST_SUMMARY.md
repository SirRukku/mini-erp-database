# Test Summary

## Azure SQL lab

The owner reports 9 project tables, 1 view, 9 PKs and 12 enabled and trusted FKs. `sysdiagrams` is an SSMS support table. DBCC reported no constraint violations. Non-NULL source-reference duplicate checks returned no rows. Two filtered unique indexes were reported verified.

Opening rollback and commit/cleanup, Sale, Purchase Receipt and combined rollback tests were reported successful. These are owner-reported outcomes. No Azure execution output was available for independent review and no SQL was rerun.

## Inventory and reconciliation

The inspected MySQL instance was reported to contain 92 rows, with no inventory transactions. The Azure ledger was also reported empty. Stored stock totals 283; the ledger balance is zero per product and differences equal stored stock. No historical movements were reconstructed.

Earlier isolated MySQL test outputs describe 10 assumed SNAPSHOT openings totaling 283 and matching stored balances. This separate learning test does not establish the current inspected state or physical stock.

## Limits

Constraint checks and temporary movement tests do not prove business correctness or automatic stock updates. Backup integrity and recovery-point evidence remain unverified. See [testing and verification](TESTING_AND_VERIFICATION.md) for test references and cleanup.

## Earlier MySQL report figures

The saved isolated test-copy summary recorded sales revenue of 66,425, received purchase cost of 78,650 and pending purchase cost of 3,300. Estimated gross margin was 11,430 on 81.8% revenue cost coverage. These are historical sample results, not accounting profit or new Azure test results.