-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Waktu pembuatan: 24 Nov 2026 pada 22.29
-- Versi server: 10.6.28-MariaDB-cll-lve
-- Versi PHP: 8.4.28

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Basis data: `tokonyon_kasir_1.0.0`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `cashflows`
--

CREATE TABLE `cashflows` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `type` enum('IN','OUT') NOT NULL,
  `category` varchar(100) NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `description` text DEFAULT NULL,
  `transaction_date` date NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `cashflows`
--

INSERT INTO `cashflows` (`id`, `user_id`, `type`, `category`, `amount`, `description`, `transaction_date`, `created_at`, `updated_at`) VALUES
(1, 1, 'IN', 'Penjualan Kasir', 79050.00, 'Pendapatan Bersih Order #INV-261121-97812692', '2026-11-21', '2026-11-21 06:15:19', '2026-11-21 06:15:19'),
(2, 1, 'IN', 'Penjualan Kasir', 352800.00, 'Pendapatan Bersih Order #INV-261121-12197298', '2026-11-21', '2026-11-21 09:27:37', '2026-11-21 09:27:37');

-- --------------------------------------------------------

--
-- Struktur dari tabel `categories`
--

CREATE TABLE `categories` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `slug` varchar(255) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `categories`
--

INSERT INTO `categories` (`id`, `name`, `slug`, `image`, `created_at`, `updated_at`) VALUES
(1, 'Display', 'display', NULL, '2026-11-21 06:07:42', '2026-11-21 06:07:42'),
(2, 'Kontroller', 'kontroller', NULL, '2026-11-21 09:22:58', '2026-11-21 09:22:58'),
(3, 'Box Panel', 'box-panel', NULL, '2026-11-22 14:01:45', '2026-11-22 14:01:45'),
(4, 'Kabel', 'kabel', NULL, '2026-11-23 01:28:21', '2026-11-23 01:28:21'),
(5, 'Sensor', 'sensor', NULL, '2026-11-23 01:30:41', '2026-11-23 01:30:41'),
(6, 'Komponen Pasif', 'komponen-pasif', NULL, '2026-11-23 01:33:06', '2026-11-23 01:33:06'),
(7, 'Smart Farming', 'smart-farming', NULL, '2026-11-23 01:58:23', '2026-11-23 01:58:23');

-- --------------------------------------------------------

--
-- Struktur dari tabel `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(255) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2014_10_12_100000_create_password_resets_table', 1),
(2, '2019_12_14_000001_create_personal_access_tokens_table', 1);

-- --------------------------------------------------------

--
-- Struktur dari tabel `orders`
--

CREATE TABLE `orders` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `invoice_number` varchar(100) NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `customer_name` varchar(150) DEFAULT 'Umum',
  `platform` varchar(100) NOT NULL DEFAULT 'Offline Store',
  `payment_method` enum('CASH','CARD','QRIS') NOT NULL DEFAULT 'CASH',
  `numberCard` varchar(100) DEFAULT NULL,
  `subtotal` decimal(15,2) NOT NULL DEFAULT 0.00,
  `discount_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `tax` decimal(15,2) NOT NULL DEFAULT 0.00,
  `supplier_sales_tax` decimal(15,2) NOT NULL DEFAULT 0.00,
  `total_cost` decimal(15,2) NOT NULL DEFAULT 0.00,
  `csr_percentage` decimal(5,2) NOT NULL DEFAULT 0.00,
  `csr_amount` decimal(15,2) NOT NULL DEFAULT 0.00,
  `total_bill` decimal(15,2) NOT NULL DEFAULT 0.00,
  `cash_received` decimal(15,2) DEFAULT 0.00,
  `cash_change` decimal(15,2) DEFAULT 0.00,
  `status` enum('pending','success','canceled') NOT NULL DEFAULT 'success',
  `qris_reference` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `orders`
--

INSERT INTO `orders` (`id`, `invoice_number`, `user_id`, `customer_name`, `platform`, `payment_method`, `numberCard`, `subtotal`, `discount_amount`, `tax`, `supplier_sales_tax`, `total_cost`, `csr_percentage`, `csr_amount`, `total_bill`, `cash_received`, `cash_change`, `status`, `qris_reference`, `created_at`, `updated_at`) VALUES
(1, 'INV-261121-97812692', 1, '587290066487969240', 'Tokopedia', 'CASH', NULL, 88000.00, 0.00, 0.00, 8950.00, 37016.00, 0.00, 0.00, 79050.00, 79050.00, 0.00, 'success', NULL, '2026-11-21 06:15:19', '2026-11-21 06:15:19'),
(2, 'INV-261121-12197298', 1, '587305342919411242', 'Tokopedia', 'CASH', NULL, 388000.00, 0.00, 0.00, 35200.00, 253548.00, 0.00, 0.00, 352800.00, 352800.00, 0.00, 'success', NULL, '2026-11-21 09:27:37', '2026-11-21 09:27:37');

-- --------------------------------------------------------

--
-- Struktur dari tabel `order_cancellation_reports`
--

CREATE TABLE `order_cancellation_reports` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED DEFAULT NULL,
  `invoice_number` varchar(100) NOT NULL,
  `nominal` decimal(15,2) NOT NULL DEFAULT 0.00,
  `berita_acara` text NOT NULL,
  `canceled_by` bigint(20) UNSIGNED DEFAULT NULL,
  `canceled_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `order_details`
--

CREATE TABLE `order_details` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `order_id` bigint(20) UNSIGNED NOT NULL,
  `product_id` bigint(20) UNSIGNED DEFAULT NULL,
  `raw_material_id` bigint(20) UNSIGNED DEFAULT NULL,
  `item_name` varchar(255) DEFAULT NULL,
  `promotion_id` bigint(20) UNSIGNED DEFAULT NULL,
  `quantity` int(11) NOT NULL,
  `cost_product` decimal(15,2) NOT NULL DEFAULT 0.00,
  `price_product` decimal(15,2) NOT NULL,
  `subtotal` decimal(15,2) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `order_details`
--

INSERT INTO `order_details` (`id`, `order_id`, `product_id`, `raw_material_id`, `item_name`, `promotion_id`, `quantity`, `cost_product`, `price_product`, `subtotal`, `created_at`, `updated_at`) VALUES
(1, 1, NULL, 1, 'Lcd TFT 0.96 Inch', NULL, 2, 18508.00, 44000.00, 88000.00, '2026-11-21 06:15:19', '2026-11-21 06:15:19'),
(2, 2, NULL, 2, 'Raspberry PI Pico WIFI', NULL, 2, 126774.00, 194000.00, 388000.00, '2026-11-21 09:27:37', '2026-11-21 09:27:37');

-- --------------------------------------------------------

--
-- Struktur dari tabel `password_resets`
--

CREATE TABLE `password_resets` (
  `email` varchar(255) NOT NULL,
  `token` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) NOT NULL,
  `tokenable_id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `token` varchar(64) NOT NULL,
  `abilities` text DEFAULT NULL,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `created_at`, `updated_at`) VALUES
(1, 'App\\Models\\User', 1, 'pos-token', '4a3da905cb06410ca34a4dcbc61bda6ca91a211a055a76c21d8c52e505516e59', '[\"*\"]', NULL, '2026-11-16 09:55:37', '2026-11-16 09:55:37'),
(2, 'App\\Models\\User', 1, 'pos-token', '97b0cd972f0972b063c298df51721aebbbd273718c5596edd14b3c0166c4e088', '[\"*\"]', NULL, '2026-11-16 09:56:41', '2026-11-16 09:56:41'),
(5, 'App\\Models\\User', 1, 'pos-token', '0128df68895c3f50aa4a92882e0bd670424e862d366517fdbe829b72bfbf75f8', '[\"*\"]', NULL, '2026-11-17 19:49:21', '2026-11-17 19:49:21'),
(10, 'App\\Models\\User', 1, 'pos-token', 'dc15f6c16ba2bc86d7162e72914092a7568465569801b6f69aea52dd87d6d57d', '[\"*\"]', '2026-11-17 20:49:55', '2026-11-17 20:47:37', '2026-11-17 20:49:55'),
(11, 'App\\Models\\User', 1, 'pos-token', '9de13694d91608705d96260df01206f2e9a96b1b1ca862db7d17d68e99575387', '[\"*\"]', '2026-11-18 01:06:25', '2026-11-17 20:52:38', '2026-11-18 01:06:25'),
(12, 'App\\Models\\User', 1, 'pos-token', 'cf6f12e241fbf47d349d52b3a63614a459859346349e26e2920458511c2d4b74', '[\"*\"]', '2026-11-18 02:03:43', '2026-11-18 01:55:08', '2026-11-18 02:03:43');

-- --------------------------------------------------------

--
-- Struktur dari tabel `products`
--

CREATE TABLE `products` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `category_id` bigint(20) UNSIGNED NOT NULL,
  `sku` varchar(100) NOT NULL,
  `title` varchar(255) NOT NULL,
  `unit` varchar(50) NOT NULL DEFAULT 'pcs',
  `product_type` enum('retail','resep') NOT NULL DEFAULT 'retail',
  `cover` varchar(255) DEFAULT NULL,
  `cost_price` decimal(15,2) NOT NULL DEFAULT 0.00,
  `price` decimal(15,2) NOT NULL DEFAULT 0.00,
  `stock` int(11) DEFAULT 0,
  `weight` int(11) DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `products`
--

INSERT INTO `products` (`id`, `category_id`, `sku`, `title`, `unit`, `product_type`, `cover`, `cost_price`, `price`, `stock`, `weight`, `created_at`, `updated_at`) VALUES
(1, 7, 'SKU-IC6KEV', 'Auto Dosing Nutrisi AB mix -Smart Hidroponik', 'box', 'resep', 'https://api.kasir.indorobotika.com/public/storage/products/product_1795399272_S0ou.jpeg', 123100.00, 1500000.00, 0, 0, '2026-11-23 02:01:12', '2026-11-24 01:20:17');

-- --------------------------------------------------------

--
-- Struktur dari tabel `product_prices_platform`
--

CREATE TABLE `product_prices_platform` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `product_id` bigint(20) UNSIGNED NOT NULL,
  `platform_name` varchar(100) NOT NULL,
  `price` decimal(15,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `product_recipes`
--

CREATE TABLE `product_recipes` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `product_id` bigint(20) UNSIGNED NOT NULL,
  `raw_material_id` bigint(20) UNSIGNED NOT NULL,
  `qty_needed` decimal(15,4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `product_recipes`
--

INSERT INTO `product_recipes` (`id`, `product_id`, `raw_material_id`, `qty_needed`) VALUES
(18, 1, 22, 1.0000),
(19, 1, 21, 1.0000),
(20, 1, 20, 4.0000),
(21, 1, 19, 4.0000),
(22, 1, 18, 5.0000),
(23, 1, 15, 2.0000),
(24, 1, 14, 1.0000),
(25, 1, 13, 1.0000),
(26, 1, 37, 5.0000);

-- --------------------------------------------------------

--
-- Struktur dari tabel `promotions`
--

CREATE TABLE `promotions` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `title` varchar(255) NOT NULL,
  `typ_promotion_id` tinyint(1) NOT NULL COMMENT '1=Nominal (Rp), 2=Persen (%)',
  `required` decimal(15,2) NOT NULL DEFAULT 0.00,
  `result` decimal(15,2) NOT NULL DEFAULT 0.00,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `promotions`
--

INSERT INTO `promotions` (`id`, `title`, `typ_promotion_id`, `required`, `result`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Lebaran', 2, 1500000.00, 5.00, 1, '2026-11-21 06:02:22', '2026-11-21 06:02:22');

-- --------------------------------------------------------

--
-- Struktur dari tabel `raw_materials`
--

CREATE TABLE `raw_materials` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `unit` varchar(50) NOT NULL,
  `stock` decimal(15,3) NOT NULL DEFAULT 0.000,
  `min_stock` decimal(15,3) NOT NULL DEFAULT 1.000,
  `cost_price` decimal(15,2) NOT NULL DEFAULT 0.00,
  `is_sellable` tinyint(1) NOT NULL DEFAULT 0,
  `sell_price` decimal(15,2) NOT NULL DEFAULT 0.00,
  `category_id` bigint(20) UNSIGNED DEFAULT NULL,
  `cover` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `raw_materials`
--

INSERT INTO `raw_materials` (`id`, `name`, `unit`, `stock`, `min_stock`, `cost_price`, `is_sellable`, `sell_price`, `category_id`, `cover`, `created_at`, `updated_at`) VALUES
(1, 'Lcd TFT 0.96 Inch', 'pcs', 30.000, 1.000, 18508.00, 1, 44000.00, 1, 'https://api.kasir.indorobotika.com/public/storage/raw_materials/raw_material_1795241513_guQG.png', '2026-11-21 06:07:12', '2026-11-21 06:15:19'),
(2, 'Raspberry PI Pico WIFI', 'pcs', 14.000, 1.000, 126774.00, 1, 194000.00, 2, 'https://api.kasir.indorobotika.com/public/storage/raw_materials/raw_material_1795253185_H84y.jpeg', '2026-11-21 09:26:25', '2026-11-21 09:27:37'),
(3, 'Box Outdoor Waterproof 800 E', 'pcs', 17.000, 1.000, 102000.00, 0, 0.00, NULL, NULL, '2026-11-22 14:02:48', '2026-11-22 14:02:48'),
(4, 'Box Outdoor Waterproof 800 D', 'pcs', 5.000, 1.000, 100000.00, 0, 0.00, NULL, NULL, '2026-11-22 14:03:24', '2026-11-22 14:03:24'),
(5, 'Box Outdoor Waterproof 700 B', 'pcs', 20.000, 1.000, 22500.00, 0, 0.00, NULL, NULL, '2026-11-22 14:04:17', '2026-11-22 14:04:17'),
(6, 'Power Supplay 5V 5A', 'pcs', 22.000, 1.000, 33200.00, 0, 0.00, NULL, NULL, '2026-11-22 14:05:13', '2026-11-22 14:05:13'),
(7, 'Power Supplay 12V 10A', 'pcs', 1.000, 1.000, 64000.00, 0, 0.00, NULL, NULL, '2026-11-22 14:06:08', '2026-11-22 14:06:08'),
(8, 'Arduino Nano 328P Mini USB', 'pcs', 37.000, 1.000, 37200.00, 1, 70000.00, 2, 'https://api.kasir.indorobotika.com/public/storage/raw_materials/raw_material_1795356547_ZY1Z.png', '2026-11-22 14:09:08', '2026-11-22 14:09:08'),
(9, 'Terminal Block 8', 'pcs', 23.000, 1.000, 3500.00, 0, 0.00, NULL, NULL, '2026-11-22 14:09:55', '2026-11-22 14:09:55'),
(10, 'Pin Header', 'pcs', 57.000, 1.000, 1200.00, 0, 0.00, NULL, NULL, '2026-11-22 14:12:55', '2026-11-22 14:12:55'),
(11, 'Relay 3 Channel 5V', 'pcs', 20.000, 1.000, 35000.00, 0, 0.00, NULL, NULL, '2026-11-22 14:14:32', '2026-11-22 14:14:32'),
(12, 'ESP32 Dev Kit 32D', 'pcs', 11.000, 1.000, 78000.00, 1, 115000.00, 2, 'https://api.kasir.indorobotika.com/public/storage/raw_materials/raw_material_1795357278_kLP1.png', '2026-11-22 14:21:18', '2026-11-22 14:21:18'),
(13, 'Kabel AWG 3&4 Jalur', 'pcs', 27.000, 1.000, 5800.00, 0, 0.00, NULL, NULL, '2026-11-23 01:29:50', '2026-11-23 01:29:50'),
(14, 'Sensor TDS V1', 'pcs', 24.000, 1.000, 66000.00, 1, 130000.00, 5, 'https://api.kasir.indorobotika.com/public/storage/raw_materials/raw_material_1795397541_zfsk.png', '2026-11-23 01:32:21', '2026-11-23 01:32:21'),
(15, 'Dioda 1A IN4007', 'pcs', 18.000, 1.000, 1600.00, 0, 0.00, NULL, NULL, '2026-11-23 01:33:42', '2026-11-23 01:33:42'),
(16, 'Arduino Uno R3 SMD', 'pcs', 7.000, 1.000, 72999.00, 1, 100000.00, 2, 'https://api.kasir.indorobotika.com/public/storage/raw_materials/raw_material_1795397711_HULp.png', '2026-11-23 01:34:57', '2026-11-23 01:53:07'),
(17, 'Push Button', 'pcs', 3.000, 1.000, 500.00, 0, 0.00, NULL, NULL, '2026-11-23 01:35:53', '2026-11-23 01:35:53'),
(18, 'Kabel pin Male/Female', 'pcs', 54.000, 1.000, 2500.00, 0, 0.00, NULL, NULL, '2026-11-23 01:37:11', '2026-11-23 01:37:11'),
(19, 'Konnektor selang 4mm ke 8mm', 'pcs', 34.000, 1.000, 500.00, 0, 0.00, NULL, NULL, '2026-11-23 01:37:56', '2026-11-23 01:37:56'),
(20, 'Kabel Pita 10p / 0.5m', 'pcs', 384.000, 1.000, 200.00, 0, 0.00, NULL, NULL, '2026-11-23 01:38:39', '2026-11-23 01:38:39'),
(21, 'Pilot lamp AD16-22S dc 12V', 'pcs', 24.000, 1.000, 4500.00, 0, 0.00, NULL, NULL, '2026-11-23 01:39:50', '2026-11-23 01:39:50'),
(22, 'Pompa Pristaltik DC 5V', 'pcs', 42.000, 1.000, 27500.00, 0, 0.00, NULL, NULL, '2026-11-23 01:40:43', '2026-11-23 01:40:43'),
(23, 'Timah Tenol Solder', 'pcs', 93.000, 1.000, 1500.00, 0, 0.00, NULL, NULL, '2026-11-24 01:03:29', '2026-11-24 01:03:29'),
(24, 'Slongsong Kabel Bakar', 'pcs', 33.000, 1.000, 70.00, 0, 0.00, NULL, NULL, '2026-11-24 01:03:57', '2026-11-24 01:03:57'),
(25, 'Sensor PH - 4502C', 'pcs', 6.000, 1.000, 210000.00, 1, 350000.00, 5, 'https://api.kasir.indorobotika.com/public/storage/raw_materials/raw_material_1795482346_Lo89.png', '2026-11-24 01:05:46', '2026-11-24 01:05:46'),
(26, 'Kabel Buntung Power Supplay', 'pcs', 7.000, 1.000, 9500.00, 0, 0.00, NULL, NULL, '2026-11-24 01:06:30', '2026-11-24 01:06:30'),
(27, 'Kesing Lcd & Keypad 3D Print', 'pcs', 6.000, 1.000, 55000.00, 0, 0.00, NULL, NULL, '2026-11-24 01:08:21', '2026-11-24 01:08:21'),
(28, 'Lcd crisatal 20x4 i2c', 'pcs', 7.000, 1.000, 57000.00, 0, 0.00, NULL, NULL, '2026-11-24 01:09:00', '2026-11-24 01:09:00'),
(29, 'Keypad Timbul 4X4', 'pcs', 8.000, 1.000, 29000.00, 0, 0.00, NULL, NULL, '2026-11-24 01:09:31', '2026-11-24 01:09:31'),
(30, 'I2c Keypad 4X4', 'pcs', 7.000, 1.000, 13500.00, 0, 0.00, NULL, NULL, '2026-11-24 01:10:14', '2026-11-24 01:10:14'),
(31, 'Soket Kabel', 'pcs', 33.000, 1.000, 2000.00, 0, 0.00, NULL, NULL, '2026-11-24 01:12:50', '2026-11-24 01:12:50'),
(32, 'Pcb Smrtfarming', 'pcs', 6.000, 1.000, 40000.00, 0, 0.00, NULL, NULL, '2026-11-24 01:13:25', '2026-11-24 01:13:25'),
(33, 'Bubuk kalibrasi ph4 dan ph7', 'pack', 5.000, 1.000, 6000.00, 0, 0.00, NULL, NULL, '2026-11-24 01:14:01', '2026-11-24 01:14:01'),
(34, 'Kabel Jumper', 'pcs', 29.000, 1.000, 500.00, 0, 0.00, NULL, NULL, '2026-11-24 01:14:38', '2026-11-24 01:14:38'),
(35, 'Akrilik A4', 'pcs', 3.000, 1.000, 16000.00, 0, 0.00, NULL, NULL, '2026-11-24 01:15:14', '2026-11-24 01:15:14'),
(36, 'Baut mur engsel', 'pcs', 12.000, 1.000, 2000.00, 0, 0.00, NULL, NULL, '2026-11-24 01:15:45', '2026-11-24 01:15:45'),
(37, 'Pengikat Ties Tis', 'pcs', 54.000, 1.000, 160.00, 0, 0.00, NULL, NULL, '2026-11-24 01:16:11', '2026-11-24 01:16:11'),
(38, 'Stop Kontak 3 Output', 'pcs', 1.000, 1.000, 45000.00, 0, 0.00, NULL, NULL, '2026-11-24 01:16:39', '2026-11-24 01:16:39'),
(39, 'Lcd TFT 1,8 Inch', 'pcs', 40.000, 1.000, 38000.00, 1, 76000.00, 1, 'https://api.kasir.indorobotika.com/public/storage/raw_materials/raw_material_1795483085_6mxN.png', '2026-11-24 01:18:05', '2026-11-24 01:18:05'),
(40, 'Kabel AWG', 'pcs', 361.000, 1.000, 7.00, 0, 0.00, NULL, NULL, '2026-11-24 01:18:42', '2026-11-24 01:18:42');

-- --------------------------------------------------------

--
-- Struktur dari tabel `settings`
--

CREATE TABLE `settings` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `store_name` varchar(255) NOT NULL DEFAULT 'Toko Sejahtera',
  `location_store` text DEFAULT NULL,
  `contact` varchar(100) DEFAULT NULL,
  `logo_path_url` varchar(255) DEFAULT NULL,
  `qris_path_url` varchar(255) DEFAULT NULL,
  `tax` decimal(5,2) NOT NULL DEFAULT 11.00,
  `csr_percentage` decimal(5,2) NOT NULL DEFAULT 0.00,
  `receipt_width` varchar(20) NOT NULL DEFAULT '58 mm',
  `receipt_footer` varchar(255) NOT NULL DEFAULT 'Terima kasih telah berbelanja',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `settings`
--

INSERT INTO `settings` (`id`, `store_name`, `location_store`, `contact`, `logo_path_url`, `qris_path_url`, `tax`, `csr_percentage`, `receipt_width`, `receipt_footer`, `created_at`, `updated_at`) VALUES
(1, 'Indorobotika', 'Jl. Cisauk, Kab Tangerang, Banten.', '085852108546', 'https://api.kasir.indorobotika.com/public/storage/logos/logo_1795200820_jhf9vS.png', 'https://api.kasir.indorobotika.com/public/storage/payment/qris_1795273343_xx7Tcl.png', 0.00, 2.50, '44 mm', 'Terima kasih telah berbelanja! Cek produk & promo terbaru di: www.indorobotika.com', '2026-11-16 16:52:35', '2026-11-21 15:02:23');

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `name` varchar(255) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('owner','admin','kasir') NOT NULL DEFAULT 'owner',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password`, `role`, `created_at`, `updated_at`) VALUES
(1, 'indorobotika 01', 'indorobotika01@gmail.com', '$2y$10$wKrCr61lmNdYX8JO.Sy3YegnpnqzFwfdsdoaUGCNNafoqT4xCtZt.', 'owner', '2026-11-16 16:52:35', '2026-11-16 16:55:21');

--
-- Indeks untuk tabel yang dibuang
--

--
-- Indeks untuk tabel `cashflows`
--
ALTER TABLE `cashflows`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indeks untuk tabel `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `slug` (`slug`);

--
-- Indeks untuk tabel `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `invoice_number` (`invoice_number`),
  ADD KEY `user_id` (`user_id`);

--
-- Indeks untuk tabel `order_cancellation_reports`
--
ALTER TABLE `order_cancellation_reports`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_order_id` (`order_id`),
  ADD KEY `idx_invoice_number` (`invoice_number`),
  ADD KEY `idx_canceled_by` (`canceled_by`);

--
-- Indeks untuk tabel `order_details`
--
ALTER TABLE `order_details`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `raw_material_id` (`raw_material_id`),
  ADD KEY `promotion_id` (`promotion_id`);

--
-- Indeks untuk tabel `password_resets`
--
ALTER TABLE `password_resets`
  ADD KEY `password_resets_email_index` (`email`);

--
-- Indeks untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`);

--
-- Indeks untuk tabel `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `sku` (`sku`),
  ADD KEY `category_id` (`category_id`);

--
-- Indeks untuk tabel `product_prices_platform`
--
ALTER TABLE `product_prices_platform`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indeks untuk tabel `product_recipes`
--
ALTER TABLE `product_recipes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_id` (`product_id`),
  ADD KEY `raw_material_id` (`raw_material_id`);

--
-- Indeks untuk tabel `promotions`
--
ALTER TABLE `promotions`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `raw_materials`
--
ALTER TABLE `raw_materials`
  ADD PRIMARY KEY (`id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indeks untuk tabel `settings`
--
ALTER TABLE `settings`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `cashflows`
--
ALTER TABLE `cashflows`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `categories`
--
ALTER TABLE `categories`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT untuk tabel `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `orders`
--
ALTER TABLE `orders`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `order_cancellation_reports`
--
ALTER TABLE `order_cancellation_reports`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `order_details`
--
ALTER TABLE `order_details`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT untuk tabel `products`
--
ALTER TABLE `products`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT untuk tabel `product_prices_platform`
--
ALTER TABLE `product_prices_platform`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `product_recipes`
--
ALTER TABLE `product_recipes`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT untuk tabel `promotions`
--
ALTER TABLE `promotions`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT untuk tabel `raw_materials`
--
ALTER TABLE `raw_materials`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=41;

--
-- AUTO_INCREMENT untuk tabel `settings`
--
ALTER TABLE `settings`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT untuk tabel `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `cashflows`
--
ALTER TABLE `cashflows`
  ADD CONSTRAINT `cashflows_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Ketidakleluasaan untuk tabel `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Ketidakleluasaan untuk tabel `order_cancellation_reports`
--
ALTER TABLE `order_cancellation_reports`
  ADD CONSTRAINT `order_cancellation_reports_canceled_by_fk` FOREIGN KEY (`canceled_by`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `order_details`
--
ALTER TABLE `order_details`
  ADD CONSTRAINT `order_details_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_details_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `order_details_ibfk_3` FOREIGN KEY (`promotion_id`) REFERENCES `promotions` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `order_details_ibfk_4` FOREIGN KEY (`raw_material_id`) REFERENCES `raw_materials` (`id`) ON DELETE SET NULL;

--
-- Ketidakleluasaan untuk tabel `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `product_prices_platform`
--
ALTER TABLE `product_prices_platform`
  ADD CONSTRAINT `product_prices_platform_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `product_recipes`
--
ALTER TABLE `product_recipes`
  ADD CONSTRAINT `product_recipes_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `product_recipes_ibfk_2` FOREIGN KEY (`raw_material_id`) REFERENCES `raw_materials` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `raw_materials`
--
ALTER TABLE `raw_materials`
  ADD CONSTRAINT `raw_materials_category_id_fk` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE SET NULL;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
