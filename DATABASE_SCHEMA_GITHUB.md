# Database Schema

Source: documented MySQL schema snapshot from 2026-12-05. Later saved test verification is summarized in `GITHUB_TEST_SUMMARY.md`; this file's row-count table is a dated snapshot and should not be read as the later test state.

## Tables

| Table | Purpose | Primary key | Rows in 2026-12-05 snapshot |
|---|---|---|---:|
| `customers` | Customer master data | `customer_id` | 8 |
| `vendors` | Vendor master data | `vendor_id` | 5 |
| `products` | Product, price, reorder threshold, stored stock quantity, vendor | `product_id` | 10 |
| `sales_orders` | Sales order header | `order_id` | 15 |
| `sales_order_items` | Products and quantities sold per sales order | `item_id` | 30 |
| `purchase_orders` | Legacy single-product purchase-order table | `po_id` | 8 |
| `purchase_order_headers` | Normalized purchase-order header | `po_id` | 8 |
| `purchase_order_items` | Normalized purchase-order lines | `po_item_id` | 8 |
| `inventory_transactions` | Signed stock ledger entries | `txn_id` | 0 |

## Columns and constraints

- `customers`: `customer_id INT NOT NULL` PK; `customer_name VARCHAR(60)` nullable; `city VARCHAR(40)` nullable.
- `vendors`: `vendor_id INT NOT NULL` PK; `vendor_name VARCHAR(60)` nullable; `city VARCHAR(40)` nullable.
- `products`: `product_id INT NOT NULL` PK; `product_name VARCHAR(60)`, `category VARCHAR(30)`, `unit_price DECIMAL(10,2)`, `stock_qty INT`, `reorder_level INT`, and `vendor_id INT` are nullable. Indexed FK `vendor_id -> vendors.vendor_id`.
- `sales_orders`: `order_id INT NOT NULL` PK; `customer_id INT` and `order_date DATE` nullable. Indexed FK `customer_id -> customers.customer_id`.
- `sales_order_items`: `item_id INT NOT NULL AUTO_INCREMENT` PK; `order_id INT`, `product_id INT`, `quantity INT`, and `unit_price DECIMAL(10,2)` are nullable. Indexed FKs `order_id -> sales_orders.order_id` and `product_id -> products.product_id`.
- `purchase_orders` (legacy): `po_id INT NOT NULL` PK; `vendor_id INT`, `product_id INT`, `quantity INT`, `unit_cost DECIMAL(10,2)`, `order_date DATE`, and `status VARCHAR(20)` are nullable. Indexed FKs to vendors and products.
- `purchase_order_headers`: `po_id INT NOT NULL AUTO_INCREMENT` PK; `vendor_id INT NOT NULL` indexed FK to `vendors.vendor_id`; `order_date DATE NOT NULL`; `status VARCHAR(20) NOT NULL`; CHECK constraint allows only `Pending` or `Received`.
- `purchase_order_items`: `po_item_id INT NOT NULL AUTO_INCREMENT` PK; `po_id INT NOT NULL` indexed FK to `purchase_order_headers.po_id`; `product_id INT NOT NULL` indexed FK to `products.product_id`; `quantity INT NOT NULL` CHECK > 0; `unit_cost DECIMAL(10,2) NOT NULL` CHECK >= 0.
- `inventory_transactions`: `txn_id INT NOT NULL AUTO_INCREMENT` PK; `product_id INT NOT NULL` FK to `products.product_id`; `txn_date DATE NOT NULL`; `txn_type VARCHAR(20) NOT NULL`; `quantity_change INT NOT NULL`; optional nullable unique FKs `sales_order_item_id -> sales_order_items.item_id` and `po_item_id -> purchase_order_items.po_item_id`; `assumption_codes VARCHAR(20) NOT NULL`. CHECK constraints allow Opening with a nonnegative quantity and no source reference, Sale with a negative quantity and a sales-line reference, and Purchase Receipt with a positive quantity and a purchase-line reference. Composite index `(product_id, txn_date, txn_id)`.

All tables use InnoDB, `utf8mb4`, and `utf8mb4_0900_ai_ci`. The sole view is `customer_sales_summary`, grouped by customer and returning order count and revenue.

## Important behavior

The original five business tables and legacy purchase table allow NULLs in non-key fields. The newer purchase and inventory tables add NOT NULL, CHECK, and FK constraints. In the 2026-12-05 snapshot, `inventory_transactions` is empty, so it does not reconcile the static `products.stock_qty` values. Later test-baseline results are reported separately; their `SNAPSHOT` quantities are assumed educational values, not verified physical counts.
