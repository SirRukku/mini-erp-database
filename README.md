# Mini ERP Database

An educational relational database project built with MySQL 8.0.46. It models customer and vendor records, products, sales orders, purchasing, inventory movements, and business reporting using generated fictional sample data.

## Project Highlights

- Designed a relational schema with nine tables and one customer sales summary view.
- Split purchase orders into header and item tables while retaining the legacy table for comparison.
- Built SQL reports with joins, aggregations, subqueries, and window functions.
- Added inventory movement constraints and read-only verification queries.
- Created a separate Azure SQL learning lab for database inspection, filtered indexes, and transaction practice.

## Entity Relationship Diagram

![Mini ERP Entity Relationship Diagram](ERD.png)

## Sample Reporting Results

The charts below are calculated from the fictional seed dataset and are included as illustrative portfolio examples, not live business data.

![Mini ERP sample reporting results](reporting_results.svg)

## Technologies

MySQL 8.0.46 · SQL · MySQL Workbench · Azure SQL Database · T-SQL · SQL Server Management Studio

## Getting Started

Use a new, empty MySQL 8.0.46 environment.

1. Run database_schema.sql once to create the mini_erp schema, tables, constraints, indexes, and customer_sales_summary view.
2. Run sample_data.sql once to insert the fictional sample records. The file contains INSERT statements only.
3. Run sql02_queries.sql to view sales, purchasing, product, customer, and business reports.
4. Run inventory_verification.sql for read-only inventory and purchase-order checks.

Do not run the schema or sample-data scripts a second time against an already populated database. The schema script creates tables, and the sample-data script uses the existing primary-key values.

## Main SQL Files

- [database_schema.sql](database_schema.sql) — creates the MySQL schema, tables, constraints, indexes, and view.
- [sample_data.sql](sample_data.sql) — inserts the fictional sample dataset; it does not create or alter database objects.
- [sql02_queries.sql](sql02_queries.sql) — read-only reporting queries.
- [create_customer_sales_summary_view.sql](create_customer_sales_summary_view.sql) — standalone view definition.
- [inventory_verification.sql](inventory_verification.sql) — read-only inventory, source-reference, and purchase-order checks.

## Azure SQL / DP-300 Lab

The Azure SQL work is separate from the MySQL database.

- azure_sql/01_phase0_4_inspection.sql contains read-only inspection and integrity queries.
- azure_sql/02_phase5_transaction_tests.sql is an opt-in transaction test script, successfully executed on a disposable Azure SQL restore copy; its saved output is in [azure_sql/transaction_test_output.txt](azure_sql/transaction_test_output.txt). It must not be run against production.
- azure_sql/03_filtered_unique_indexes.sql documents a reconstructed migration for the Azure SQL filtered indexes. It is not the original historical execution script and has not been run from this repository.

## Documentation

- [Database schema](DATABASE_SCHEMA_GITHUB.md)
- [Database relationships](DATABASE_RELATIONSHIPS.md)
- [Design decisions](DESIGN_DECISIONS_GITHUB.md)
- [Testing and verification](TESTING_AND_VERIFICATION.md)
- [Final project report](FINAL_PROJECT_REPORT_GITHUB.md)

## Known Limitations and Assumptions

- This is a learning and portfolio project, not an operational ERP system. It has no application, API, payment workflow, or live business process.
- The customer, vendor, product, and transaction examples are fictional sample data.
- Sales order dates do not prove shipment or fulfillment. Purchase order dates and a Received status do not prove the actual receipt date or quantity received.
- The current inspected MySQL and Azure SQL baselines were recorded with empty inventory ledgers. Stored products.stock_qty values are not a movement history.
- A separate historical MySQL test copy used assumed SNAPSHOT opening quantities copied from stored stock values. Those values are not verified physical counts or reconstructed historical movements.
- The inventory model does not cover partial fulfillment, returns, damage, adjustments, reversals, or transfers.
- The foreign keys and CHECK constraints validate references and row shape; they do not prove that a movement's product and quantity match its source order line.
- Gross margin figures are estimates based on available received-purchase cost data, not accounting profit.
- The Azure SQL lab is independent of MySQL. Azure-specific changes do not alter the MySQL schema.
- The filtered-index migration script is reconstructed from the documented design; the original execution file and output were not preserved.
