# Testing and Verification

## Evidence Notes

Recorded manually; execution output is not included.

This document combines the earlier test summary with the test references and limitations. It distinguishes the documented MySQL snapshot, historical isolated test-copy results, and Azure SQL lab notes. Scripts in the repository are provided for review and reproducibility; their presence does not mean they were executed for this publication.

## MySQL Baseline Snapshot

The documented 2026-12-05 MySQL snapshot contains:

| Table | Rows |
|---|---:|
| customers | 8 |
| vendors | 5 |
| products | 10 |
| sales_orders | 15 |
| sales_order_items | 30 |
| purchase_orders | 8 |
| purchase_order_headers | 8 |
| purchase_order_items | 8 |
| inventory_transactions | 0 |
| Total | 92 |

The snapshot contains nine project tables and the customer_sales_summary view. The inventory ledger is empty in this snapshot.

## Earlier Isolated MySQL Test Copy

A separate historical test copy contained 102 rows: the 92 base rows plus 10 assumed SNAPSHOT opening rows totaling 283 units. The stored quantities were copied into opening rows for a learning exercise; they were not a verified physical count or reconstructed historical movements.

The saved test notes record:
- Opening ledger quantities totaling 283 across 10 products.
- Ledger balances that matched the stored products.stock_qty values in that test copy.
- Eight legacy purchase orders matching their normalized header and item records.
- Sample sales revenue of 66,425, received purchase cost of 78,650, and pending purchase cost of 3,300.
- Estimated gross margin of 11,430 with cost coverage of 81.8%.

Recorded manually; execution output is not included. These results apply only to that historical test copy and do not describe the empty-ledger baseline above. Gross margin is an estimate, not accounting profit.

## Azure SQL Inspection and Integrity Notes

The Azure SQL lab is separate from the MySQL database. The recorded lab notes list:
- Nine project tables and one view; sysdiagrams is an SSMS support table.
- Nine project-table primary keys and 12 enabled, trusted foreign keys.
- No constraint violations from the recorded DBCC check.
- No duplicate non-NULL sales or purchase source references in the recorded checks.
- Two filtered unique indexes on the nullable source-reference columns.
- An empty inventory ledger and 283 total units in stored products.stock_qty.

Recorded manually; execution output is not included. The script azure_sql/01_phase0_4_inspection.sql contains read-only queries for object inventory, row counts, columns, keys, foreign keys, indexes, CHECK constraints, duplicate references, stock comparison, and DBCC CHECKCONSTRAINTS.

## Transaction Tests

The earlier notes describe an Opening rollback and an Opening commit followed by cleanup. They also describe Sale and Purchase Receipt rows inserted together in one transaction and then rolled back. The notes do not include captured execution output proving separate Sale-only and Purchase-Receipt-only runs.

The current azure_sql/02_phase5_transaction_tests.sql template contains separate Sale and Purchase Receipt transactions, a combined transaction, Opening rollback, and Opening commit/cleanup checks. It is opt-in and remains an unexecuted template until run on a disposable lab copy. It does not update products.stock_qty.

Before running the template:
- Use a disposable Azure SQL database copy, never production.
- Set @run_tests to 1 and @expected_database to the exact disposable database name.
- Confirm that an unused sales order line and an unused received purchase-order line exist.
- Run with no ambient transaction and with the required SET options enabled.
- Save the Messages and Results output, record the database name and date, and verify that no rows with the printed TEST_ marker remain.

A disconnected session after the Opening COMMIT can leave the marked row behind. Review the exact marker before any manual cleanup. The template also consumes identity values even when rows are rolled back.

## Filtered Unique Indexes

SQL Server permits only one NULL in a single-column UNIQUE constraint. The Azure SQL migration therefore uses filtered unique indexes on the source-reference columns so duplicate non-NULL references are prevented while multiple NULL values remain allowed.

The original historical index-creation script and its execution output were not preserved in the repository. azure_sql/03_filtered_unique_indexes.sql is a reconstructed migration template based on the documented original constraint names and resulting index design. It is not represented as the exact historical script and has not been executed from this repository.

## What These Checks Do Not Prove

Constraint checks confirm database rules, not business truth. The tests do not prove that a sales order was shipped, a purchase order was physically received, a product and quantity match the referenced source line, or products.stock_qty is automatically updated. No complete physical inventory history, backup-integrity test, or recovery-point verification is claimed.
