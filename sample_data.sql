-- Fictional Mini ERP sample data for MySQL 8.0.46.
-- INSERT statements only; no DDL, credentials, contact details, or personal identifiers.
-- Source: the fictional 92-row dataset carried by the project migration source Dump20261222.sql.
-- Apply after database_schema.sql to an empty mini_erp schema. Run once only.

INSERT INTO customers (customer_id, customer_name, city) VALUES
(1,'Customer 01','Tabuk'),(2,'Customer 02','Jeddah'),(3,'Customer 03','Riyadh'),(4,'Customer 04','Dammam'),
(5,'Customer 05','Tabuk'),(6,'Customer 06','Madinah'),(7,'Customer 07','Riyadh'),(8,'Customer 08','Abha');

INSERT INTO vendors (vendor_id, vendor_name, city) VALUES
(1,'Vendor 01','Riyadh'),(2,'Vendor 02','Jeddah'),(3,'Vendor 03','Dammam'),
(4,'Vendor 04','Riyadh'),(5,'Vendor 05','Jeddah');

INSERT INTO products (product_id, product_name, category, unit_price, stock_qty, reorder_level, vendor_id) VALUES
(1,'Laptop','Electronics',2800.00,25,10,1),(2,'Wireless Mouse','Electronics',60.00,8,20,1),
(3,'Monitor 24in','Electronics',650.00,15,8,1),(4,'A4 Paper Box','Stationery',90.00,120,50,2),
(5,'Notebook Pack','Stationery',35.00,40,30,2),(6,'Office Chair','Furniture',450.00,6,10,5),
(7,'Desk','Furniture',900.00,12,5,5),(8,'Printer','Electronics',1200.00,9,5,4),
(9,'Ink Cartridge','Stationery',150.00,18,20,4),(10,'Digital Thermometer','Medical',80.00,30,15,3);

INSERT INTO sales_orders (order_id, customer_id, order_date) VALUES
(1,1,'2026-06-05'),(2,3,'2026-06-18'),(3,2,'2026-07-02'),(4,5,'2026-07-10'),(5,4,'2026-07-22'),
(6,1,'2026-08-03'),(7,7,'2026-08-14'),(8,3,'2026-08-25'),(9,6,'2026-09-01'),(10,2,'2026-09-12'),
(11,5,'2026-10-04'),(12,8,'2026-10-15'),(13,3,'2026-10-28'),(14,7,'2026-11-05'),(15,1,'2026-11-16');

INSERT INTO sales_order_items (item_id, order_id, product_id, quantity, unit_price) VALUES
(1,1,4,10,90.00),(2,1,5,20,35.00),(3,2,1,3,2800.00),(4,2,2,10,60.00),(5,3,4,15,90.00),
(6,3,6,2,450.00),(7,4,10,12,80.00),(8,4,5,5,35.00),(9,5,8,2,1200.00),(10,5,9,10,150.00),
(11,6,7,3,900.00),(12,6,6,4,450.00),(13,7,1,2,2800.00),(14,7,3,4,650.00),(15,8,3,6,650.00),
(16,8,2,15,60.00),(17,9,5,10,35.00),(18,9,4,8,90.00),(19,10,7,2,900.00),(20,10,9,6,150.00),
(21,11,10,20,80.00),(22,11,8,1,1200.00),(23,12,6,3,450.00),(24,12,4,5,90.00),(25,13,1,4,2800.00),
(26,13,8,2,1200.00),(27,14,3,3,650.00),(28,14,2,12,60.00),(29,15,7,4,900.00),(30,15,1,1,2800.00);

INSERT INTO purchase_orders (po_id, vendor_id, product_id, quantity, unit_cost, order_date, status) VALUES
(1,1,1,20,2300.00,'2026-05-20','Received'),(2,2,4,100,70.00,'2026-05-25','Received'),
(3,5,6,15,330.00,'2026-06-10','Received'),(4,3,10,40,55.00,'2026-07-01','Received'),
(5,4,8,10,950.00,'2026-07-15','Received'),(6,1,2,50,40.00,'2026-08-05','Received'),
(7,5,7,10,700.00,'2026-09-20','Received'),(8,4,9,30,110.00,'2026-11-10','Pending');

INSERT INTO purchase_order_headers (po_id, vendor_id, order_date, status) VALUES
(1,1,'2026-05-20','Received'),(2,2,'2026-05-25','Received'),(3,5,'2026-06-10','Received'),
(4,3,'2026-07-01','Received'),(5,4,'2026-07-15','Received'),(6,1,'2026-08-05','Received'),
(7,5,'2026-09-20','Received'),(8,4,'2026-11-10','Pending');

INSERT INTO purchase_order_items (po_item_id, po_id, product_id, quantity, unit_cost) VALUES
(1,1,1,20,2300.00),(2,2,4,100,70.00),(3,3,6,15,330.00),(4,4,10,40,55.00),
(5,5,8,10,950.00),(6,6,2,50,40.00),(7,7,7,10,700.00),(8,8,9,30,110.00);
