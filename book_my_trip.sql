-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Feb 09, 2026 at 03:27 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `book_my_trip`
--

-- --------------------------------------------------------

--
-- Table structure for table `blogposte`
--

CREATE TABLE `blogposte` (
  `s_no` int(5) NOT NULL,
  `title` varchar(100) NOT NULL,
  `blogby` varchar(20) NOT NULL,
  `slug` varchar(21) NOT NULL,
  `content` text DEFAULT NULL,
  `date` date NOT NULL DEFAULT current_timestamp(),
  `img` varchar(255) DEFAULT NULL,
  `tldr` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `blogposte`
--

INSERT INTO `blogposte` (`s_no`, `title`, `blogby`, `slug`, `content`, `date`, `img`, `tldr`) VALUES
(1, 'GORAKHPUR(U.P)', 'Ankit Singh', 'beautiful-gkp-up', 'Gorakhpur is a developed city in uttar pradesh, it is beautiful because of the many places like gorakhnath temple, zoo,etc.', '2026-01-04', 'img_1.jpg', 'A vibrant guide to the historical and cultural richness of Gorakhpur, highlighting its must-visit landmarks and scenic beauty.'),
(2, 'The Ant and Dove', 'Anurag Singh', 'beautiful-hardi-gkp', 'On a riverbank, an ant fell in and cried for help. A dove dropped a leaf, letting the ant climb aboard and reach safety. Later, a hunter aimed at the dove. The ant, remembering the kindness, bit the hunter\'s foot, causing him to miss, and the dove flew away, teaching that even small acts of kindness can have big returns. ', '2026-01-07', 'img_2.jpg', 'A classic moral lesson on the power of kindness and mutual aid, told through the timeless fable of the Ant and the Dove.'),
(3, 'The Helpful Parrot', 'Vicky Yadav', 'stoty-by-vicky-yadav', 'In a lush green forest, a sudden fire broke out. While most of the large animals fled in fear, a small parrot named Pico wanted to help. Pico flew to a nearby stream, dipped his small beak into the water, and carried back a single drop to release over the flames.\r\nHe did this again and again. The other animals paused to watch and began to laugh. \"You are too small, Pico!\" they cried. \"How can your tiny drops put out such a massive fire?\"\r\nPico did not stop. \"I am just doing my part,\" he chirped ', '2026-01-07', 'img_2.jpg', 'Essential tips for the modern wanderer, exploring how travel broadens horizons and creates lifelong memories.'),
(4, 'The Boy Who Cried Wolf', 'Aman Abi(Parmar)', 'story-by-aman-abi', 'A young shepherd boy, bored of watching sheep, decided to trick the villagers by crying, “Wolf!” The villagers ran to help, but there was no wolf. He repeated the prank a few times until, one day, a real wolf came. When the boy cried for help, no one believed him, and the wolf scattered his flock. This short moral story in English teaches the importance of honesty.A hungry fox tried to reach a bunch of grapes hanging high from a vine. He jumped and jumped but couldn’t get them. Frustrated, he fi', '2026-01-07', 'img_2.jpg', 'A flavorful journey into how culinary traditions shape our cultural identity and bring communities together.'),
(6, 'VICKY YADAV', 'Ankit', 'vicky-ankit', 'Hi, This is ankit here And vicky is my good friend', '2026-01-17', 'img_2.jpg', 'An expert analysis on the evolution of Artificial Intelligence and its profound implications for the future of humanity.'),
(7, 'Jaipur', 'Anurag Pandey', 'jaipur-anurag', 'Jaipur is a very good looking city located in Rajasthan ', '2026-01-18', 'img_2.jpg', 'Uncovering the royal heritage and architectural splendor of Jaipur, from the grand Amber Fort to the vibrant local bazaars.'),
(8, 'manager', 'nikhil', 'manager-nikhil', 'hi , i am nikhil from Kothputli', '2026-01-19', 'img_2.jpg', 'Practical strategies for a balanced lifestyle, focusing on nutrition, mindfulness, and the foundations of long-term well-being.'),
(10, 'Love', 'Anxin', 'love-by-anxin', '<p>today i fell in love with a girl name ----</p>\r\n', '2026-02-03', 'original-film-title-atonement-english-title-atonement-film-director-joe-wright-year-2007-stars-keira-knightley-credit-working-title-films-album-P3RR5N.jpg', 'A captivating storytelling piece that blends mystery and nature, exploring the profound connections between human spirit and the wild.'),
(11, 'Animal', 'Kausal', 'anial-kausal', '<p>Animal are living there life peacefullu</p>\r\n', '2026-02-03', 'traveler.jpg', NULL),
(12, 'A Beautiful Girl', 'aniket', 'ankit-beautiful', '<p>a beautiful girl from third year</p>\r\n', '2026-02-03', 'original-film-title-atonement-english-title-atonement-film-director-joe-wright-year-2007-stars-keira-knightley-credit-working-title-films-album-P3RR5N.jpg', NULL),
(13, 'Chai', 'kumar', 'chai-kumar', '<p>chai tea</p>\r\n', '2026-02-03', 'Tea-.webp', 'An aromatic journey into the heart of chai culture, exploring unique brewing techniques and the social rituals surrounding this beloved beverage.');

-- --------------------------------------------------------

--
-- Table structure for table `blogposts`
--

CREATE TABLE `blogposts` (
  `s_no` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `blogby` varchar(100) NOT NULL,
  `slug` varchar(200) NOT NULL,
  `content` text NOT NULL,
  `date` datetime DEFAULT NULL,
  `img` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `is_published` tinyint(1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

CREATE TABLE `bookings` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `trip_id` int(11) NOT NULL,
  `num_persons` int(11) NOT NULL,
  `total_price` float NOT NULL,
  `booking_date` datetime DEFAULT NULL,
  `status` varchar(20) DEFAULT NULL,
  `payment_status` varchar(20) DEFAULT NULL,
  `special_requests` text DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `comments`
--

CREATE TABLE `comments` (
  `s_no` int(5) NOT NULL,
  `post_slug` varchar(100) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `website` varchar(200) NOT NULL,
  `message` varchar(500) DEFAULT NULL,
  `date` datetime NOT NULL DEFAULT current_timestamp(),
  `parent_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `comments`
--

INSERT INTO `comments` (`s_no`, `post_slug`, `name`, `email`, `website`, `message`, `date`, `parent_id`) VALUES
(1, 'beautiful-gkp-up', 'ANKIT SINGH', 'aandu@gmail.com', '', 'Hi, I like the way you write', '2026-01-22 19:39:34', NULL),
(2, 'beautiful-hardi-gkp', 'janvi singh', 'janvi@gmail.com', '', 'hi, this is janvi here can i join your community', '2026-01-22 19:44:03', NULL),
(3, 'beautiful-hardi-gkp', 'Ankit Singh', 'ankit@gmail.com', '', 'yes, your are truely write\r\n', '2026-02-03 23:14:07', 2),
(4, 'beautiful-gkp-up', 'sita', 'sita@gmail.com', '', 'yes your write', '2026-02-06 00:09:23', 1);

-- --------------------------------------------------------

--
-- Table structure for table `contacts`
--

CREATE TABLE `contacts` (
  `s_no` int(5) NOT NULL,
  `first_name` varchar(20) NOT NULL,
  `last_name` varchar(10) NOT NULL,
  `email` varchar(50) NOT NULL,
  `msg` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `contacts`
--

INSERT INTO `contacts` (`s_no`, `first_name`, `last_name`, `email`, `msg`) VALUES
(1, 'Ankit', 'Singh', 'ankit@gmail.com', 'Hi, I am ankit here and i am a programmer'),
(3, 'Vicky', 'Yadav', 'vicky@gmail.com', 'Hi, I am Vicky and I am Ankit\'s friend and we are from gorakhpur'),
(4, 'Sagar ', 'Pal', 'sagar.kutta@gmail.com', 'hi, I am ankit\'s friend from etawah'),
(5, 'anurag ', 'singh', 'anurag@gmail.com', 'hi i am anurag'),
(6, 'Aandu', 'Yadav', 'aandu@gmail.com', 'Hi, I am Aandu'),
(8, 'gaandu', 'Yadav', 'gaandu@gmail.com', 'Hi, I am gaandu'),
(9, 'jhaandu', 'Yadav', 'jhaandu@gmail.com', 'Hi, I am jhaandu'),
(10, 'chutiya ', 'prakash', 'chutiya@gmail.com', 'Hi, I am chutiya'),
(11, 'laalu', 'parashad', 'laalu@gmail.com', 'Hi, laalu here'),
(12, 'vivek', 'yadav', 'vivek@gmail.com', 'hi VIvek here'),
(15, 'vishal', 'yadav', 'vishal@gmail.com', 'HI, I am vishal '),
(17, 'kamlesh ', '', 'kamlesh@gmail.com', 'hello'),
(18, 'priya', 'singhaniya', 'priya@gmail.com', 'Hi, I am priya'),
(19, 'om', 'singh', 'om@gmail.com', 'hi, i am om'),
(20, 'Hira', 'Mandi', 'Hira@gmail.com', 'hi, i am hira thakur from mandi'),
(21, 'Amit', 'Yadav', 'amit@gmail.com', 'Hi, I am amit from gorakhpur'),
(23, 'aniket', 'Yadav', 'aniket@gmail.com', 'Hi, I am aniket from gorakhpur'),
(24, 'Anjali', 'Sharma', 'anjali@gmail.com', 'Hi, I am anjali'),
(25, 'lodu', 'prashad', 'lodu@gmail.com', 'hi, i am lodu'),
(27, 'Aliya ', 'Bharadwaj', 'aliya@gmail.com', 'hi, i am aliya '),
(28, 'nikita', 'pu', 'nikita', ''),
(29, 'munni', 'bhatiya', 'munni@gmail.com', 'hi i am munni');

-- --------------------------------------------------------

--
-- Table structure for table `itineraries`
--

CREATE TABLE `itineraries` (
  `id` int(11) NOT NULL,
  `trip_id` int(11) NOT NULL,
  `day_number` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `description` text NOT NULL,
  `activities` text DEFAULT NULL,
  `accommodation` varchar(200) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `newsletter`
--

CREATE TABLE `newsletter` (
  `s_no` int(20) NOT NULL,
  `email` varchar(100) NOT NULL,
  `date` date NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `newsletter`
--

INSERT INTO `newsletter` (`s_no`, `email`, `date`) VALUES
(1, 'aandu@gmail.com', '2026-01-22'),
(2, 'anil@gmail.com', '2026-02-03'),
(3, 'nikita@gmail.com', '2026-02-03'),
(4, 'ankit@gmail.com', '2026-02-03'),
(5, 'nikku@gmail.com', '2026-02-05');

-- --------------------------------------------------------

--
-- Table structure for table `post_reaction`
--

CREATE TABLE `post_reaction` (
  `s_no` int(11) NOT NULL,
  `post_slug` varchar(21) NOT NULL,
  `likes` int(11) DEFAULT NULL,
  `loves` int(11) DEFAULT NULL,
  `wows` int(11) DEFAULT NULL,
  `thanks` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `post_reaction`
--

INSERT INTO `post_reaction` (`s_no`, `post_slug`, `likes`, `loves`, `wows`, `thanks`) VALUES
(1, 'beautiful-hardi-gkp', 1, 0, 0, 1),
(2, 'stoty-by-vicky-yadav', 0, 1, 0, 0),
(3, 'beautiful-gkp-up', 0, 0, 0, 0),
(4, 'story-by-aman-abi', 0, 0, 0, 0),
(5, 'vicky-ankit', 0, 0, 0, 0),
(6, 'love-by-anxin', 0, 0, 0, 0),
(7, 'manager-nikhil', 0, 0, 0, 0);

-- --------------------------------------------------------

--
-- Table structure for table `reviews`
--

CREATE TABLE `reviews` (
  `id` int(11) NOT NULL,
  `trip_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `rating` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `comment` text NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `is_verified_purchase` tinyint(1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `trips`
--

CREATE TABLE `trips` (
  `id` int(11) NOT NULL,
  `title` varchar(200) NOT NULL,
  `description` text NOT NULL,
  `destination` varchar(100) NOT NULL,
  `duration_days` int(11) NOT NULL,
  `price` float NOT NULL,
  `max_persons` int(11) NOT NULL,
  `image` varchar(255) DEFAULT NULL,
  `start_date` datetime NOT NULL,
  `end_date` datetime NOT NULL,
  `created_by` varchar(50) NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(120) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `phone` varchar(15) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `blogposte`
--
ALTER TABLE `blogposte`
  ADD PRIMARY KEY (`s_no`);

--
-- Indexes for table `blogposts`
--
ALTER TABLE `blogposts`
  ADD PRIMARY KEY (`s_no`),
  ADD UNIQUE KEY `ix_blogposts_slug` (`slug`),
  ADD KEY `ix_blogposts_title` (`title`);

--
-- Indexes for table `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_bookings_trip_id` (`trip_id`),
  ADD KEY `ix_bookings_user_id` (`user_id`);

--
-- Indexes for table `comments`
--
ALTER TABLE `comments`
  ADD PRIMARY KEY (`s_no`);

--
-- Indexes for table `contacts`
--
ALTER TABLE `contacts`
  ADD PRIMARY KEY (`s_no`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `itineraries`
--
ALTER TABLE `itineraries`
  ADD PRIMARY KEY (`id`),
  ADD KEY `trip_id` (`trip_id`);

--
-- Indexes for table `newsletter`
--
ALTER TABLE `newsletter`
  ADD PRIMARY KEY (`s_no`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `post_reaction`
--
ALTER TABLE `post_reaction`
  ADD PRIMARY KEY (`s_no`),
  ADD UNIQUE KEY `post_slug` (`post_slug`);

--
-- Indexes for table `reviews`
--
ALTER TABLE `reviews`
  ADD PRIMARY KEY (`id`),
  ADD KEY `trip_id` (`trip_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `trips`
--
ALTER TABLE `trips`
  ADD PRIMARY KEY (`id`),
  ADD KEY `ix_trips_destination` (`destination`),
  ADD KEY `ix_trips_title` (`title`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `ix_users_email` (`email`),
  ADD UNIQUE KEY `ix_users_username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `blogposte`
--
ALTER TABLE `blogposte`
  MODIFY `s_no` int(5) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT for table `blogposts`
--
ALTER TABLE `blogposts`
  MODIFY `s_no` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `comments`
--
ALTER TABLE `comments`
  MODIFY `s_no` int(5) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `contacts`
--
ALTER TABLE `contacts`
  MODIFY `s_no` int(5) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=30;

--
-- AUTO_INCREMENT for table `itineraries`
--
ALTER TABLE `itineraries`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `newsletter`
--
ALTER TABLE `newsletter`
  MODIFY `s_no` int(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `post_reaction`
--
ALTER TABLE `post_reaction`
  MODIFY `s_no` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `reviews`
--
ALTER TABLE `reviews`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `trips`
--
ALTER TABLE `trips`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `bookings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`),
  ADD CONSTRAINT `bookings_ibfk_2` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`id`);

--
-- Constraints for table `itineraries`
--
ALTER TABLE `itineraries`
  ADD CONSTRAINT `itineraries_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`id`);

--
-- Constraints for table `reviews`
--
ALTER TABLE `reviews`
  ADD CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`trip_id`) REFERENCES `trips` (`id`),
  ADD CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
