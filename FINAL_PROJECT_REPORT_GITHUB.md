# Mini ERP Project — Final Report

Updated: 2026-12-06

## Purpose and scope

An educational MySQL portfolio database using generated fictional sample data. It covers customer/vendor records, products, sales, purchasing, basic inventory balances, and practical SQL reports. It is not an operational ERP system and excludes payments, applications, APIs, cloud deployment, Power BI, and other ERP modules.

## Project structure

- 9 tables: customers, vendors, products, sales order headers/lines, legacy purchase orders, normalized purchase headers/lines, and inventory transactions.
- 1 customer sales summary view.
- `sql02_queries.sql`: read-only sales, purchasing, stock alert, customer, product, and summary reports.
- `inventory_verification.sql`: read-only balance, opening provenance, negative-balance, source-reference, and purchase migration checks.
- Schema, relationship, design, testing, and limitation documents explain the model.

## Completed work and recorded checks

- Phases 0–3 are documented as complete; normalized purchase tables support reports while the legacy table is retained for comparison.
- Purchase reports use normalized purchase tables; view DDL is separated from the read-only report file.
- Saved test evidence records 10 prospective opening rows totaling 283 units.
- All ten ledger balances tie to stored `products.stock_qty` in the sample test data; tested references have zero orphans; all eight legacy/normalized PO records match.
- Recorded sample totals: sales revenue 66,425; received purchase cost 78,650; pending purchase cost 3,300. Estimated gross margin is 11,430 with 81.8% coverage.
- See `GITHUB_TEST_SUMMARY.md`. Results were recorded from earlier test runs and were not rerun during publication preparation.

## Inventory assumptions and limitations

Each opening quantity copies the value already stored in `products.stock_qty` and is tagged `SNAPSHOT`, at a prospective learning cutover dated 2026-12-06. The data does not prove when those stock figures were counted or whether a physical count occurred. These are assumed educational starting balances, not historical facts or verified physical inventory.

No historical Sale or Purchase Receipt entries were invented. Sales have no fulfillment state/date, and purchase orders have no actual receipt date or per-line received quantity. Treating order dates as movement dates creates a negative Wireless Mouse running balance before the recorded receipt. Partial fulfillment, returns, damage, adjustments, and reversals are not modeled.

Financial margin figures are estimates from available received purchase costs, not accounting profit. Three sold products have no received purchase cost in the sample.

## Junior-level learning topics

- Primary keys, foreign keys, checks, indexes, and one-to-many header/item relationships.
- How joins and `GROUP BY` produce sales, vendor, customer, category, and monthly reports.
- How a signed inventory ledger sums to a balance and why an opening is needed.
- Why the `SNAPSHOT` openings are assumed copied values, not a physical count or historical reconstruction.
- Why sales and purchase orders do not by themselves prove stock moved, and why the margin is an estimate.
