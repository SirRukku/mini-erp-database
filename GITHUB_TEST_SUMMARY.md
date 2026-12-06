# Test Summary

This summary reports saved verification results from the educational sample database. The checks were previously executed on an isolated test database; they were **not rerun for this publication-preparation review**. No local host, address, account, or raw query output is included here.

## Results recorded

| Check | Recorded result |
|---|---|
| Schema objects | 9 tables and 1 view |
| Sample core records | 8 customers, 5 vendors, 10 products, 15 sales orders, 30 sales lines, and 8 records in each legacy/normalized purchase representation |
| Inventory opening baseline | 10 `Opening` rows totaling 283 units; one per product |
| Ledger vs. stored product balance | All 10 product balances matched; difference 0 |
| Tested relationship references | No orphan rows found in the recorded checks |
| Legacy/normalized purchase parity | All 8 purchase orders matched |
| Sales and purchasing totals | Sales revenue 66,425; received purchase cost 78,650; pending purchase cost 3,300 |
| Estimated gross margin on sales with available received-cost data | 11,430; estimate only, not accounting profit |

Cost coverage = revenue from products with available received-cost data / total sales revenue × 100.

The recorded 81.8% cost coverage means the estimate includes 81.8% of sales revenue. The remaining 18.2% is not included because received-cost data is missing for three sold products:

- Monitor 24in: 8,450
- Notebook Pack: 1,225
- Ink Cartridge: 2,400

## Important interpretation

The opening inventory values are labeled `SNAPSHOT` and copied from stored sample product quantities at a prospective learning cutover. They are not a verified physical count or reconstructed historical inventory. Arithmetic consistency in the sample database does not establish real stock accuracy or operational readiness.

Sales order dates do not prove shipment, and purchase order dates/statuses do not prove actual receipt dates or partial quantities. The estimated gross margin covers only sales with available received-cost data, so it is incomplete and must not be presented as accounting profit.

## Evidence source

The recorded checks are documented in the project's testing notes and saved test outputs. Raw outputs and database backup files are intentionally excluded from the public repository. This file is a concise, sanitized summary rather than a claim that tests were rerun during publication preparation.
