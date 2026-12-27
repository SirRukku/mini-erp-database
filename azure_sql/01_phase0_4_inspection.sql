-- Azure SQL / SQL Server. Read-only inspection; review the selected database first.
-- Results are not supplied by this script. Run only in the intended lab when authorized.
SELECT DB_NAME() AS database_name,
       SERVERPROPERTY('EngineEdition') AS engine_edition,
       SERVERPROPERTY('ProductVersion') AS product_version;
GO

-- Project objects and any additional user tables, such as SSMS sysdiagrams.
SELECT s.name AS schema_name, o.name, o.type_desc
FROM sys.objects AS o
JOIN sys.schemas AS s ON s.schema_id = o.schema_id
WHERE o.type IN ('U', 'V') AND o.is_ms_shipped = 0
ORDER BY s.name, o.type_desc, o.name;
GO

SELECT N'customers' AS table_name, COUNT_BIG(*) AS row_count FROM dbo.customers
UNION ALL SELECT N'vendors', COUNT_BIG(*) FROM dbo.vendors
UNION ALL SELECT N'products', COUNT_BIG(*) FROM dbo.products
UNION ALL SELECT N'sales_orders', COUNT_BIG(*) FROM dbo.sales_orders
UNION ALL SELECT N'sales_order_items', COUNT_BIG(*) FROM dbo.sales_order_items
UNION ALL SELECT N'purchase_orders', COUNT_BIG(*) FROM dbo.purchase_orders
UNION ALL SELECT N'purchase_order_headers', COUNT_BIG(*) FROM dbo.purchase_order_headers
UNION ALL SELECT N'purchase_order_items', COUNT_BIG(*) FROM dbo.purchase_order_items
UNION ALL SELECT N'inventory_transactions', COUNT_BIG(*) FROM dbo.inventory_transactions;
GO

SELECT s.name AS schema_name, t.name AS table_name, c.name AS column_name,
       ty.name AS data_type, c.max_length, c.precision, c.scale,
       c.is_nullable, c.is_identity
FROM sys.tables AS t
JOIN sys.schemas AS s ON s.schema_id = t.schema_id
JOIN sys.columns AS c ON c.object_id = t.object_id
JOIN sys.types AS ty ON ty.user_type_id = c.user_type_id
WHERE s.name = N'dbo' AND t.is_ms_shipped = 0
ORDER BY t.name, c.column_id;
GO

SELECT t.name AS table_name, k.name AS primary_key, c.name AS column_name,
       ic.key_ordinal
FROM sys.key_constraints AS k
JOIN sys.tables AS t ON t.object_id = k.parent_object_id
JOIN sys.schemas AS s ON s.schema_id = t.schema_id
JOIN sys.index_columns AS ic ON ic.object_id = t.object_id
  AND ic.index_id = k.unique_index_id AND ic.key_ordinal > 0
JOIN sys.columns AS c ON c.object_id = t.object_id AND c.column_id = ic.column_id
WHERE k.type = 'PK' AND s.name = N'dbo' AND t.is_ms_shipped = 0
ORDER BY t.name, ic.key_ordinal;
GO

SELECT fk.name, OBJECT_SCHEMA_NAME(fk.parent_object_id) AS schema_name,
       OBJECT_NAME(fk.parent_object_id) AS table_name,
       OBJECT_NAME(fk.referenced_object_id) AS referenced_table,
       fk.is_disabled, fk.is_not_trusted
FROM sys.foreign_keys AS fk
WHERE OBJECT_SCHEMA_NAME(fk.parent_object_id) = N'dbo'
ORDER BY table_name, fk.name;
GO

SELECT i.name, i.is_unique, i.is_unique_constraint, i.is_disabled,
       i.has_filter, i.filter_definition, c.name AS column_name,
       ic.key_ordinal, ic.is_included_column
FROM sys.indexes AS i
JOIN sys.index_columns AS ic ON ic.object_id = i.object_id AND ic.index_id = i.index_id
JOIN sys.columns AS c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE i.object_id = OBJECT_ID(N'dbo.inventory_transactions')
ORDER BY i.index_id, ic.key_ordinal, ic.index_column_id;
GO

SELECT ch.name, ch.definition, ch.is_disabled, ch.is_not_trusted
FROM sys.check_constraints AS ch
WHERE ch.parent_object_id = OBJECT_ID(N'dbo.inventory_transactions')
ORDER BY ch.name;
GO

SELECT name AS trigger_name, is_disabled
FROM sys.triggers
WHERE parent_id = OBJECT_ID(N'dbo.inventory_transactions');
GO

-- Duplicate checks exclude NULL references. Expected zero rows.
SELECT sales_order_item_id, COUNT_BIG(*) AS occurrences
FROM dbo.inventory_transactions
WHERE sales_order_item_id IS NOT NULL
GROUP BY sales_order_item_id HAVING COUNT_BIG(*) > 1;
SELECT po_item_id, COUNT_BIG(*) AS occurrences
FROM dbo.inventory_transactions
WHERE po_item_id IS NOT NULL
GROUP BY po_item_id HAVING COUNT_BIG(*) > 1;
GO

-- An empty ledger contributes zero; this does not validate physical stock.
SELECT p.product_id, p.stock_qty,
       COALESCE(SUM(CONVERT(bigint, t.quantity_change)), 0) AS ledger_balance,
       CONVERT(bigint, p.stock_qty) - COALESCE(SUM(CONVERT(bigint, t.quantity_change)), 0) AS difference
FROM dbo.products AS p
LEFT JOIN dbo.inventory_transactions AS t ON t.product_id = p.product_id
GROUP BY p.product_id, p.stock_qty
ORDER BY p.product_id;
GO

-- Constraint validation only. This does not establish business correctness.
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO
