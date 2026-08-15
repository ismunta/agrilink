-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Aug 15, 2026 at 11:05 AM
-- Server version: 8.0.30
-- PHP Version: 8.3.30

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `agrilink`
--

-- --------------------------------------------------------

--
-- Table structure for table `buyer_profiles`
--

CREATE TABLE `buyer_profiles` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `phone` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `company_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `region` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `address` text COLLATE utf8mb4_unicode_ci,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `buyer_profiles`
--

INSERT INTO `buyer_profiles` (`id`, `user_id`, `phone`, `company_name`, `region`, `address`, `created_at`, `updated_at`) VALUES
(1, 7, '+233 24 987 6543', 'Addo Trading Co.', 'Greater Accra', 'Accra Industrial Area', '2026-08-14 11:23:42', '2026-08-14 11:23:42'),
(2, 8, '+233 20 876 5432', 'Mensah Foods Ltd', 'Ashanti', 'Kumasi Adum', '2026-08-14 11:23:43', '2026-08-14 11:23:43'),
(3, 9, '+233 50 765 4321', 'Osei Agro Products', 'Eastern', 'Koforidua', '2026-08-14 11:23:43', '2026-08-14 11:23:43'),
(4, 10, '+233 55 654 3210', 'Owusu Ventures', 'Central', 'Cape Coast', '2026-08-14 11:23:43', '2026-08-14 11:23:43'),
(5, 11, '+233 24 543 2109', 'Agyeman Exporters', 'Western', 'Takoradi', '2026-08-14 11:23:44', '2026-08-14 11:23:44');

-- --------------------------------------------------------

--
-- Table structure for table `cache`
--

CREATE TABLE `cache` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `value` mediumtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cache`
--

INSERT INTO `cache` (`key`, `value`, `expiration`) VALUES
('agrilink-cache-5c785c036466adea360111aa28563bfd556b5fba', 'i:1;', 1786707714),
('agrilink-cache-5c785c036466adea360111aa28563bfd556b5fba:timer', 'i:1786707714;', 1786707714);

-- --------------------------------------------------------

--
-- Table structure for table `cache_locks`
--

CREATE TABLE `cache_locks` (
  `key` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `owner` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expiration` bigint NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `commodities`
--

CREATE TABLE `commodities` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `commodities`
--

INSERT INTO `commodities` (`id`, `name`, `description`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'Cassava', 'Starchy root vegetable, staple food in Ghana', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(2, 'Yam', 'Tuber crop, important for food security', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(3, 'Plantain', 'Cooking banana, widely consumed', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(4, 'Maize', 'Corn, major cereal crop', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(5, 'Rice', 'Staple cereal grain', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(6, 'Cocoa Beans', 'Cash crop for chocolate production', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(7, 'Coffee Beans', 'Cash crop for coffee production', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(8, 'Shea Nuts', 'Used for shea butter production', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(9, 'Oil Palm', 'Source of palm oil', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(10, 'Tomatoes', 'Popular vegetable crop', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(11, 'Onions', 'Essential cooking ingredient', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(12, 'Peppers', 'Hot and sweet varieties', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(13, 'Okra', 'Popular vegetable', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(14, 'Eggplant', 'Nightshade vegetable', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(15, 'Groundnuts', 'Peanuts, protein-rich legume', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(16, 'Soybeans', 'Protein-rich legume', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(17, 'Cowpeas', 'Black-eyed peas, protein source', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(18, 'Bambara Beans', 'Traditional legume', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(19, 'Mangoes', 'Tropical fruit', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(20, 'Pineapples', 'Export fruit crop', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(21, 'Pawpaw', 'Papaya, tropical fruit', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(22, 'Bananas', 'Popular fruit', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(23, 'Oranges', 'Citrus fruit', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(24, 'Watermelon', 'Refreshing fruit', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(25, 'Coconut', 'Versatile palm fruit', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(26, 'Cashew Nuts', 'Export cash crop', 1, '2026-08-14 11:23:38', '2026-08-14 11:23:38');

-- --------------------------------------------------------

--
-- Table structure for table `enquiries`
--

CREATE TABLE `enquiries` (
  `id` bigint UNSIGNED NOT NULL,
  `listing_id` bigint UNSIGNED NOT NULL,
  `buyer_id` bigint UNSIGNED NOT NULL,
  `farmer_id` bigint UNSIGNED NOT NULL,
  `message` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact_preference` enum('phone','email','both') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'both',
  `status` enum('pending','responded','closed') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `enquiries`
--

INSERT INTO `enquiries` (`id`, `listing_id`, `buyer_id`, `farmer_id`, `message`, `contact_preference`, `status`, `created_at`, `updated_at`) VALUES
(1, 8, 1, 3, 'Iure non amet quasi. Tenetur facere earum harum iusto dolorem asperiores. Harum a et et est blanditiis deserunt sunt dolores. Totam consequuntur reiciendis soluta et nostrum.', 'phone', 'responded', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(2, 10, 1, 5, 'Et eligendi nemo repudiandae dolorum quasi. Doloribus enim laboriosam non commodi quia sapiente dolores. Officiis fugit voluptatem odio delectus non facilis. Laborum quaerat vel deleniti est.', 'both', 'responded', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(3, 6, 5, 1, 'Porro qui fugit laboriosam ea. Aut eum ab est molestiae. Aut ab enim velit aut inventore sunt. Illum ipsum eaque dolore rerum ut.', 'email', 'pending', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(4, 20, 4, 5, 'Repellendus culpa ex delectus sint consequatur. Natus laboriosam voluptatem cumque inventore minus corrupti ad ea. Porro ad sit nam accusantium voluptatum qui.', 'phone', 'closed', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(5, 12, 5, 2, 'At veritatis nihil dolores reiciendis. Voluptatibus iusto cum consequatur. Omnis qui aperiam ab quas officia beatae. Autem consectetur ut corrupti dolorem commodi tempore quam. Aperiam itaque quibusdam cumque delectus et iure consequatur.', 'both', 'pending', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(6, 2, 5, 2, 'Velit quas id rerum mollitia. Aperiam quasi aut accusantium ut laboriosam reiciendis autem. Voluptas omnis cumque nam quo nesciunt possimus fugit.', 'email', 'pending', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(7, 1, 3, 1, 'Ut quo nemo est nihil vel ex. Consequatur assumenda sint porro quod aut molestiae. Rem accusantium aliquid provident error. Amet ab assumenda aut.', 'phone', 'responded', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(8, 14, 2, 4, 'Nobis commodi magnam quo similique quia. Cupiditate asperiores sequi sit sed neque nisi. Adipisci sit consequatur soluta magnam rem quos. Vero qui occaecati est cum pariatur eveniet.', 'email', 'responded', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(9, 17, 3, 2, 'Expedita quia ut quos voluptatem voluptas aliquam corporis. Ipsum cum consequatur officia temporibus sit labore. Sit temporibus dolor alias odit animi velit. Quia aspernatur quaerat cumque.', 'phone', 'pending', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(10, 15, 1, 5, 'Possimus voluptas sed maxime eum animi odit. Et qui et repellendus consectetur nesciunt consequuntur ea. Placeat nam et exercitationem maiores beatae explicabo explicabo.', 'both', 'closed', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(11, 4, 5, 4, 'Ut ut harum qui totam non quibusdam. Nobis explicabo a non qui libero. Debitis assumenda tenetur temporibus tempore quasi repellendus. Et necessitatibus ipsam non dolorem sit quo.', 'phone', 'closed', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(12, 16, 4, 1, 'Id molestias illo error tenetur molestiae. Aliquam et doloremque quisquam dicta iusto corrupti.', 'email', 'responded', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(13, 11, 1, 1, 'Sunt voluptatem eos esse quidem libero esse et. Dolorem rerum omnis doloribus veritatis est. Qui rerum illum qui id.', 'email', 'pending', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(14, 18, 1, 3, 'Ratione laboriosam occaecati nulla. Fugiat numquam cumque architecto enim aut ea.', 'both', 'closed', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(15, 7, 4, 2, 'Unde natus in qui blanditiis molestias corrupti. Dolor deserunt dolorem ipsa quidem impedit necessitatibus labore praesentium. Est ut esse reiciendis aut eligendi dolore provident beatae. Aut aut soluta laudantium voluptas non qui.', 'email', 'responded', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(16, 3, 2, 3, 'Suscipit earum aut sapiente ipsa optio. Quo ut deserunt in eos. Architecto velit voluptates distinctio aut qui id.', 'email', 'responded', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(17, 9, 4, 4, 'Iusto libero sit sit magni voluptatum. Consequatur adipisci perspiciatis fugiat consequatur similique. Consequatur alias aliquam sequi odio.', 'both', 'pending', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(18, 5, 1, 5, 'Amet omnis vel iste rem laboriosam sint consequatur. Commodi dolore quos dolores sed rerum tenetur ducimus molestiae. Veniam qui deleniti corporis rerum sint sit.', 'phone', 'pending', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(19, 19, 2, 4, 'Quod voluptatibus aperiam quod quam. Dolore eius velit suscipit delectus. Voluptatem optio enim nesciunt qui cupiditate.', 'both', 'responded', '2026-08-14 11:23:46', '2026-08-14 11:23:46'),
(20, 13, 3, 3, 'Ab quia et illum voluptatem. Labore consequatur qui accusamus est ab suscipit iste. Maxime itaque facere incidunt sed. Magni ut molestiae sit non assumenda.', 'email', 'responded', '2026-08-14 11:23:46', '2026-08-14 11:23:46');

-- --------------------------------------------------------

--
-- Table structure for table `failed_jobs`
--

CREATE TABLE `failed_jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `uuid` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `connection` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `exception` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `failed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `farmer_profiles`
--

CREATE TABLE `farmer_profiles` (
  `id` bigint UNSIGNED NOT NULL,
  `user_id` bigint UNSIGNED NOT NULL,
  `phone` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `region` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `district` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `farm_name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `farm_size` decimal(10,2) DEFAULT NULL,
  `farm_size_unit` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `farmer_profiles`
--

INSERT INTO `farmer_profiles` (`id`, `user_id`, `phone`, `region`, `district`, `farm_name`, `farm_size`, `farm_size_unit`, `created_at`, `updated_at`) VALUES
(1, 2, '+233 24 123 4567', 'Ashanti', 'Kumasi', 'Mensah Farms', 15.50, 'acres', '2026-08-14 11:23:39', '2026-08-14 11:23:39'),
(2, 3, '+233 20 234 5678', 'Eastern', 'Koforidua', 'Ofori Plantations', 8.00, 'acres', '2026-08-14 11:23:39', '2026-08-14 11:23:39'),
(3, 4, '+233 50 345 6789', 'Brong-Ahafo', 'Sunyani', 'Asante Agro', 22.30, 'acres', '2026-08-14 11:23:41', '2026-08-14 11:23:41'),
(4, 5, '+233 55 456 7890', 'Central', 'Cape Coast', 'Boateng Gardens', 12.00, 'acres', '2026-08-14 11:23:41', '2026-08-14 11:23:41'),
(5, 6, '+233 24 567 8901', 'Volta', 'Ho', 'Darko Farms', 18.70, 'acres', '2026-08-14 11:23:42', '2026-08-14 11:23:42');

-- --------------------------------------------------------

--
-- Table structure for table `jobs`
--

CREATE TABLE `jobs` (
  `id` bigint UNSIGNED NOT NULL,
  `queue` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `attempts` smallint UNSIGNED NOT NULL,
  `reserved_at` int UNSIGNED DEFAULT NULL,
  `available_at` int UNSIGNED NOT NULL,
  `created_at` int UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `job_batches`
--

CREATE TABLE `job_batches` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `total_jobs` int NOT NULL,
  `pending_jobs` int NOT NULL,
  `failed_jobs` int NOT NULL,
  `failed_job_ids` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `options` mediumtext COLLATE utf8mb4_unicode_ci,
  `cancelled_at` int DEFAULT NULL,
  `created_at` int NOT NULL,
  `finished_at` int DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `market_prices`
--

CREATE TABLE `market_prices` (
  `id` bigint UNSIGNED NOT NULL,
  `commodity_id` bigint UNSIGNED NOT NULL,
  `market` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price_unit` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'kg',
  `price_date` date NOT NULL,
  `source` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `region` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `market_prices`
--

INSERT INTO `market_prices` (`id`, `commodity_id`, `market`, `price_unit`, `price_date`, `source`, `created_at`, `updated_at`, `region`, `price_type`, `price`) VALUES
(1, 14, 'Accra Central Market', 'kg', '2026-06-12', 'Lockman Ltd', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'wholesale', 3161.95),
(2, 14, 'Accra Central Market', 'kg', '2026-05-16', 'Boyle Inc', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'retail', 514.75),
(3, 14, 'Kumasi Central Market', 'kg', '2026-06-16', 'Bins, Carter and Fisher', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'wholesale', 902.48),
(4, 14, 'Kumasi Central Market', 'kg', '2026-06-11', 'Hills-Balistreri', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'retail', 1561.86),
(5, 14, 'Tamale Market', 'kg', '2026-06-09', 'Stanton, Baumbach and Lehner', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'wholesale', 1671.96),
(6, 14, 'Tamale Market', 'kg', '2026-06-05', 'Champlin, Kovacek and Green', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'retail', 6653.96),
(7, 14, 'Takoradi Market', 'kg', '2026-07-09', 'Turcotte-Wolf', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'wholesale', 124.98),
(8, 14, 'Takoradi Market', 'kg', '2026-08-07', 'Murphy PLC', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'retail', 2129.20),
(9, 14, 'Sunyani Market', 'kg', '2026-05-27', 'Howell, Lueilwitz and Doyle', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'wholesale', 745.23),
(10, 14, 'Sunyani Market', 'kg', '2026-08-04', 'Yundt, Steuber and Klein', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'retail', 382.13),
(11, 14, 'Ho Market', 'kg', '2026-06-12', 'Thompson-Wilkinson', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'wholesale', 3677.78),
(12, 14, 'Ho Market', 'kg', '2026-05-21', 'Runolfsdottir, Effertz and Heller', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'retail', 2747.79),
(13, 14, 'Bolgatanga Market', 'kg', '2026-06-04', 'Gleichner-Gorczany', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'wholesale', 2506.22),
(14, 14, 'Bolgatanga Market', 'kg', '2026-07-11', 'Runolfsdottir Inc', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'retail', 1985.85),
(15, 14, 'Wa Market', 'kg', '2026-05-29', 'Torphy-Hyatt', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'wholesale', 1558.64),
(16, 14, 'Wa Market', 'kg', '2026-05-20', 'Ritchie, Mitchell and O\'Hara', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'retail', 1659.80),
(17, 14, 'Cape Coast Market', 'kg', '2026-08-09', 'Muller-Schinner', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'wholesale', 1015.39),
(18, 14, 'Cape Coast Market', 'kg', '2026-06-22', 'Johnson and Sons', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'retail', 3343.27),
(19, 5, 'Accra Central Market', 'kg', '2026-07-10', 'Bode-Terry', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'wholesale', 1172.45),
(20, 5, 'Accra Central Market', 'kg', '2026-08-02', 'Connelly Ltd', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'retail', 6207.21),
(21, 5, 'Kumasi Central Market', 'kg', '2026-06-30', 'Wunsch LLC', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'wholesale', 1214.06),
(22, 5, 'Kumasi Central Market', 'kg', '2026-07-08', 'Trantow, Metz and Kling', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'retail', 521.55),
(23, 5, 'Tamale Market', 'kg', '2026-06-27', 'Prosacco-Mohr', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'wholesale', 2499.98),
(24, 5, 'Tamale Market', 'kg', '2026-06-19', 'Schmitt, Stroman and Veum', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'retail', 182.26),
(25, 5, 'Takoradi Market', 'kg', '2026-07-15', 'Stroman, Pagac and Fritsch', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'wholesale', 1170.51),
(26, 5, 'Takoradi Market', 'kg', '2026-08-04', 'Terry, Little and Christiansen', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'retail', 2233.91),
(27, 5, 'Sunyani Market', 'kg', '2026-08-11', 'Fay-O\'Keefe', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'wholesale', 3413.59),
(28, 5, 'Sunyani Market', 'kg', '2026-06-19', 'Schinner, Larkin and Kling', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'retail', 1435.97),
(29, 5, 'Ho Market', 'kg', '2026-07-10', 'Bosco Group', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'wholesale', 1568.39),
(30, 5, 'Ho Market', 'kg', '2026-05-22', 'Yundt-Harvey', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'retail', 1927.17),
(31, 5, 'Bolgatanga Market', 'kg', '2026-06-03', 'Lemke, Denesik and Gleason', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'wholesale', 3877.81),
(32, 5, 'Bolgatanga Market', 'kg', '2026-07-20', 'Douglas, Macejkovic and Connelly', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'retail', 4291.90),
(33, 5, 'Wa Market', 'kg', '2026-08-11', 'Renner Group', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'wholesale', 3337.08),
(34, 5, 'Wa Market', 'kg', '2026-05-30', 'Hills-Schamberger', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'retail', 573.65),
(35, 5, 'Cape Coast Market', 'kg', '2026-08-13', 'Rau, Sawayn and Witting', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'wholesale', 2332.79),
(36, 5, 'Cape Coast Market', 'kg', '2026-06-22', 'Okuneva Group', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'retail', 2210.61),
(37, 19, 'Accra Central Market', 'kg', '2026-07-09', 'Kemmer, Volkman and Wilderman', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'wholesale', 539.40),
(38, 19, 'Accra Central Market', 'kg', '2026-06-10', 'Jacobs LLC', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'retail', 4777.19),
(39, 19, 'Kumasi Central Market', 'kg', '2026-07-30', 'Kling, Auer and Fay', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'wholesale', 1059.60),
(40, 19, 'Kumasi Central Market', 'kg', '2026-06-02', 'Abshire Ltd', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'retail', 574.02),
(41, 19, 'Tamale Market', 'kg', '2026-07-01', 'Schmeler Ltd', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'wholesale', 3064.02),
(42, 19, 'Tamale Market', 'kg', '2026-06-08', 'Bailey, Hermiston and O\'Kon', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'retail', 6163.38),
(43, 19, 'Takoradi Market', 'kg', '2026-06-22', 'Feeney-Wintheiser', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'wholesale', 3832.09),
(44, 19, 'Takoradi Market', 'kg', '2026-08-13', 'Heller, Bogisich and Bayer', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'retail', 3512.23),
(45, 19, 'Sunyani Market', 'kg', '2026-08-02', 'Blanda Inc', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'wholesale', 159.50),
(46, 19, 'Sunyani Market', 'kg', '2026-07-20', 'Cummings-Toy', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'retail', 4069.82),
(47, 19, 'Ho Market', 'kg', '2026-06-01', 'Farrell, Howell and Kuhic', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'wholesale', 607.41),
(48, 19, 'Ho Market', 'kg', '2026-06-03', 'Braun-Considine', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'retail', 6851.19),
(49, 19, 'Bolgatanga Market', 'kg', '2026-07-13', 'McClure, Greenholt and Wolf', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'wholesale', 2965.57),
(50, 19, 'Bolgatanga Market', 'kg', '2026-06-16', 'Hills-Vandervort', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'retail', 3026.93),
(51, 19, 'Wa Market', 'kg', '2026-07-09', 'Cassin Inc', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'wholesale', 426.36),
(52, 19, 'Wa Market', 'kg', '2026-08-01', 'Ledner and Sons', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'retail', 4756.13),
(53, 19, 'Cape Coast Market', 'kg', '2026-06-29', 'Weber-Hill', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'wholesale', 2766.98),
(54, 19, 'Cape Coast Market', 'kg', '2026-08-10', 'Mohr, Will and Bartoletti', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'retail', 3560.84),
(55, 8, 'Accra Central Market', 'kg', '2026-07-23', 'Raynor-Farrell', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'wholesale', 3577.92),
(56, 8, 'Accra Central Market', 'kg', '2026-06-20', 'Hoeger, Breitenberg and Mills', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'retail', 514.44),
(57, 8, 'Kumasi Central Market', 'kg', '2026-08-11', 'Homenick, Bernhard and Schoen', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'wholesale', 3051.18),
(58, 8, 'Kumasi Central Market', 'kg', '2026-07-28', 'Schumm, Johns and Green', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'retail', 812.80),
(59, 8, 'Tamale Market', 'kg', '2026-07-01', 'Crooks, Parisian and Haley', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'wholesale', 3499.95),
(60, 8, 'Tamale Market', 'kg', '2026-08-03', 'Ondricka-Sauer', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'retail', 2970.19),
(61, 8, 'Takoradi Market', 'kg', '2026-08-04', 'O\'Reilly-Lindgren', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'wholesale', 2849.73),
(62, 8, 'Takoradi Market', 'kg', '2026-05-19', 'Dickens PLC', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'retail', 2713.90),
(63, 8, 'Sunyani Market', 'kg', '2026-06-27', 'Hessel, Sauer and Hickle', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'wholesale', 3862.71),
(64, 8, 'Sunyani Market', 'kg', '2026-05-20', 'Satterfield, Schaefer and Hegmann', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'retail', 6160.47),
(65, 8, 'Ho Market', 'kg', '2026-05-24', 'Price Ltd', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'wholesale', 3454.75),
(66, 8, 'Ho Market', 'kg', '2026-07-10', 'Howe, Runolfsson and Auer', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'retail', 4093.62),
(67, 8, 'Bolgatanga Market', 'kg', '2026-08-04', 'Funk-Orn', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'wholesale', 1179.55),
(68, 8, 'Bolgatanga Market', 'kg', '2026-05-23', 'Waters, Cummings and Will', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'retail', 5223.84),
(69, 8, 'Wa Market', 'kg', '2026-05-22', 'Schaden, Koch and Gulgowski', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'wholesale', 1370.97),
(70, 8, 'Wa Market', 'kg', '2026-06-29', 'Hansen-Collier', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'retail', 5231.38),
(71, 8, 'Cape Coast Market', 'kg', '2026-08-05', 'Ullrich, Dietrich and Price', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'wholesale', 3317.87),
(72, 8, 'Cape Coast Market', 'kg', '2026-06-28', 'Frami and Sons', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'retail', 627.25),
(73, 22, 'Accra Central Market', 'kg', '2026-07-17', 'Huels LLC', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'wholesale', 2754.27),
(74, 22, 'Accra Central Market', 'kg', '2026-08-09', 'Monahan-Macejkovic', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'retail', 611.22),
(75, 22, 'Kumasi Central Market', 'kg', '2026-06-24', 'McKenzie and Sons', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'wholesale', 3333.23),
(76, 22, 'Kumasi Central Market', 'kg', '2026-06-15', 'Torphy-Marks', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'retail', 5109.55),
(77, 22, 'Tamale Market', 'kg', '2026-05-23', 'Nolan Group', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'wholesale', 552.43),
(78, 22, 'Tamale Market', 'kg', '2026-06-02', 'Moore LLC', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'retail', 4579.77),
(79, 22, 'Takoradi Market', 'kg', '2026-05-18', 'Schowalter Inc', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'wholesale', 2155.46),
(80, 22, 'Takoradi Market', 'kg', '2026-06-19', 'Nikolaus, Keeling and Balistreri', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'retail', 1327.27),
(81, 22, 'Sunyani Market', 'kg', '2026-06-22', 'Wintheiser-Nader', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'wholesale', 3100.92),
(82, 22, 'Sunyani Market', 'kg', '2026-07-31', 'Hodkiewicz Ltd', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'retail', 2199.44),
(83, 22, 'Ho Market', 'kg', '2026-05-31', 'Bartoletti Group', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'wholesale', 3751.25),
(84, 22, 'Ho Market', 'kg', '2026-05-26', 'Steuber, Ledner and Hills', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'retail', 2064.19),
(85, 22, 'Bolgatanga Market', 'kg', '2026-08-01', 'Smith, Reichert and Feest', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'wholesale', 2111.45),
(86, 22, 'Bolgatanga Market', 'kg', '2026-05-26', 'Mante, Anderson and Hermiston', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'retail', 129.01),
(87, 22, 'Wa Market', 'kg', '2026-07-31', 'Hackett PLC', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'wholesale', 756.55),
(88, 22, 'Wa Market', 'kg', '2026-07-04', 'Lemke Inc', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'retail', 2378.39),
(89, 22, 'Cape Coast Market', 'kg', '2026-06-21', 'Rosenbaum, O\'Keefe and Rodriguez', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'wholesale', 3597.16),
(90, 22, 'Cape Coast Market', 'kg', '2026-05-26', 'Jacobs-Medhurst', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'retail', 4545.05),
(91, 2, 'Accra Central Market', 'kg', '2026-07-15', 'O\'Keefe-Huels', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'wholesale', 1257.06),
(92, 2, 'Accra Central Market', 'kg', '2026-05-20', 'Vandervort Group', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Greater Accra', 'retail', 5927.63),
(93, 2, 'Kumasi Central Market', 'kg', '2026-07-03', 'Aufderhar-Hackett', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'wholesale', 460.72),
(94, 2, 'Kumasi Central Market', 'kg', '2026-06-11', 'Corkery-Mertz', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Ashanti', 'retail', 3200.73),
(95, 2, 'Tamale Market', 'kg', '2026-07-14', 'Braun and Sons', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'wholesale', 605.93),
(96, 2, 'Tamale Market', 'kg', '2026-06-21', 'Hyatt-Leannon', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Northern', 'retail', 1699.50),
(97, 2, 'Takoradi Market', 'kg', '2026-08-06', 'Langosh, Cole and Rosenbaum', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'wholesale', 3921.85),
(98, 2, 'Takoradi Market', 'kg', '2026-07-06', 'Zemlak-Koss', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Western', 'retail', 1183.00),
(99, 2, 'Sunyani Market', 'kg', '2026-05-17', 'Walter-Strosin', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'wholesale', 1552.67),
(100, 2, 'Sunyani Market', 'kg', '2026-07-23', 'Hackett, Baumbach and Monahan', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Brong-Ahafo', 'retail', 3440.34),
(101, 2, 'Ho Market', 'kg', '2026-05-29', 'Parisian, Mann and Donnelly', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'wholesale', 1467.84),
(102, 2, 'Ho Market', 'kg', '2026-06-30', 'Bode LLC', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Volta', 'retail', 4303.57),
(103, 2, 'Bolgatanga Market', 'kg', '2026-07-13', 'Gislason Group', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'wholesale', 3568.00),
(104, 2, 'Bolgatanga Market', 'kg', '2026-08-08', 'Rosenbaum, Kohler and Rosenbaum', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper East', 'retail', 2290.76),
(105, 2, 'Wa Market', 'kg', '2026-05-21', 'Hand Inc', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'wholesale', 2644.84),
(106, 2, 'Wa Market', 'kg', '2026-06-19', 'Wuckert Inc', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Upper West', 'retail', 4864.39),
(107, 2, 'Cape Coast Market', 'kg', '2026-06-03', 'Harris-Krajcik', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'wholesale', 2533.55),
(108, 2, 'Cape Coast Market', 'kg', '2026-07-04', 'Herman, Hermiston and Quigley', '2026-08-14 11:23:46', '2026-08-14 11:23:46', 'Central', 'retail', 2931.98);

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int UNSIGNED NOT NULL,
  `migration` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `batch` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '0001_01_01_000000_create_users_table', 1),
(2, '0001_01_01_000001_create_cache_table', 1),
(3, '0001_01_01_000002_create_jobs_table', 1),
(4, '2026_08_13_130452_create_personal_access_tokens_table', 1),
(5, '2026_08_13_131231_add_role_to_users_table', 1),
(6, '2026_08_13_131243_create_farmer_profiles_table', 1),
(7, '2026_08_13_131244_create_buyer_profiles_table', 1),
(8, '2026_08_13_131245_create_commodities_table', 1),
(9, '2026_08_13_131246_create_produce_listings_table', 1),
(10, '2026_08_13_131247_create_market_prices_table', 1),
(11, '2026_08_13_131248_create_enquiries_table', 1),
(12, '2026_08_13_150000_restructure_market_prices_table', 1),
(13, '2026_08_13_160000_update_enquiry_statuses_table', 1),
(14, '2026_08_13_170000_add_is_active_to_users_table', 1),
(15, '2026_08_13_170000_add_unique_index_to_profile_user_id_table', 1);

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_tokens`
--

CREATE TABLE `password_reset_tokens` (
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `personal_access_tokens`
--

CREATE TABLE `personal_access_tokens` (
  `id` bigint UNSIGNED NOT NULL,
  `tokenable_type` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tokenable_id` bigint UNSIGNED NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `token` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `abilities` text COLLATE utf8mb4_unicode_ci,
  `last_used_at` timestamp NULL DEFAULT NULL,
  `expires_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `personal_access_tokens`
--

INSERT INTO `personal_access_tokens` (`id`, `tokenable_type`, `tokenable_id`, `name`, `token`, `abilities`, `last_used_at`, `expires_at`, `created_at`, `updated_at`) VALUES
(1, 'App\\Models\\User', 1, 'auth-token', '6f781b184fcb14cc66a5e99ec64e7d36c54c6a92730d147bb84e0758e860382d', '[\"*\"]', '2026-08-14 17:29:31', NULL, '2026-08-14 11:40:57', '2026-08-14 17:29:31');

-- --------------------------------------------------------

--
-- Table structure for table `produce_listings`
--

CREATE TABLE `produce_listings` (
  `id` bigint UNSIGNED NOT NULL,
  `farmer_id` bigint UNSIGNED NOT NULL,
  `commodity_id` bigint UNSIGNED NOT NULL,
  `title` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `quantity` decimal(10,2) NOT NULL,
  `unit` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `price_per_unit` decimal(10,2) NOT NULL,
  `region` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `district` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` enum('available','sold','deleted') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'available',
  `available_until` date DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `produce_listings`
--

INSERT INTO `produce_listings` (`id`, `farmer_id`, `commodity_id`, `title`, `description`, `quantity`, `unit`, `price_per_unit`, `region`, `district`, `status`, `available_until`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'Seeded listing 1 — Cassava', 'Demo listing of fresh Cassava.', 110.00, 'kg', 11.00, 'Ashanti', 'Kumasi', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(2, 2, 2, 'Seeded listing 2 — Yam', 'Demo listing of fresh Yam.', 120.00, 'kg', 12.00, 'Eastern', 'Koforidua', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(3, 3, 3, 'Seeded listing 3 — Plantain', 'Demo listing of fresh Plantain.', 130.00, 'kg', 13.00, 'Brong-Ahafo', 'Sunyani', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(4, 4, 4, 'Seeded listing 4 — Maize', 'Demo listing of fresh Maize.', 140.00, 'kg', 14.00, 'Central', 'Cape Coast', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(5, 5, 5, 'Seeded listing 5 — Rice', 'Demo listing of fresh Rice.', 150.00, 'kg', 15.00, 'Volta', 'Ho', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(6, 1, 6, 'Seeded listing 6 — Cocoa Beans', 'Demo listing of fresh Cocoa Beans.', 160.00, 'kg', 16.00, 'Ashanti', 'Kumasi', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(7, 2, 7, 'Seeded listing 7 — Coffee Beans', 'Demo listing of fresh Coffee Beans.', 170.00, 'kg', 17.00, 'Eastern', 'Koforidua', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(8, 3, 8, 'Seeded listing 8 — Shea Nuts', 'Demo listing of fresh Shea Nuts.', 180.00, 'kg', 18.00, 'Brong-Ahafo', 'Sunyani', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(9, 4, 9, 'Seeded listing 9 — Oil Palm', 'Demo listing of fresh Oil Palm.', 190.00, 'kg', 19.00, 'Central', 'Cape Coast', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(10, 5, 10, 'Seeded listing 10 — Tomatoes', 'Demo listing of fresh Tomatoes.', 200.00, 'kg', 20.00, 'Volta', 'Ho', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(11, 1, 11, 'Seeded listing 11 — Onions', 'Demo listing of fresh Onions.', 210.00, 'kg', 21.00, 'Ashanti', 'Kumasi', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(12, 2, 12, 'Seeded listing 12 — Peppers', 'Demo listing of fresh Peppers.', 220.00, 'kg', 22.00, 'Eastern', 'Koforidua', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(13, 3, 13, 'Seeded listing 13 — Okra', 'Demo listing of fresh Okra.', 230.00, 'kg', 23.00, 'Brong-Ahafo', 'Sunyani', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(14, 4, 14, 'Seeded listing 14 — Eggplant', 'Demo listing of fresh Eggplant.', 240.00, 'kg', 24.00, 'Central', 'Cape Coast', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(15, 5, 15, 'Seeded listing 15 — Groundnuts', 'Demo listing of fresh Groundnuts.', 250.00, 'kg', 25.00, 'Volta', 'Ho', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(16, 1, 16, 'Seeded listing 16 — Soybeans', 'Demo listing of fresh Soybeans.', 260.00, 'kg', 26.00, 'Ashanti', 'Kumasi', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(17, 2, 17, 'Seeded listing 17 — Cowpeas', 'Demo listing of fresh Cowpeas.', 270.00, 'kg', 27.00, 'Eastern', 'Koforidua', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(18, 3, 18, 'Seeded listing 18 — Bambara Beans', 'Demo listing of fresh Bambara Beans.', 280.00, 'kg', 28.00, 'Brong-Ahafo', 'Sunyani', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(19, 4, 19, 'Seeded listing 19 — Mangoes', 'Demo listing of fresh Mangoes.', 290.00, 'kg', 29.00, 'Central', 'Cape Coast', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44'),
(20, 5, 20, 'Seeded listing 20 — Pineapples', 'Demo listing of fresh Pineapples.', 300.00, 'kg', 30.00, 'Volta', 'Ho', 'available', '2026-09-13', '2026-08-14 11:23:44', '2026-08-14 11:23:44');

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `user_id` bigint UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_agent` text COLLATE utf8mb4_unicode_ci,
  `payload` longtext COLLATE utf8mb4_unicode_ci NOT NULL,
  `last_activity` int NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` bigint UNSIGNED NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('farmer','buyer','admin') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'farmer',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `password` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remember_token` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `role`, `is_active`, `email_verified_at`, `password`, `remember_token`, `created_at`, `updated_at`) VALUES
(1, 'Admin User', 'admin@agrilink.gh', 'admin', 1, NULL, '$2y$12$a2WB0EOjZQrC1Q9eQrBSsO15hTxgTSmtg7b3Pn0zxOm3uk2Y567sa', NULL, '2026-08-14 11:23:38', '2026-08-14 11:23:38'),
(2, 'Kwame Mensah', 'kwame@example.com', 'farmer', 1, NULL, '$2y$12$v1.5rOh7X8FEYKhGiOK16eps3PacqxFAIyP2WuLdFqd79QyRp44k2', NULL, '2026-08-14 11:23:39', '2026-08-14 11:23:39'),
(3, 'Ama Ofori', 'ama@example.com', 'farmer', 1, NULL, '$2y$12$kAHf9uxQDtvyPHgqcztAxeN1FUb42Bw5kfZTPKwHK7vMHNuOjxFuC', NULL, '2026-08-14 11:23:39', '2026-08-14 11:23:39'),
(4, 'Kojo Asante', 'kojo@example.com', 'farmer', 1, NULL, '$2y$12$ElOFLTPRbXQV32p9h2OzUO4haY28sAXJBFSwPkWlkta9KPCq9yYT.', NULL, '2026-08-14 11:23:41', '2026-08-14 11:23:41'),
(5, 'Abena Boateng', 'abena@example.com', 'farmer', 1, NULL, '$2y$12$eWez7LdHk8ZWPAbaEMSrj.sDjs4H6lLIsXpEDtznFDmkQo8D99ati', NULL, '2026-08-14 11:23:41', '2026-08-14 11:23:41'),
(6, 'Kofi Darko', 'kofi@example.com', 'farmer', 1, NULL, '$2y$12$UEGiQ0wOAt4UIT0PDVEZcO6VDivOvKhF9/27XunmAVB5lc1KXi5Hm', NULL, '2026-08-14 11:23:42', '2026-08-14 11:23:42'),
(7, 'Emmanuel Addo', 'emmanuel@example.com', 'buyer', 1, NULL, '$2y$12$I7njWo9wJP4PCBXd9YSbc.mzVyUIs/hwQ4xUJx7U1v9VCDBEPdB8G', NULL, '2026-08-14 11:23:42', '2026-08-14 11:23:42'),
(8, 'Grace Mensah', 'grace@example.com', 'buyer', 1, NULL, '$2y$12$TpKMeH3fx21TLqscCoX6mejCmR0Z1ZnE7W0j7yZRAZB1.u983pNTi', NULL, '2026-08-14 11:23:43', '2026-08-14 11:23:43'),
(9, 'Samuel Osei', 'samuel@example.com', 'buyer', 1, NULL, '$2y$12$LP06AE31WTQFMEgF1Vugz.S6DvspyMk05VYVd1F2ciT0JImtLLe9y', NULL, '2026-08-14 11:23:43', '2026-08-14 11:23:43'),
(10, 'Rebecca Owusu', 'rebecca@example.com', 'buyer', 1, NULL, '$2y$12$LdpjsK3JuLjVKYtmibKByOtE6coGpMzXegr4FKcqIONpcEUrlrwo6', NULL, '2026-08-14 11:23:43', '2026-08-14 11:23:43'),
(11, 'Daniel Agyeman', 'daniel@example.com', 'buyer', 1, NULL, '$2y$12$JXZ/Kmkujaxgp.o8h4B3Ietz/0R3dT9qB9bWo6DemcdYcICH9p662', NULL, '2026-08-14 11:23:44', '2026-08-14 11:23:44');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `buyer_profiles`
--
ALTER TABLE `buyer_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `buyer_profiles_user_id_unique` (`user_id`),
  ADD KEY `buyer_profiles_region_index` (`region`);

--
-- Indexes for table `cache`
--
ALTER TABLE `cache`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_expiration_index` (`expiration`);

--
-- Indexes for table `cache_locks`
--
ALTER TABLE `cache_locks`
  ADD PRIMARY KEY (`key`),
  ADD KEY `cache_locks_expiration_index` (`expiration`);

--
-- Indexes for table `commodities`
--
ALTER TABLE `commodities`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `commodities_name_unique` (`name`),
  ADD KEY `commodities_is_active_index` (`is_active`);

--
-- Indexes for table `enquiries`
--
ALTER TABLE `enquiries`
  ADD PRIMARY KEY (`id`),
  ADD KEY `enquiries_listing_id_index` (`listing_id`),
  ADD KEY `enquiries_buyer_id_index` (`buyer_id`),
  ADD KEY `enquiries_farmer_id_index` (`farmer_id`),
  ADD KEY `enquiries_status_index` (`status`),
  ADD KEY `enquiries_farmer_id_status_index` (`farmer_id`,`status`);

--
-- Indexes for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `failed_jobs_uuid_unique` (`uuid`),
  ADD KEY `failed_jobs_connection_queue_failed_at_index` (`connection`,`queue`,`failed_at`);

--
-- Indexes for table `farmer_profiles`
--
ALTER TABLE `farmer_profiles`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `farmer_profiles_user_id_unique` (`user_id`),
  ADD KEY `farmer_profiles_region_index` (`region`);

--
-- Indexes for table `jobs`
--
ALTER TABLE `jobs`
  ADD PRIMARY KEY (`id`),
  ADD KEY `jobs_queue_index` (`queue`);

--
-- Indexes for table `job_batches`
--
ALTER TABLE `job_batches`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `market_prices`
--
ALTER TABLE `market_prices`
  ADD PRIMARY KEY (`id`),
  ADD KEY `market_prices_commodity_id_index` (`commodity_id`),
  ADD KEY `market_prices_price_date_index` (`price_date`),
  ADD KEY `market_prices_commodity_id_price_date_index` (`commodity_id`,`price_date`),
  ADD KEY `market_prices_market_index` (`market`),
  ADD KEY `market_prices_region_index` (`region`),
  ADD KEY `market_prices_price_type_index` (`price_type`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `password_reset_tokens`
--
ALTER TABLE `password_reset_tokens`
  ADD PRIMARY KEY (`email`);

--
-- Indexes for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `personal_access_tokens_token_unique` (`token`),
  ADD KEY `personal_access_tokens_tokenable_type_tokenable_id_index` (`tokenable_type`,`tokenable_id`),
  ADD KEY `personal_access_tokens_expires_at_index` (`expires_at`);

--
-- Indexes for table `produce_listings`
--
ALTER TABLE `produce_listings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `produce_listings_farmer_id_index` (`farmer_id`),
  ADD KEY `produce_listings_commodity_id_index` (`commodity_id`),
  ADD KEY `produce_listings_status_index` (`status`),
  ADD KEY `produce_listings_region_index` (`region`),
  ADD KEY `produce_listings_created_at_index` (`created_at`),
  ADD KEY `produce_listings_status_commodity_id_index` (`status`,`commodity_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sessions_user_id_index` (`user_id`),
  ADD KEY `sessions_last_activity_index` (`last_activity`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_email_unique` (`email`),
  ADD KEY `users_is_active_index` (`is_active`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `buyer_profiles`
--
ALTER TABLE `buyer_profiles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `commodities`
--
ALTER TABLE `commodities`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=27;

--
-- AUTO_INCREMENT for table `enquiries`
--
ALTER TABLE `enquiries`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `failed_jobs`
--
ALTER TABLE `failed_jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `farmer_profiles`
--
ALTER TABLE `farmer_profiles`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `jobs`
--
ALTER TABLE `jobs`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `market_prices`
--
ALTER TABLE `market_prices`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=109;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `personal_access_tokens`
--
ALTER TABLE `personal_access_tokens`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `produce_listings`
--
ALTER TABLE `produce_listings`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `buyer_profiles`
--
ALTER TABLE `buyer_profiles`
  ADD CONSTRAINT `buyer_profiles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `enquiries`
--
ALTER TABLE `enquiries`
  ADD CONSTRAINT `enquiries_buyer_id_foreign` FOREIGN KEY (`buyer_id`) REFERENCES `buyer_profiles` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `enquiries_farmer_id_foreign` FOREIGN KEY (`farmer_id`) REFERENCES `farmer_profiles` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `enquiries_listing_id_foreign` FOREIGN KEY (`listing_id`) REFERENCES `produce_listings` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `farmer_profiles`
--
ALTER TABLE `farmer_profiles`
  ADD CONSTRAINT `farmer_profiles_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `market_prices`
--
ALTER TABLE `market_prices`
  ADD CONSTRAINT `market_prices_commodity_id_foreign` FOREIGN KEY (`commodity_id`) REFERENCES `commodities` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `produce_listings`
--
ALTER TABLE `produce_listings`
  ADD CONSTRAINT `produce_listings_commodity_id_foreign` FOREIGN KEY (`commodity_id`) REFERENCES `commodities` (`id`) ON DELETE RESTRICT,
  ADD CONSTRAINT `produce_listings_farmer_id_foreign` FOREIGN KEY (`farmer_id`) REFERENCES `farmer_profiles` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
