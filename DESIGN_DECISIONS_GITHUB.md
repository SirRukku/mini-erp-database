# Design Decisions

## Keep the Project Small

Keep the project focused on MySQL tables, SQL reports, inventory checks, and documentation. Payments, Power BI, applications, and unrelated ERP modules are outside its scope.

## Keep MySQL and Azure SQL Separate

The original MySQL database and the Azure SQL DP-300 lab are separate environments. They share parts of the relational design, but changes made for the Azure lab do not automatically apply to MySQL.

The filtered unique indexes described below apply to Azure SQL only.

## Use Normalized Purchase Tables for Reporting

Use purchase_order_headers and purchase_order_items in purchase reports because the header-and-line structure supports multiple products per order.

Keep purchase_orders as a legacy reference during the transition. Avoid independent writes to both structures, and do not remove the legacy table until its dependencies have been reviewed.

## Keep Analysis Queries Read-Only

sql02_queries.sql contains SELECT statements only. View creation is kept in a separate DDL script so the schema-changing action can be reviewed before execution.

## Do Not Invent Inventory History

The calculation closing stock minus recorded receipts plus recorded sales gives a residual opening quantity, not proof of a historical stock count.

The Wireless Mouse residual is negative, and its sale predates the recorded purchase order. Order dates alone do not establish actual shipment or receipt dates.

## Keep the Current Inventory Ledger Empty Until Evidence Supports Posting

The inspected MySQL baseline and the separate Azure SQL lab were recorded with empty inventory ledgers.

Stored values in products.stock_qty do not establish historical inventory movements. Do not create movements from order dates or calculated residuals without supporting evidence.

## Document Historical Snapshot Data Clearly

A separate historical MySQL test copy contained 10 assumed SNAPSHOT opening entries totaling 283 units. The quantities were copied from stored products.stock_qty values at the prospective learning cutover date of 2026-12-06.

These entries were created for learning and reconciliation exercises. They are not verified historical movements or physical-count evidence, and they are not part of the inspected 92-row MySQL baseline.

## Constrain Inventory Movement Types

The inventory transaction rules distinguish three movement types:

- Opening: nonnegative quantity with no sales or purchase source reference.
- Sale: negative quantity with a sales order line reference.
- Purchase Receipt: positive quantity with a purchase order line reference.

Foreign keys establish that referenced records exist. They do not prove that the product and quantity match the source record or that a sale was fulfilled or a purchase was received.

## Use Filtered Unique Indexes in Azure SQL

In the Azure SQL lab, two nullable source UNIQUE constraints were replaced with filtered unique nonclustered indexes on po_item_id and sales_order_item_id, each filtered with IS NOT NULL.

This allows multiple NULL source references while preventing the same populated source reference from being used more than once. This change applies to Azure SQL only and does not modify the original MySQL schema.

The original execution script and output were not preserved. The file azure_sql/03_filtered_unique_indexes.sql is a reconstructed migration template based on the documented constraint names and index design. It is not presented as the exact historical script and has not been executed from this repository.

## Keep Reporting Separate from Schema Changes

Purchase reporting uses the normalized purchase tables. The customer sales view has its own creation script, separate from the read-only reporting queries.

Inspection queries and the opt-in transaction-test script are kept separate. The transaction-test script was executed on a disposable restore copy; any future run must also use a disposable learning database, never production.
