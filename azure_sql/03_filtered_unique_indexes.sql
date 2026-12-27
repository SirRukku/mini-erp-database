-- Azure SQL / SQL Server.
-- RECONSTRUCTED MIGRATION TEMPLATE; this is not the original historical script.
-- The original execution file and output were not preserved in the repository.
-- Replaces the two nullable source UNIQUE constraints from the initial migration
-- with filtered unique indexes on populated source references.
-- Not executed from this repository. Do not run if the change has already been
-- applied. Use a disposable lab copy, never production.

SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @apply_changes bit = 0;
DECLARE @expected_database sysname = NULL;

IF @apply_changes <> 1 OR @expected_database IS NULL OR DB_NAME() <> @expected_database
    THROW 51100, 'Migration disabled or database name does not match the approved lab.', 1;

IF OBJECT_ID(N'dbo.inventory_transactions', N'U') IS NULL
    THROW 51101, 'dbo.inventory_transactions does not exist in this database.', 1;

DECLARE @has_sales_constraint bit =
    CASE WHEN EXISTS (
        SELECT 1 FROM sys.key_constraints
        WHERE parent_object_id = OBJECT_ID(N'dbo.inventory_transactions')
          AND name = N'UQ_it_sales_item' AND type = N'U'
    ) THEN 1 ELSE 0 END;

DECLARE @has_po_constraint bit =
    CASE WHEN EXISTS (
        SELECT 1 FROM sys.key_constraints
        WHERE parent_object_id = OBJECT_ID(N'dbo.inventory_transactions')
          AND name = N'UQ_it_po_item' AND type = N'U'
    ) THEN 1 ELSE 0 END;

DECLARE @has_sales_index bit =
    CASE WHEN EXISTS (
        SELECT 1 FROM sys.indexes
        WHERE object_id = OBJECT_ID(N'dbo.inventory_transactions')
          AND name = N'UX_it_sales_item_not_null'
          AND is_unique = 1 AND has_filter = 1
          AND CHARINDEX(N'sales_order_item_id', filter_definition) > 0
          AND CHARINDEX(N'IS NOT NULL', filter_definition) > 0
    ) THEN 1 ELSE 0 END;

DECLARE @has_po_index bit =
    CASE WHEN EXISTS (
        SELECT 1 FROM sys.indexes
        WHERE object_id = OBJECT_ID(N'dbo.inventory_transactions')
          AND name = N'UX_it_po_item_not_null'
          AND is_unique = 1 AND has_filter = 1
          AND CHARINDEX(N'po_item_id', filter_definition) > 0
          AND CHARINDEX(N'IS NOT NULL', filter_definition) > 0
    ) THEN 1 ELSE 0 END;

IF @has_sales_constraint = 1 AND @has_po_constraint = 1
   AND @has_sales_index = 0 AND @has_po_index = 0
BEGIN
    IF EXISTS (
        SELECT sales_order_item_id
        FROM dbo.inventory_transactions
        WHERE sales_order_item_id IS NOT NULL
        GROUP BY sales_order_item_id
        HAVING COUNT_BIG(*) > 1
    )
        THROW 51102, 'Duplicate non-NULL sales source references exist.', 1;

    IF EXISTS (
        SELECT po_item_id
        FROM dbo.inventory_transactions
        WHERE po_item_id IS NOT NULL
        GROUP BY po_item_id
        HAVING COUNT_BIG(*) > 1
    )
        THROW 51103, 'Duplicate non-NULL purchase source references exist.', 1;

    BEGIN TRY
        BEGIN TRANSACTION;

        ALTER TABLE dbo.inventory_transactions
            DROP CONSTRAINT UQ_it_sales_item;

        ALTER TABLE dbo.inventory_transactions
            DROP CONSTRAINT UQ_it_po_item;

        CREATE UNIQUE NONCLUSTERED INDEX UX_it_sales_item_not_null
            ON dbo.inventory_transactions(sales_order_item_id)
            WHERE sales_order_item_id IS NOT NULL;

        CREATE UNIQUE NONCLUSTERED INDEX UX_it_po_item_not_null
            ON dbo.inventory_transactions(po_item_id)
            WHERE po_item_id IS NOT NULL;

        COMMIT TRANSACTION;
        PRINT N'Filtered unique source indexes created.';
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END
ELSE IF @has_sales_constraint = 0 AND @has_po_constraint = 0
    AND @has_sales_index = 1 AND @has_po_index = 1
BEGIN
    PRINT N'The expected filtered unique indexes are already present; no changes made.';
END
ELSE
    THROW 51104, 'Unexpected mixed constraint/index state. Inspect sys.key_constraints and sys.indexes before proceeding.', 1;
