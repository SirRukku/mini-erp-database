# Mini ERP Database — MySQL Portfolio Project

## Project Overview

Mini ERP is an educational MySQL 8.0.46 relational database project covering customer and vendor records, products, sales, purchasing, inventory concepts, and SQL reporting.

It uses generated fictional sample data and demonstrates practical database design and SQL skills. It is a learning and portfolio project, not an operational ERP system. It does not include an application or live business workflows.

A separate Azure SQL lab complements the project with DP-300 learning and database administration practice. It is a separate environment, not an extension of the MySQL database.

## Technologies Used

MySQL 8.0.46 | SQL | MySQL Workbench | Azure SQL Database (separate lab) | T-SQL | SQL Server Management Studio (SSMS)

## Database Structure

The MySQL schema contains nine project tables and one view:

- `customers`, `vendors`, and `products` hold core business records.
- `sales_orders` and `sales_order_items` represent sales order headers and lines.
- `purchase_order_headers` and `purchase_order_items` represent normalized purchase orders.
- `purchase_orders` is retained as a legacy comparison table.
- `inventory_transactions` is designed to record signed inventory movements.
- `customer_sales_summary` aggregates sales by customer.

### Entity Relationship Diagram

![Mini ERP Entity Relationship Diagram](ERD.png)

## SQL Work Demonstrated

- Relational modeling and one-to-many relationships.
- Primary keys, foreign keys, CHECK constraints, UNIQUE constraints, and indexes.
- SQL joins, grouping, aggregate functions, and subqueries.
- Window functions: `SUM() OVER()` for revenue-share calculations and `RANK() OVER()` for customer ranking.
- Views and read-only reporting queries.
- Header-and-detail table design for purchasing.
- Inventory balance comparisons, source-reference checks, and data-integrity verification.

## Key SQL Files

- [`database_schema.sql`](database_schema.sql) creates the MySQL database schema, tables, constraints, indexes, and view. It creates an empty schema and does not insert sample rows.
- [`sql02_queries.sql`](sql02_queries.sql) contains sales, purchasing, customer, product, and business reporting queries.
- [`create_customer_sales_summary_view.sql`](create_customer_sales_summary_view.sql) contains the standalone view definition.
- [`inventory_verification.sql`](inventory_verification.sql) contains read-only queries for checking inventory balances, opening entries, source references, and legacy and normalized purchase orders. It does not add inventory rows. Results depend on the data already in the database.

## Inventory Tracking and Data Assumptions

The owner reports that the current inspected MySQL baseline contains 92 rows and has an empty inventory ledger. The separate Azure SQL lab ledger was also reported empty.

In Azure SQL, stored `products.stock_qty` totals 283 across 10 products. Because the ledger is empty, it contains no movement records that substantiate those stored quantities as recorded inventory movements.

A separate historical MySQL test copy contained 102 rows, including 10 assumed `SNAPSHOT` opening entries totaling 283. These entries copied stored product quantities for a learning exercise. They are not verified historical movements or physical-count evidence, and they are not part of the current inspected MySQL baseline.

## Azure SQL / DP-300 Learning Lab

The separate Azure SQL lab covers database inspection, reconciliation, schema changes, integrity checks, and transaction behavior.

The owner reports 9 project-table primary keys and 12 enabled and trusted foreign keys. The owner also reports two filtered unique indexes in Azure SQL only to enforce uniqueness on populated inventory source references while allowing multiple NULL references for opening entries.

Reported transaction tests included:
- A successful Opening rollback.
- A successful Opening commit followed by cleanup.
- Sale and Purchase Receipt records inserted and verified together in one transaction, then rolled back. They were not tested separately.
- An initial `TEST_ROLLBACK` attempt rejected by a CHECK constraint; it was not a successful test.

These results are owner-reported and were not independently rerun during the documentation audit. Backup integrity and recovery-point verification are not claimed because supporting evidence was not captured.

## Testing and Documentation

See [GITHUB_TEST_SUMMARY.md](GITHUB_TEST_SUMMARY.md) for the recorded sample-database results and their evidence limitations.

The schema, relationships, and design decisions are documented in:
- [DATABASE_SCHEMA_GITHUB.md](DATABASE_SCHEMA_GITHUB.md)
- [DATABASE_RELATIONSHIPS.md](DATABASE_RELATIONSHIPS.md)
- [DESIGN_DECISIONS_GITHUB.md](DESIGN_DECISIONS_GITHUB.md)

## Known Limitations

- Sales order dates do not establish shipment dates or prove that orders were fulfilled.
- Purchase order dates and a `Received` status do not establish actual receipt dates or partial quantities received.
- Historical `SNAPSHOT` entries are assumed learning balances, not verified physical counts or reconstructed inventory history.
- Partial fulfillment, returns, damage, adjustments, reversals, and transfers are not modeled.
- The tests do not prove automatic updates to `products.stock_qty` or product-and-quantity consistency between inventory movements and their source records.
- Cost data is missing for some sold products, so gross margin is an estimate, not accounting profit.

## Project Scope

This portfolio project focuses on MySQL schema design, sales, purchasing, inventory concepts, and SQL reporting, with a separate Azure SQL learning lab.

It does not include payments, an application/API, Power BI, or a full operational ERP workflow.

## Repository Safety

Keep the repository limited to reviewed SQL source files, diagrams, and selected learning documentation.

Do not commit database backups, local connection logs or settings, credentials, or machine-specific recovery files.