# Database Relationships

## Relationship Diagram

```text
customers 1 ──< sales_orders 1 ──< sales_order_items >── 1 products
vendors   1 ──< products
vendors   1 ──< purchase_order_headers 1 ──< purchase_order_items >── 1 products
products  1 ──< inventory_transactions
sales_order_items 1 ── 0..1 inventory_transactions
purchase_order_items 1 ── 0..1 inventory_transactions
vendors   1 ──< purchase_orders (legacy)
products  1 ──< purchase_orders (legacy)
```

Some foreign keys are nullable, so not every child row must reference a parent. The foreign key list below identifies these optional references.

## Foreign Keys in the MySQL Schema

- `products.vendor_id -> vendors.vendor_id` (nullable)
- `sales_orders.customer_id -> customers.customer_id` (nullable)
- `sales_order_items.order_id -> sales_orders.order_id` (nullable)
- `sales_order_items.product_id -> products.product_id` (nullable)
- `purchase_orders.vendor_id -> vendors.vendor_id` (nullable)
- `purchase_orders.product_id -> products.product_id` (nullable)
- `purchase_order_headers.vendor_id -> vendors.vendor_id` (required)
- `purchase_order_items.po_id -> purchase_order_headers.po_id` (required)
- `purchase_order_items.product_id -> products.product_id` (required)
- `inventory_transactions.product_id -> products.product_id` (required)
- `inventory_transactions.sales_order_item_id -> sales_order_items.item_id` (nullable)
- `inventory_transactions.po_item_id -> purchase_order_items.po_item_id` (nullable)

## Inventory Source References

The two nullable unique source columns in `inventory_transactions` allow multiple NULL values but prevent the same non-NULL sales-line or purchase-line reference from being used more than once.

A sales order line can therefore have zero or one linked inventory transaction. The same applies to a purchase order line. Opening transactions do not require either source reference.

The transaction CHECK constraints control which source reference is allowed for each transaction type.

## Vendor and Product Relationships

There is no foreign key tying a purchase header's vendor to the vendor assigned to each product. This is intentional in the current design because a product may be purchased from a vendor other than its default vendor.

The legacy `purchase_orders` table is retained for comparison with the normalized purchase header and line structure.