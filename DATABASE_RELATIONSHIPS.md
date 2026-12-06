# Database Relationships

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

Foreign keys in the live snapshot:

- `products.vendor_id -> vendors.vendor_id`
- `sales_orders.customer_id -> customers.customer_id`
- `sales_order_items.order_id -> sales_orders.order_id`
- `sales_order_items.product_id -> products.product_id`
- `purchase_orders.vendor_id -> vendors.vendor_id`; `purchase_orders.product_id -> products.product_id`
- `purchase_order_headers.vendor_id -> vendors.vendor_id`
- `purchase_order_items.po_id -> purchase_order_headers.po_id`; `purchase_order_items.product_id -> products.product_id`
- `inventory_transactions.product_id -> products.product_id`
- `inventory_transactions.sales_order_item_id -> sales_order_items.item_id`
- `inventory_transactions.po_item_id -> purchase_order_items.po_item_id`

The two unique nullable source columns in `inventory_transactions` permit at most one ledger row per sales or purchase line. There is no FK tying a purchase header's vendor to the vendor assigned to each product; this is not inherently invalid because a product may be sourced from a different vendor than its default vendor.
