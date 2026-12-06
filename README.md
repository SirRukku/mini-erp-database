# Mini ERP Database — MySQL Portfolio Project

## Project Overview

Mini ERP is a small educational MySQL database project for customer and vendor records, products, sales orders, purchasing, basic inventory tracking, and business reports. It is designed to demonstrate relational database and SQL fundamentals at a junior level.

**This is an educational portfolio project using generated fictional sample data; it is not an operational ERP system.**

## Project Objectives

- Model common sales and purchasing data with clear relationships.
- Practice primary keys, foreign keys, constraints, indexes, joins, grouping, and views.
- Prepare useful sample reports for sales, purchasing, products, customers, and stock alerts.
- Explain data assumptions and limitations instead of presenting estimates as verified business facts.

## Database Structure

The documented test schema contains nine tables and one view:

- `customers`, `vendors`, and `products` hold core business records.
- `sales_orders` and `sales_order_items` represent sales order headers and lines.
- `purchase_order_headers` and `purchase_order_items` represent normalized purchase orders. The older `purchase_orders` table is retained as a legacy comparison source.
- `inventory_transactions` stores signed inventory movements.
- `customer_sales_summary` is a view that aggregates sales by customer.

See the database schema and relationships documentation for details.

## Technologies Used

- MySQL 8.0
- SQL
- MySQL Workbench (for database inspection and query execution)
- Markdown documentation

## Key SQL Concepts

- Relational modeling and one-to-many relationships
- Primary keys and foreign keys
- `CHECK`, `UNIQUE`, and other constraints
- Indexes
- `JOIN`, `GROUP BY`, aggregate functions, subqueries, and window functions
- Views and read-only reporting queries
- Header/detail table design for purchase orders

## Inventory Tracking Approach

The project includes a basic signed inventory ledger. Positive `quantity_change` values add stock; negative values remove stock.

The sample test database has one opening row per product labeled `SNAPSHOT`, totaling 283 units. These quantities were copied from stored `products.stock_qty` values at a prospective learning cutover. **They are assumed educational starting balances, not a verified physical count and not reconstructed historical inventory.** No historical sale or purchase receipt movements were invented.

## Testing and Verification

See [GITHUB_TEST_SUMMARY.md](GITHUB_TEST_SUMMARY.md) for a concise summary of the recorded sample-database checks. These results were saved from earlier test runs and were not rerun during publication preparation.

The recorded checks include:

- Nine tables and one view.
- Ten opening rows totaling 283 units, one per product.
- Ledger balances equal the stored product quantities in the sample test data.
- No mismatches between eight legacy purchase orders and their normalized header/item records.
- Sales revenue of 66,425; received purchase cost of 78,650; pending purchase cost of 3,300.
- Estimated gross margin on sales with available received-cost data of 11,430. The estimate covers only 81.8% of total sales revenue; it is not accounting profit.

These are sample-data checks. They do not prove physical inventory, operational workflow correctness, or accounting profit. See [GITHUB_TEST_SUMMARY.md](GITHUB_TEST_SUMMARY.md) for the sanitized recorded results.

## Known Limitations

- Sales order dates do not establish shipment dates or prove that orders were fulfilled.
- Purchase order dates and a `Received` status do not capture actual receipt dates or partial quantities received.
- The opening `SNAPSHOT` values are not verified by a dated physical count.
- Partial fulfillment, returns, damage, adjustments, reversals, and transfers are not modeled.
- Cost data is missing for some sold products; the gross margin is only an estimate, not accounting profit.
- All customer, vendor, product, and transaction values in the project dataset are generated fictional sample data.

## Project Scope

This portfolio project focuses on MySQL schema design, sales, purchasing, simple inventory concepts, and SQL reports. It does not include payments, an application/API, cloud deployment, Power BI, or a full operational ERP workflow.

## Repository Contents

The public repository should contain reviewed SQL source and selected learning documentation only. Do not add full database backups, local connection logs/settings, credentials, or machine-specific recovery files. The inventory opening baseline script is not part of the general setup steps.
