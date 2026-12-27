-- Azure SQL / SQL Server. OPT-IN TEMPLATE FOR A DISPOSABLE LAB COPY ONLY.
-- Successfully executed on DP300-LAP_2026-12-25T22-30Z on 2026-12-27.
-- Saved Messages output: transaction_test_output.txt. Never run against production.
-- Review the database name, then set both values below in the disposable copy.
-- No stock_qty updates are expected or tested. Do not use against production.
-- A disconnected session after COMMIT can leave the marked row behind.
-- Record the printed marker and review that exact row before any manual cleanup.
SET NOCOUNT ON;
DECLARE @run_tests bit = 0;
DECLARE @expected_database sysname = NULL;
IF @run_tests <> 1 OR @expected_database IS NULL OR DB_NAME() <> @expected_database
    THROW 51000, 'Tests disabled or database name does not match the disposable lab.', 1;
IF @@TRANCOUNT <> 0
    THROW 51001, 'Run in a session with no existing transaction.', 1;
IF (@@OPTIONS & 2) = 2
    THROW 51020, 'Disable IMPLICIT_TRANSACTIONS before running this template.', 1;

SET XACT_ABORT ON;
DECLARE @marker nvarchar(20) = N'TEST_' + LEFT(REPLACE(CONVERT(nvarchar(36), NEWID()), N'-', N''), 15);
DECLARE @product int, @sale int, @sale_product int, @po int, @po_product int;
DECLARE @committed_id int = NULL, @rolled_id int;
SELECT TOP (1) @product = product_id FROM dbo.products ORDER BY product_id;
SELECT TOP (1) @sale = s.item_id, @sale_product = s.product_id
FROM dbo.sales_order_items AS s
JOIN dbo.products AS p ON p.product_id = s.product_id
WHERE NOT EXISTS (SELECT 1 FROM dbo.inventory_transactions AS t WHERE t.sales_order_item_id = s.item_id)
ORDER BY s.item_id;
SELECT TOP (1) @po = i.po_item_id, @po_product = i.product_id
FROM dbo.purchase_order_items AS i
JOIN dbo.purchase_order_headers AS h ON h.po_id = i.po_id
JOIN dbo.products AS p ON p.product_id = i.product_id
WHERE h.status = N'Received'
  AND NOT EXISTS (SELECT 1 FROM dbo.inventory_transactions AS t WHERE t.po_item_id = i.po_item_id)
ORDER BY i.po_item_id;
IF @product IS NULL OR @sale IS NULL OR @po IS NULL
    THROW 51002, 'A product and unused valid sale and received PO references are required.', 1;
PRINT N'Temporary test marker: ' + @marker;

BEGIN TRY
    -- ROLLBACK: verify visibility inside the transaction and absence afterward.
    BEGIN TRANSACTION;
    INSERT dbo.inventory_transactions
        (product_id, txn_date, txn_type, quantity_change, sales_order_item_id, po_item_id, assumption_codes)
    VALUES (@product, CONVERT(date, SYSUTCDATETIME()), N'Opening', 0, NULL, NULL, @marker);
    SET @rolled_id = CONVERT(int, SCOPE_IDENTITY());
    IF NOT EXISTS (SELECT 1 FROM dbo.inventory_transactions WHERE txn_id = @rolled_id AND assumption_codes = @marker)
        THROW 51003, 'Rollback test row missing inside transaction.', 1;
    ROLLBACK TRANSACTION;
    IF EXISTS (SELECT 1 FROM dbo.inventory_transactions WHERE txn_id = @rolled_id AND assumption_codes = @marker)
        THROW 51004, 'Rollback test row remains.', 1;
    PRINT N'Rollback visibility and cleanup verified.';

    -- COMMIT: delete only the row created by this session, using its ID and marker.
    BEGIN TRANSACTION;
    INSERT dbo.inventory_transactions
        (product_id, txn_date, txn_type, quantity_change, sales_order_item_id, po_item_id, assumption_codes)
    VALUES (@product, CONVERT(date, SYSUTCDATETIME()), N'Opening', 0, NULL, NULL, @marker);
    SET @committed_id = CONVERT(int, SCOPE_IDENTITY());
    COMMIT TRANSACTION;
    IF NOT EXISTS (SELECT 1 FROM dbo.inventory_transactions WHERE txn_id = @committed_id AND assumption_codes = @marker)
        THROW 51005, 'Committed test row missing.', 1;
    DELETE FROM dbo.inventory_transactions
    WHERE txn_id = @committed_id AND assumption_codes = @marker
      AND product_id = @product AND txn_type = N'Opening' AND quantity_change = 0
      AND sales_order_item_id IS NULL AND po_item_id IS NULL;
    IF EXISTS (SELECT 1 FROM dbo.inventory_transactions WHERE txn_id = @committed_id AND assumption_codes = @marker)
        THROW 51006, 'Committed test row remains; review the marker.', 1;
    SET @committed_id = NULL;
    PRINT N'Commit visibility and cleanup verified.';

    -- Sale, receipt, and combined tests use the same valid unused source lines.
    BEGIN TRANSACTION;
    INSERT dbo.inventory_transactions
        (product_id, txn_date, txn_type, quantity_change, sales_order_item_id, po_item_id, assumption_codes)
    VALUES (@sale_product, CONVERT(date, SYSUTCDATETIME()), N'Sale', -1, @sale, NULL, @marker);
    IF NOT EXISTS (SELECT 1 FROM dbo.inventory_transactions WHERE sales_order_item_id = @sale AND assumption_codes = @marker)
        THROW 51007, 'Sale test row missing.', 1;
    ROLLBACK TRANSACTION;

    BEGIN TRANSACTION;
    INSERT dbo.inventory_transactions
        (product_id, txn_date, txn_type, quantity_change, sales_order_item_id, po_item_id, assumption_codes)
    VALUES (@po_product, CONVERT(date, SYSUTCDATETIME()), N'Purchase Receipt', 1, NULL, @po, @marker);
    IF NOT EXISTS (SELECT 1 FROM dbo.inventory_transactions WHERE po_item_id = @po AND assumption_codes = @marker)
        THROW 51008, 'Receipt test row missing.', 1;
    ROLLBACK TRANSACTION;

    BEGIN TRANSACTION;
    INSERT dbo.inventory_transactions
        (product_id, txn_date, txn_type, quantity_change, sales_order_item_id, po_item_id, assumption_codes)
    VALUES (@sale_product, CONVERT(date, SYSUTCDATETIME()), N'Sale', -1, @sale, NULL, @marker),
           (@po_product, CONVERT(date, SYSUTCDATETIME()), N'Purchase Receipt', 1, NULL, @po, @marker);
    IF (SELECT COUNT_BIG(*) FROM dbo.inventory_transactions WHERE assumption_codes = @marker) <> 2
        THROW 51009, 'Combined test rows missing or unexpected.', 1;
    ROLLBACK TRANSACTION;
    IF EXISTS (SELECT 1 FROM dbo.inventory_transactions WHERE assumption_codes = @marker)
        THROW 51010, 'Temporary test rows remain; review the marker.', 1;
    PRINT N'Movement visibility and rollback cleanup verified.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    -- Only the exact committed row from this session is eligible for cleanup.
    IF @committed_id IS NOT NULL
        DELETE FROM dbo.inventory_transactions
        WHERE txn_id = @committed_id AND assumption_codes = @marker
          AND product_id = @product AND txn_type = N'Opening' AND quantity_change = 0
          AND sales_order_item_id IS NULL AND po_item_id IS NULL;
    THROW;
END CATCH;
