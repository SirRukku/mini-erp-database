-- Read-only inventory and purchase-order verification queries.
-- Run against a verified test schema first. No statement changes data.
USE mini_erp;

-- 1. Compare ledger balances with the stored product balances.
-- An empty ledger has a zero balance; this does not verify physical stock.
SELECT p.product_id,
       p.product_name,
       p.stock_qty AS stored_stock_qty,
       COALESCE(SUM(t.quantity_change), 0) AS ledger_balance,
       p.stock_qty - COALESCE(SUM(t.quantity_change), 0) AS difference
FROM products p
LEFT JOIN inventory_transactions t ON t.product_id = p.product_id
GROUP BY p.product_id, p.product_name, p.stock_qty
ORDER BY p.product_id;

-- 2. Show products whose recorded ledger balance is negative.
-- This checks the final balance, not every intermediate point in time.
SELECT p.product_id,
       p.product_name,
       SUM(t.quantity_change) AS ledger_balance
FROM inventory_transactions t
JOIN products p ON p.product_id = t.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(t.quantity_change) < 0
ORDER BY p.product_id;

-- 3. Check for one opening row per product in a prepared SNAPSHOT test copy.
-- The current inspected baseline has an empty ledger and no opening rows.
-- Expected zero rows only when the prepared test copy has one opening per product.
SELECT p.product_id, p.product_name,
       SUM(t.txn_type = 'Opening') AS opening_rows
FROM products p
LEFT JOIN inventory_transactions t ON t.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING SUM(t.txn_type = 'Opening') IS NULL
    OR SUM(t.txn_type = 'Opening') <> 1
ORDER BY p.product_id;

-- 4. Display opening-row provenance in a prepared test copy.
-- SNAPSHOT values were copied from stored stock; they are not physical counts.
SELECT txn_date, assumption_codes, COUNT(*) AS opening_rows,
       SUM(quantity_change) AS units
FROM inventory_transactions
WHERE txn_type = 'Opening'
GROUP BY txn_date, assumption_codes
ORDER BY txn_date, assumption_codes;

-- 5. Find ledger source-reference problems. Expected result: zero rows.
SELECT t.txn_id, t.txn_type, t.product_id,
       t.sales_order_item_id, t.po_item_id
FROM inventory_transactions t
LEFT JOIN products p ON p.product_id = t.product_id
LEFT JOIN sales_order_items s ON s.item_id = t.sales_order_item_id
LEFT JOIN purchase_order_items pi ON pi.po_item_id = t.po_item_id
WHERE p.product_id IS NULL
   OR (t.sales_order_item_id IS NOT NULL AND s.item_id IS NULL)
   OR (t.po_item_id IS NOT NULL AND pi.po_item_id IS NULL)
   OR (t.sales_order_item_id IS NOT NULL AND t.po_item_id IS NOT NULL);

-- 6. Compare legacy purchase orders with the normalized header/item model.
-- Expected: zero mismatches while the legacy table is retained.
-- This parity check assumes one legacy product row and one normalized item per PO, as in the current sample.
-- The normalized schema allows multiple items per PO, which this row-by-row comparison does not validate as an order-level match.
SELECT po.po_id AS legacy_po_id,
       h.po_id AS normalized_po_id,
       i.po_item_id,
       CASE
         WHEN h.po_id IS NULL OR i.po_item_id IS NULL THEN 'MISSING'
         WHEN h.vendor_id = po.vendor_id
          AND h.order_date = po.order_date
          AND BINARY h.status = BINARY po.status
          AND i.product_id = po.product_id
          AND i.quantity = po.quantity
          AND i.unit_cost = po.unit_cost THEN 'MATCH'
         ELSE 'MISMATCH'
       END AS migration_check
FROM purchase_orders po
LEFT JOIN purchase_order_headers h ON h.po_id = po.po_id
LEFT JOIN purchase_order_items i ON i.po_id = po.po_id
ORDER BY po.po_id;
