USE `kasir_inventori_db`;

-- 1. Hapus seluruh data
START TRANSACTION;

DELETE FROM `order_details`;
DELETE FROM `order_cancellation_reports`;
DELETE FROM `product_prices_platform`;
DELETE FROM `product_recipes`;

DELETE FROM `orders`;
DELETE FROM `cashflows`;

DELETE FROM `products`;
DELETE FROM `raw_materials`;
DELETE FROM `categories`;
DELETE FROM `promotions`;
DELETE FROM `settings`;

COMMIT;


-- 2. Reset AUTO_INCREMENT
ALTER TABLE `order_details` AUTO_INCREMENT = 1;
ALTER TABLE `order_cancellation_reports` AUTO_INCREMENT = 1;
ALTER TABLE `product_prices_platform` AUTO_INCREMENT = 1;
ALTER TABLE `product_recipes` AUTO_INCREMENT = 1;

ALTER TABLE `orders` AUTO_INCREMENT = 1;
ALTER TABLE `cashflows` AUTO_INCREMENT = 1;

ALTER TABLE `products` AUTO_INCREMENT = 1;
ALTER TABLE `raw_materials` AUTO_INCREMENT = 1;
ALTER TABLE `categories` AUTO_INCREMENT = 1;
ALTER TABLE `promotions` AUTO_INCREMENT = 1;
ALTER TABLE `settings` AUTO_INCREMENT = 1;