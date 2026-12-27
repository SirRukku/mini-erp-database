# Mini ERP — Portfolio Report

## Project

An educational MySQL 8.0.46 relational database for sales, purchasing, inventory concepts, and SQL reporting. A separate Azure SQL lab supports DP-300 practice in database inspection, schema changes, integrity checks, restore-related work, and transaction behavior.

This is a learning and portfolio project, not an operational ERP system. It does not include an application or live business workflows.

## Data Model and SQL Work

Nine project tables represent customers, vendors, products, sales order headers and lines, legacy purchase orders, normalized purchase headers and lines, and inventory transactions. The `customer_sales_summary` view aggregates sales by customer. The legacy purchase table is retained for comparison with the normalized purchase structure.

The technical work covers relational modeling, header-and-line relationships, SQL joins and aggregations, view-based reporting, data-integrity checks, Azure SQL filtered unique indexes, and transaction testing.

Key SQL files:
- [`database_schema.sql`](database_schema.sql) — database schema.
- [`sql02_queries.sql`](sql02_queries.sql) — read-only sales, purchasing, and reporting queries.
- [`inventory_verification.sql`](inventory_verification.sql) — inventory balance, integrity, and source-reference checks.

## Reported Findings

The owner reports 92 rows in the inspected MySQL baseline. The inventory ledger was empty in both inspected environments. In Azure SQL, stored `products.stock_qty` totals 283, but the empty ledger contains no movement records to substantiate those quantities as recorded inventory movements.

A separate historical MySQL test copy contained 102 rows, including 10 assumed `SNAPSHOT` opening entries. These were learning assumptions, not verified historical movements or physical-count evidence, and are not part of the current inspected 92-row baseline.

For the Azure SQL lab, the owner reports:
- 9 project-table primary keys and 12 enabled and trusted foreign keys.
- No violations from constraint checks and no duplicate non-NULL source references.
- Two filtered unique indexes replacing nullable source UNIQUE constraints in Azure SQL only. They enforce uniqueness for populated source references while allowing multiple NULL references for opening entries.
- Successful Opening rollback and Opening commit followed by cleanup tests.
- Sale and Purchase Receipt records inserted and verified together in one transaction, then rolled back. No standalone Sale-only or Purchase Receipt-only tests were performed.
- An initial `TEST_ROLLBACK` attempt rejected by a CHECK constraint; it was not a successful test.

`sysdiagrams` is an SSMS support table, not a project table. These Azure results are owner-reported and were not independently rerun during the documentation audit.

## Limitations

The tests do not prove automatic updates to `products.stock_qty`, actual physical stock quantities, a complete inventory history, or product-and-quantity consistency between inventory movements and their source records.

Backup integrity, restore verification, and recovery-point evidence were not captured, so no backup or recovery capability is claimed.

See [GITHUB_TEST_SUMMARY.md](GITHUB_TEST_SUMMARY.md) for the detailed evidence and test limitations.