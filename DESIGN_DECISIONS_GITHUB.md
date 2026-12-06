# Design Decisions

## Keep the project small

Continue with MySQL tables, SQL reports, inventory checks, and clear documentation. Payments, Power BI, applications, and unrelated ERP modules are outside this educational project's scope.

## Normalized purchase tables are the reporting source

Use `purchase_order_headers` and `purchase_order_items` in purchase reports because the header/item design supports multiple lines per order. Keep `purchase_orders` as a legacy reference during the transition; do not permit independent dual writes or remove it until dependencies are reviewed.

## Keep analysis queries read-only

`sql02_queries.sql` contains SELECT statements only. View creation is a separate DDL script so a learner can inspect the schema-changing action before running it.

## Do not invent inventory history

The equation `closing stock - recorded receipts + recorded sales` gives a residual opening, not proof of a historical count. The Wireless Mouse residual is negative and its sale predates its recorded purchase order. Historical movement dates cannot be inferred from order dates alone.

## Establish a disclosed prospective inventory baseline

The sample test copy's stored `products.stock_qty` values were used to create one `Opening` row per product at the prospective cutover date 2026-12-06. `assumption_codes='SNAPSHOT'` identifies that each value was copied from a stored snapshot. This is internally reconcilable but not physical verification. Before operational use, a dated physical count and movement rules would be required.
