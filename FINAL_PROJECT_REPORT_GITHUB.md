# Mini ERP — Portfolio Report

## Project Summary

Mini ERP is an educational MySQL 8.0.46 relational database project for sales, purchasing, inventory concepts, and SQL reporting. A separate Azure SQL lab supports DP-300 practice in database inspection, integrity checks, filtered indexes, and transaction behavior.

The project includes nine tables and one customer sales summary view. Purchase orders use a normalized header-and-item structure, while the legacy purchase table remains available for comparison.

## Work Completed

- Designed the relational schema, primary keys, foreign keys, indexes, and CHECK constraints.
- Prepared sales, purchasing, customer, product, and stock-status reports.
- Used joins, grouping, aggregate functions, subqueries, and window functions.
- Added a view for customer sales summaries.
- Added read-only inventory verification and legacy/normalized purchase comparisons.
- Prepared a separate Azure SQL lab with inspection queries and an opt-in transaction-test script; executed the transaction tests on a disposable restore copy and saved the Messages output.

## Data and Test Notes

The project seed contains 92 fictional sample rows across eight populated tables. The inventory transaction table is created empty by the schema and is not populated by sample_data.sql.

An earlier isolated MySQL test copy used 10 assumed SNAPSHOT opening rows totaling 283 units. That test copy is separate from the inspected 92-row baseline; the assumed openings are not verified physical counts or historical movements.

Azure SQL inspection, integrity, and filtered-index results remain manually recorded without captured execution output. The transaction tests were separately executed on a disposable restore copy, with the Messages output saved in the repository. The detailed test references and evidence limits are in [Testing and Verification](TESTING_AND_VERIFICATION.md).

## Main Files

- [database_schema.sql](database_schema.sql) — MySQL database structure.
- [sample_data.sql](sample_data.sql) — fictional seed data using INSERT statements only.
- [sql02_queries.sql](sql02_queries.sql) — reporting queries.
- [inventory_verification.sql](inventory_verification.sql) — read-only verification queries.
- [azure_sql](azure_sql) — separate Azure SQL lab scripts.

## Limitations

The project is not a production ERP system. Sales orders do not prove shipment, and a purchase order marked Received does not establish actual receipt date or quantity. The inventory ledger does not automatically update products.stock_qty. The model does not cover partial fulfillment, returns, damage, transfers, or accounting profit. The Azure SQL lab is separate from the MySQL database.
