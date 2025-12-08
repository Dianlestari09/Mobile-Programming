-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 08 Des 2025 pada 11.49
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ibadah_tracker`
--

DELIMITER $$
--
-- Prosedur
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_get_fasting_stats` (IN `p_user_id` INT, IN `p_year` INT, IN `p_month` INT)   BEGIN
    SELECT 
        fasting_type,
        COUNT(*) AS total_days
    FROM fasting_calendar
    WHERE user_id = p_user_id
        AND YEAR(fasting_date) = p_year
        AND MONTH(fasting_date) = p_month
    GROUP BY fasting_type;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_get_prayer_stats` (IN `p_user_id` INT, IN `p_year` INT, IN `p_month` INT)   BEGIN
    SELECT 
        prayer_name,
        COUNT(*) AS total,
        SUM(CASE WHEN is_completed = TRUE THEN 1 ELSE 0 END) AS completed,
        ROUND((SUM(CASE WHEN is_completed = TRUE THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS percentage
    FROM prayer_tracking
    WHERE user_id = p_user_id
        AND YEAR(prayer_date) = p_year
        AND MONTH(prayer_date) = p_month
    GROUP BY prayer_name
    ORDER BY FIELD(prayer_name, 'Shubuh', 'Dzuhur', 'Ashar', 'Maghrib', 'Isya');
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `activity_log`
--

CREATE TABLE `activity_log` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `activity_type` varchar(50) NOT NULL,
  `activity_description` text DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `activity_log`
--

INSERT INTO `activity_log` (`id`, `user_id`, `activity_type`, `activity_description`, `ip_address`, `user_agent`, `created_at`) VALUES
(1, 4, 'LOGIN', 'User berhasil login ke aplikasi', NULL, NULL, '2025-11-26 12:50:35'),
(2, 4, 'LOGIN', 'User berhasil login ke aplikasi', NULL, NULL, '2025-11-26 13:03:45'),
(3, 4, 'LOGIN', 'User berhasil login ke aplikasi', NULL, NULL, '2025-11-26 13:14:19');

-- --------------------------------------------------------

--
-- Struktur dari tabel `fasting_calendar`
--

CREATE TABLE `fasting_calendar` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `fasting_date` date NOT NULL,
  `fasting_type` enum('Sunnah','Wajib','Qadha','Nadzar') DEFAULT 'Sunnah',
  `notes` text DEFAULT NULL,
  `reminder_set` tinyint(1) DEFAULT 0,
  `reminder_time` time DEFAULT NULL,
  `is_completed` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `fasting_calendar`
--

INSERT INTO `fasting_calendar` (`id`, `user_id`, `fasting_date`, `fasting_type`, `notes`, `reminder_set`, `reminder_time`, `is_completed`, `created_at`, `updated_at`) VALUES
(2, 1, '2025-11-29', 'Sunnah', 'Puasa Kamis', 0, NULL, 1, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(3, 2, '2025-11-26', 'Sunnah', 'Puasa Senin', 0, NULL, 1, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(4, 2, '2025-12-09', 'Sunnah', 'Ayyamul Bidh', 0, NULL, 1, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(5, 1, '2025-11-27', 'Sunnah', NULL, 0, NULL, 1, '2025-11-26 13:05:00', '2025-11-26 13:05:00'),
(6, 1, '2025-11-26', 'Sunnah', NULL, 0, NULL, 1, '2025-11-26 13:17:07', '2025-11-26 13:17:07'),
(7, 1, '2025-11-25', 'Sunnah', NULL, 0, NULL, 1, '2025-11-26 13:18:32', '2025-11-26 13:18:32'),
(8, 5, '2025-12-02', 'Sunnah', NULL, 0, NULL, 1, '2025-12-02 03:19:33', '2025-12-02 03:19:33'),
(9, 6, '2025-12-10', 'Sunnah', NULL, 0, NULL, 1, '2025-12-08 10:04:28', '2025-12-08 10:04:28'),
(10, 6, '2025-12-08', 'Sunnah', NULL, 0, NULL, 1, '2025-12-08 10:32:27', '2025-12-08 10:32:27'),
(11, 6, '2025-12-07', 'Sunnah', NULL, 0, NULL, 1, '2025-12-08 10:44:21', '2025-12-08 10:44:21');

-- --------------------------------------------------------

--
-- Struktur dari tabel `notifications`
--

CREATE TABLE `notifications` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `notification_type` enum('Prayer','Fasting','Quran','General') NOT NULL,
  `title` varchar(255) NOT NULL,
  `message` text NOT NULL,
  `is_read` tinyint(1) DEFAULT 0,
  `scheduled_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `prayer_times_cache`
--

CREATE TABLE `prayer_times_cache` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `prayer_date` date NOT NULL,
  `city` varchar(100) NOT NULL,
  `latitude` decimal(10,8) NOT NULL,
  `longitude` decimal(11,8) NOT NULL,
  `shubuh_time` time NOT NULL,
  `dzuhur_time` time NOT NULL,
  `ashar_time` time NOT NULL,
  `maghrib_time` time NOT NULL,
  `isya_time` time NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `prayer_tracking`
--

CREATE TABLE `prayer_tracking` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `prayer_date` date NOT NULL,
  `prayer_name` enum('Shubuh','Dzuhur','Ashar','Maghrib','Isya') NOT NULL,
  `is_completed` tinyint(1) DEFAULT 0,
  `prayer_time` time DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `latitude` decimal(10,8) DEFAULT NULL,
  `longitude` decimal(11,8) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `prayer_tracking`
--

INSERT INTO `prayer_tracking` (`id`, `user_id`, `prayer_date`, `prayer_name`, `is_completed`, `prayer_time`, `location`, `notes`, `latitude`, `longitude`, `created_at`, `updated_at`) VALUES
(1, 1, '2025-11-26', 'Shubuh', 1, '04:30:00', 'Test Location', 'Test dari Flutter MySQL Direct Connection', NULL, NULL, '2025-11-26 12:47:41', '2025-11-26 13:05:19'),
(2, 1, '2025-11-26', 'Dzuhur', 1, '12:15:00', 'Jakarta', 'Di kantor', NULL, NULL, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(3, 1, '2025-11-26', 'Ashar', 0, '15:30:00', 'Jakarta', NULL, NULL, NULL, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(4, 2, '2025-11-26', 'Shubuh', 1, '04:30:00', 'Bandung', 'Tepat waktu', NULL, NULL, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(5, 2, '2025-11-26', 'Dzuhur', 1, '12:15:00', 'Bandung', 'Berjamaah', NULL, NULL, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(6, 4, '2025-11-26', 'Shubuh', 1, '03:59:00', 'Kecamatan Lowokwaru, Jawa Timur', NULL, NULL, NULL, '2025-11-26 12:50:48', '2025-11-26 12:50:48'),
(7, 4, '2025-11-26', 'Dzuhur', 0, '11:17:00', 'Kecamatan Lowokwaru, Jawa Timur', NULL, NULL, NULL, '2025-11-26 13:14:27', '2025-11-26 13:14:27'),
(8, 4, '2025-11-26', 'Ashar', 1, '14:41:00', 'Kecamatan Lowokwaru, Jawa Timur', 'berjamaah', NULL, NULL, '2025-11-26 13:14:40', '2025-11-26 13:21:02'),
(9, 4, '2025-11-26', 'Maghrib', 1, '17:33:00', 'Kecamatan Lowokwaru, Jawa Timur', NULL, NULL, NULL, '2025-11-26 13:16:05', '2025-11-26 13:19:03'),
(10, 4, '2025-11-26', 'Isya', 1, '18:35:00', 'Kecamatan Lowokwaru, Jawa Timur', NULL, NULL, NULL, '2025-11-26 13:19:08', '2025-11-26 13:19:08'),
(11, 5, '2025-12-02', 'Shubuh', 1, '04:00:00', 'Kecamatan Klojen, Jawa Timur', 'tepat waktu', NULL, NULL, '2025-12-02 03:19:01', '2025-12-02 03:19:01'),
(12, 5, '2025-12-02', 'Dzuhur', 1, '11:19:00', 'Kecamatan Klojen, Jawa Timur', 'dimasjid', NULL, NULL, '2025-12-02 03:19:15', '2025-12-02 03:19:45'),
(13, 6, '2025-12-08', 'Shubuh', 1, '04:01:00', 'Kecamatan Lowokwaru, Jawa Timur', NULL, NULL, NULL, '2025-12-08 10:32:02', '2025-12-08 10:32:02'),
(14, 6, '2025-12-08', 'Dzuhur', 1, '11:21:00', 'Kecamatan Lowokwaru, Jawa Timur', 'tepat waktu', NULL, NULL, '2025-12-08 10:32:15', '2025-12-08 10:32:15');

-- --------------------------------------------------------

--
-- Struktur dari tabel `quran_reading`
--

CREATE TABLE `quran_reading` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `surah_number` int(11) NOT NULL,
  `surah_name` varchar(100) NOT NULL,
  `ayah_start` int(11) DEFAULT 1,
  `ayah_end` int(11) DEFAULT NULL,
  `reading_date` date NOT NULL,
  `duration_minutes` int(11) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `quran_reading`
--

INSERT INTO `quran_reading` (`id`, `user_id`, `surah_number`, `surah_name`, `ayah_start`, `ayah_end`, `reading_date`, `duration_minutes`, `notes`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 'Al-Fatihah', 1, 7, '2025-11-26', 5, 'Membaca dengan tartil', '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(2, 1, 2, 'Al-Baqarah', 1, 10, '2025-11-26', 15, NULL, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(3, 2, 1, 'Al-Fatihah', 1, 7, '2025-11-26', 5, 'Setelah sholat Shubuh', '2025-11-26 12:47:41', '2025-11-26 12:47:41');

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id` int(10) UNSIGNED NOT NULL,
  `email` varchar(255) NOT NULL,
  `username` varchar(100) NOT NULL,
  `full_name` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `profile_picture` varchar(500) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `gender` enum('Laki-laki','Perempuan') DEFAULT 'Laki-laki',
  `address` text DEFAULT NULL,
  `city` varchar(100) DEFAULT NULL,
  `province` varchar(100) DEFAULT NULL,
  `country` varchar(100) DEFAULT 'Indonesia',
  `is_active` tinyint(1) DEFAULT 1,
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `last_login_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id`, `email`, `username`, `full_name`, `password_hash`, `phone_number`, `profile_picture`, `date_of_birth`, `gender`, `address`, `city`, `province`, `country`, `is_active`, `email_verified_at`, `last_login_at`, `created_at`, `updated_at`) VALUES
(1, 'admin@ibadahtracker.com', 'admin', 'Admin Ibadah Tracker', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, NULL, 'Laki-laki', NULL, 'Jakarta', 'DKI Jakarta', 'Indonesia', 1, NULL, NULL, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(2, 'user1@test.com', 'user1', 'User Test 1', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, NULL, 'Laki-laki', NULL, 'Bandung', 'Jawa Barat', 'Indonesia', 1, NULL, NULL, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(3, 'user2@test.com', 'user2', 'User Test 2', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, NULL, 'Perempuan', NULL, 'Surabaya', 'Jawa Timur', 'Indonesia', 1, NULL, NULL, '2025-11-26 12:47:41', '2025-11-26 12:47:41'),
(4, '230605110016@student.uin-malang.ac.id', 'dian', 'dian lestari', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', NULL, NULL, NULL, 'Perempuan', NULL, NULL, NULL, 'Indonesia', 1, NULL, '2025-11-26 13:14:19', '2025-11-26 12:50:24', '2025-11-26 13:14:19'),
(5, 'dian67@gmail.com', 'dian57', 'dian lestari', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', NULL, NULL, NULL, 'Laki-laki', NULL, NULL, NULL, 'Indonesia', 1, NULL, '2025-12-08 09:53:25', '2025-12-02 03:18:30', '2025-12-08 09:53:25'),
(6, 'sari@gmail.com', 'sari', 'kartika sari', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92', NULL, NULL, NULL, 'Laki-laki', NULL, NULL, NULL, 'Indonesia', 1, NULL, '2025-12-08 10:43:44', '2025-12-08 09:37:07', '2025-12-08 10:43:44');

--
-- Trigger `users`
--
DELIMITER $$
CREATE TRIGGER `tr_update_last_login` BEFORE UPDATE ON `users` FOR EACH ROW BEGIN
    IF NEW.last_login_at IS NOT NULL AND (OLD.last_login_at IS NULL OR NEW.last_login_at != OLD.last_login_at) THEN
        SET NEW.last_login_at = NOW();
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Struktur dari tabel `user_settings`
--

CREATE TABLE `user_settings` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(10) UNSIGNED NOT NULL,
  `setting_key` varchar(100) NOT NULL,
  `setting_value` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_fasting_statistics`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_fasting_statistics` (
`user_id` int(10) unsigned
,`full_name` varchar(255)
,`month` varchar(7)
,`total_fasting_days` bigint(21)
,`sunnah_days` decimal(22,0)
,`wajib_days` decimal(22,0)
,`qadha_days` decimal(22,0)
,`nadzar_days` decimal(22,0)
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_prayer_statistics`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_prayer_statistics` (
`user_id` int(10) unsigned
,`full_name` varchar(255)
,`month` varchar(7)
,`total_prayers` bigint(21)
,`completed_prayers` decimal(22,0)
,`completion_percentage` decimal(28,2)
);

-- --------------------------------------------------------

--
-- Stand-in struktur untuk tampilan `v_quran_statistics`
-- (Lihat di bawah untuk tampilan aktual)
--
CREATE TABLE `v_quran_statistics` (
`user_id` int(10) unsigned
,`full_name` varchar(255)
,`month` varchar(7)
,`unique_surahs_read` bigint(21)
,`total_minutes` decimal(32,0)
,`total_reading_sessions` bigint(21)
);

-- --------------------------------------------------------

--
-- Struktur untuk view `v_fasting_statistics`
--
DROP TABLE IF EXISTS `v_fasting_statistics`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_fasting_statistics`  AS SELECT `u`.`id` AS `user_id`, `u`.`full_name` AS `full_name`, date_format(`fc`.`fasting_date`,'%Y-%m') AS `month`, count(0) AS `total_fasting_days`, sum(case when `fc`.`fasting_type` = 'Sunnah' then 1 else 0 end) AS `sunnah_days`, sum(case when `fc`.`fasting_type` = 'Wajib' then 1 else 0 end) AS `wajib_days`, sum(case when `fc`.`fasting_type` = 'Qadha' then 1 else 0 end) AS `qadha_days`, sum(case when `fc`.`fasting_type` = 'Nadzar' then 1 else 0 end) AS `nadzar_days` FROM (`users` `u` left join `fasting_calendar` `fc` on(`u`.`id` = `fc`.`user_id`)) GROUP BY `u`.`id`, `u`.`full_name`, date_format(`fc`.`fasting_date`,'%Y-%m') ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_prayer_statistics`
--
DROP TABLE IF EXISTS `v_prayer_statistics`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_prayer_statistics`  AS SELECT `u`.`id` AS `user_id`, `u`.`full_name` AS `full_name`, date_format(`pt`.`prayer_date`,'%Y-%m') AS `month`, count(0) AS `total_prayers`, sum(case when `pt`.`is_completed` = 1 then 1 else 0 end) AS `completed_prayers`, round(sum(case when `pt`.`is_completed` = 1 then 1 else 0 end) / count(0) * 100,2) AS `completion_percentage` FROM (`users` `u` left join `prayer_tracking` `pt` on(`u`.`id` = `pt`.`user_id`)) GROUP BY `u`.`id`, `u`.`full_name`, date_format(`pt`.`prayer_date`,'%Y-%m') ;

-- --------------------------------------------------------

--
-- Struktur untuk view `v_quran_statistics`
--
DROP TABLE IF EXISTS `v_quran_statistics`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `v_quran_statistics`  AS SELECT `u`.`id` AS `user_id`, `u`.`full_name` AS `full_name`, date_format(`qr`.`reading_date`,'%Y-%m') AS `month`, count(distinct `qr`.`surah_number`) AS `unique_surahs_read`, sum(`qr`.`duration_minutes`) AS `total_minutes`, count(0) AS `total_reading_sessions` FROM (`users` `u` left join `quran_reading` `qr` on(`u`.`id` = `qr`.`user_id`)) GROUP BY `u`.`id`, `u`.`full_name`, date_format(`qr`.`reading_date`,'%Y-%m') ;

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `activity_log`
--
ALTER TABLE `activity_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_activity` (`user_id`,`activity_type`),
  ADD KEY `idx_created_at` (`created_at`);

--
-- Indeks untuk tabel `fasting_calendar`
--
ALTER TABLE `fasting_calendar`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_fasting` (`user_id`,`fasting_date`),
  ADD KEY `idx_user_date` (`user_id`,`fasting_date`),
  ADD KEY `idx_fasting_date` (`fasting_date`),
  ADD KEY `idx_fasting_type` (`fasting_type`);

--
-- Indeks untuk tabel `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_read` (`user_id`,`is_read`),
  ADD KEY `idx_scheduled` (`scheduled_at`);

--
-- Indeks untuk tabel `prayer_times_cache`
--
ALTER TABLE `prayer_times_cache`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_location_date` (`user_id`,`prayer_date`,`latitude`,`longitude`),
  ADD KEY `idx_user_date` (`user_id`,`prayer_date`);

--
-- Indeks untuk tabel `prayer_tracking`
--
ALTER TABLE `prayer_tracking`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_prayer` (`user_id`,`prayer_date`,`prayer_name`),
  ADD KEY `idx_user_date` (`user_id`,`prayer_date`),
  ADD KEY `idx_prayer_date` (`prayer_date`),
  ADD KEY `idx_is_completed` (`is_completed`);

--
-- Indeks untuk tabel `quran_reading`
--
ALTER TABLE `quran_reading`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_user_date` (`user_id`,`reading_date`),
  ADD KEY `idx_surah` (`surah_number`),
  ADD KEY `idx_reading_date` (`reading_date`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `username` (`username`),
  ADD KEY `idx_email` (`email`),
  ADD KEY `idx_username` (`username`),
  ADD KEY `idx_is_active` (`is_active`);

--
-- Indeks untuk tabel `user_settings`
--
ALTER TABLE `user_settings`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `unique_setting` (`user_id`,`setting_key`),
  ADD KEY `idx_user` (`user_id`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `activity_log`
--
ALTER TABLE `activity_log`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT untuk tabel `fasting_calendar`
--
ALTER TABLE `fasting_calendar`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT untuk tabel `notifications`
--
ALTER TABLE `notifications`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `prayer_times_cache`
--
ALTER TABLE `prayer_times_cache`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT untuk tabel `prayer_tracking`
--
ALTER TABLE `prayer_tracking`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT untuk tabel `quran_reading`
--
ALTER TABLE `quran_reading`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT untuk tabel `users`
--
ALTER TABLE `users`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT untuk tabel `user_settings`
--
ALTER TABLE `user_settings`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `activity_log`
--
ALTER TABLE `activity_log`
  ADD CONSTRAINT `activity_log_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `fasting_calendar`
--
ALTER TABLE `fasting_calendar`
  ADD CONSTRAINT `fasting_calendar_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `notifications`
--
ALTER TABLE `notifications`
  ADD CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `prayer_times_cache`
--
ALTER TABLE `prayer_times_cache`
  ADD CONSTRAINT `prayer_times_cache_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `prayer_tracking`
--
ALTER TABLE `prayer_tracking`
  ADD CONSTRAINT `prayer_tracking_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `quran_reading`
--
ALTER TABLE `quran_reading`
  ADD CONSTRAINT `quran_reading_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `user_settings`
--
ALTER TABLE `user_settings`
  ADD CONSTRAINT `user_settings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
