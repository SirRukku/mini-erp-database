-- Mini ERP database schema
-- Creates an empty schema and its tables/view. No sample rows are inserted.

CREATE DATABASE IF NOT EXISTS `mini_erp`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;
USE `mini_erp`;

CREATE TABLE `customers` (
  `customer_id` int NOT NULL,
  `customer_name` varchar(60) DEFAULT NULL,
  `city` varchar(40) DEFAULT NULL,
  PRIMARY KEY (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `vendors` (
  `vendor_id` int NOT NULL,
  `vendor_name` varchar(60) DEFAULT NULL,
  `city` varchar(40) DEFAULT NULL,
  PRIMARY KEY (`vendor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `products` (
  `product_id` int NOT NULL,
  `product_name` varchar(60) DEFAULT NULL,
  `category` varchar(30) DEFAULT NULL,
  `unit_price` decimal(10,2) DEFAULT NULL,
  `stock_qty` int DEFAULT NULL,
  `reorder_level` int DEFAULT NULL,
  `vendor_id` int DEFAULT NULL,
  PRIMARY KEY (`product_id`),
  KEY `vendor_id` (`vendor_id`),
  CONSTRAINT `products_ibfk_1` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`vendor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `sales_orders` (
  `order_id` int NOT NULL,
  `customer_id` int DEFAULT NULL,
  `order_date` date DEFAULT NULL,
  PRIMARY KEY (`order_id`),
  KEY `customer_id` (`customer_id`),
  CONSTRAINT `sales_orders_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `sales_order_items` (
  `item_id` int NOT NULL AUTO_INCREMENT,
  `order_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `quantity` int DEFAULT NULL,
  `unit_price` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`item_id`),
  KEY `order_id` (`order_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `sales_order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `sales_orders` (`order_id`),
  CONSTRAINT `sales_order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `purchase_orders` (
  `po_id` int NOT NULL,
  `vendor_id` int DEFAULT NULL,
  `product_id` int DEFAULT NULL,
  `quantity` int DEFAULT NULL,
  `unit_cost` decimal(10,2) DEFAULT NULL,
  `order_date` date DEFAULT NULL,
  `status` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`po_id`),
  KEY `vendor_id` (`vendor_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `purchase_orders_ibfk_1` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`vendor_id`),
  CONSTRAINT `purchase_orders_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `purchase_order_headers` (
  `po_id` int NOT NULL AUTO_INCREMENT,
  `vendor_id` int NOT NULL,
  `order_date` date NOT NULL,
  `status` varchar(20) NOT NULL,
  PRIMARY KEY (`po_id`),
  KEY `idx_poh_vendor` (`vendor_id`),
  CONSTRAINT `fk_poh_vendor` FOREIGN KEY (`vendor_id`) REFERENCES `vendors` (`vendor_id`),
  CONSTRAINT `chk_poh_status` CHECK ((`status` in (_utf8mb4'Pending',_utf8mb4'Received')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `purchase_order_items` (
  `po_item_id` int NOT NULL AUTO_INCREMENT,
  `po_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL,
  `unit_cost` decimal(10,2) NOT NULL,
  PRIMARY KEY (`po_item_id`),
  KEY `idx_poi_po` (`po_id`),
  KEY `idx_poi_product` (`product_id`),
  CONSTRAINT `fk_poi_header` FOREIGN KEY (`po_id`) REFERENCES `purchase_order_headers` (`po_id`),
  CONSTRAINT `fk_poi_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `chk_poi_cost` CHECK ((`unit_cost` >= 0)),
  CONSTRAINT `chk_poi_quantity` CHECK ((`quantity` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `inventory_transactions` (
  `txn_id` int NOT NULL AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `txn_date` date NOT NULL COMMENT 'Movement date used by this educational ledger. Opening rows use the educational snapshot date 2026-12-06; this is not a verified historical movement date or physical-count date.',
  `txn_type` varchar(20) NOT NULL COMMENT 'Opening = assumed starting balance; Sale = stock issue; Purchase Receipt = recorded receipt movement.',
  `quantity_change` int NOT NULL COMMENT 'Signed stock movement: positive adds stock and negative removes stock. Opening must be nonnegative, Sale negative, and Purchase Receipt positive.',
  `sales_order_item_id` int DEFAULT NULL,
  `po_item_id` int DEFAULT NULL,
  `assumption_codes` varchar(20) NOT NULL COMMENT 'Provenance label for opening rows. SNAPSHOT means the opening quantity was copied from stored products.stock_qty; it is not a verified physical count.',
  PRIMARY KEY (`txn_id`),
  UNIQUE KEY `uq_it_sales_item` (`sales_order_item_id`),
  UNIQUE KEY `uq_it_po_item` (`po_item_id`),
  KEY `idx_it_product_date` (`product_id`,`txn_date`,`txn_id`),
  CONSTRAINT `fk_it_po_item` FOREIGN KEY (`po_item_id`) REFERENCES `purchase_order_items` (`po_item_id`),
  CONSTRAINT `fk_it_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
  CONSTRAINT `fk_it_sales_item` FOREIGN KEY (`sales_order_item_id`) REFERENCES `sales_order_items` (`item_id`),
  CONSTRAINT `chk_it_sign` CHECK (((`txn_type` = _utf8mb4'Opening' and `quantity_change` >= 0) or (`txn_type` = _utf8mb4'Sale' and `quantity_change` < 0) or (`txn_type` = _utf8mb4'Purchase Receipt' and `quantity_change` > 0))),
  CONSTRAINT `chk_it_source` CHECK (((`txn_type` = _utf8mb4'Opening' and `sales_order_item_id` is null and `po_item_id` is null) or (`txn_type` = _utf8mb4'Sale' and `sales_order_item_id` is not null and `po_item_id` is null) or (`txn_type` = _utf8mb4'Purchase Receipt' and `po_item_id` is not null and `sales_order_item_id` is null))),
  CONSTRAINT `chk_it_type` CHECK ((`txn_type` in (_utf8mb4'Opening',_utf8mb4'Sale',_utf8mb4'Purchase Receipt')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='Educational stock ledger. Opening balances are assumed SNAPSHOT values, not verified physical counts or reconstructed historical movements.';

CREATE ALGORITHM=UNDEFINED
  SQL SECURITY INVOKER
  VIEW `customer_sales_summary` AS
SELECT `c`.`customer_id` AS `customer_id`,
       `c`.`customer_name` AS `customer_name`,
       `c`.`city` AS `city`,
       count(distinct `o`.`order_id`) AS `orders`,
       sum((`i`.`quantity` * `i`.`unit_price`)) AS `total_revenue`
FROM ((`customers` `c`
  JOIN `sales_orders` `o` ON (`o`.`customer_id` = `c`.`customer_id`))
  JOIN `sales_order_items` `i` ON (`i`.`order_id` = `o`.`order_id`))
GROUP BY `c`.`customer_id`, `c`.`customer_name`, `c`.`city`;
