
-- adatbázis létrehozása
CREATE DATABASE IF NOT EXISTS `targykor`
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

-- adatbázisba belépés

USE targykor;

-- táblák kódja:
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `username` varchar(100) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) NOT NULL,
  `avatar_url` varchar(255) NULL DEFAULT NULL,
  `email` varchar(255) NOT NULL,
  `phone_number` varchar(50),
  `password` varchar(255) NOT NULL,
  `role` ENUM('USER', 'ADMIN') NOT NULL DEFAULT 'USER',
  `email_verified_at` timestamp NULL DEFAULT NULL,
  `last_login` timestamp NULL DEFAULT NULL,
  `failed_login_attempts` int NOT NULL DEFAULT 0,
  `locked_until` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `is_deleted` tinyint NULL DEFAULT 0,
  UNIQUE KEY `uq_user_email` (`email`),
  UNIQUE KEY `uq_user_username` (`username`)  
);

INSERT INTO users (username, first_name, last_name, email, phone_number, password) VALUES
  ('teszt1', 'Kovács', 'János', 'teszt1@teszt.hu', '+36301111111', '123456'),
  ('teszt2', 'Nagy',   'Anna',  'teszt2@teszt.hu', '+36302222222', '654321'),
  ('teszt3', 'Tóth',   'Kata',  'teszt3@teszt.hu', NULL, '213546');

DROP TABLE IF EXISTS `sessions`;
CREATE TABLE `sessions` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `token` varchar(255) NOT NULL,
  `expires_at` timestamp NOT NULL, -- meddig marad bejelentkezve
  `revoked` tinyint NOT NULL DEFAULT 0, -- kijelentkezés
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_sessions_token` (`token`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
);


DROP TABLE IF EXISTS `user_twofa`;
CREATE TABLE `user_twofa` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `is_enabled` tinyint NOT NULL DEFAULT 0,
  `secret_key` varchar(255) NULL DEFAULT NULL,
  `backup_codes` varchar(1024) NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,  
  `deleted_at` timestamp NULL DEFAULT NULL,
  `is_deleted` tinyint NULL DEFAULT 0,
  UNIQUE KEY `uq_twofa_user` (`user_id`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
);

DROP TABLE IF EXISTS `email_verifications`;
CREATE TABLE `email_verifications` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `token` varchar(255) NOT NULL,
  `sent_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` timestamp NOT NULL,
  `verified_at` timestamp NULL DEFAULT NULL,
  UNIQUE KEY `uq_email_verif_token` (`token`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
);

DROP TABLE IF EXISTS `password_resets`;
CREATE TABLE `password_resets` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `token` varchar(255) NOT NULL,
  `expires_at` timestamp NOT NULL,
  `used_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `uq_pw_reset_token` (`token`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
);

DROP TABLE IF EXISTS `login_logs`;
CREATE TABLE `login_logs` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NULL,
  `user_agent` varchar(255) NULL,
  `logged_in_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE SET NULL
);

DROP TABLE IF EXISTS `categories`;
CREATE TABLE `categories` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `is_deleted` tinyint NULL DEFAULT 0,
  UNIQUE KEY `uq_categories_name` (`name`)
);

INSERT INTO `categories` (`name`) 
VALUES('Kerti szerszámok'),
  ('Fűnyírók és fűkaszák'),
  ('Elektromos szerszámok'),
  ('Létrák és állványok'),
  ('Kerti bútorok'),
  ('Grillek és sütők'),
  ('Sátrak és rendezvényfelszerelés'),
  ('Locsolás és öntözés');

DROP TABLE IF EXISTS `counties`;
CREATE TABLE `counties` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  UNIQUE KEY `uq_counties_name` (`name`)
);

INSERT INTO `counties` (`name`) VALUES
  ('Bács-Kiskun'), ('Baranya'), ('Békés'), ('Borsod-Abaúj-Zemplén'),
  ('Csongrád-Csanád'), ('Fejér'), ('Győr-Moson-Sopron'), ('Hajdú-Bihar'),
  ('Heves'), ('Jász-Nagykun-Szolnok'), ('Komárom-Esztergom'), ('Nógrád'),
  ('Pest'), ('Somogy'), ('Szabolcs-Szatmár-Bereg'), ('Tolna'),
  ('Vas'), ('Veszprém'), ('Zala'), ('Budapest');


DROP TABLE IF EXISTS `products`;
CREATE TABLE `products` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `category_id` int NOT NULL,
  `county_id` int NOT NULL,
  `name` varchar(100) NOT NULL,
  `price_per_day` int NOT NULL,
  `deposit` int NOT NULL DEFAULT 0,
  `description` text NOT NULL,
  `city` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `is_deleted` tinyint NULL DEFAULT 0,
  CONSTRAINT `chk_products_price` CHECK (`price_per_day` > 0),
  CONSTRAINT `chk_products_deposit` CHECK (`deposit` >= 0),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`),
  FOREIGN KEY (`category_id`) REFERENCES `categories`(`id`),
  FOREIGN KEY (`county_id`) REFERENCES `counties`(`id`)
);

DROP TABLE IF EXISTS `product_images`;
CREATE TABLE `product_images` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `product_id` int NOT NULL,
  `url` varchar(255) NOT NULL,
  `sort_order` int NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY (`product_id`, `sort_order`),
  FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE
  
);

DROP TABLE IF EXISTS `rentals`;
CREATE TABLE `rentals` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `product_id` int NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,   
  `price` int NOT NULL,
  `total_price` int NOT NULL,
  `status` ENUM('pending', 'approved', 'active', 'completed', 'cancelled') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `chk_rentals_dates` CHECK (`end_date` >= `start_date`),
  CONSTRAINT `chk_rentals_price` CHECK (`price` > 0 AND `total_price` > 0),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`),
  FOREIGN KEY (`product_id`) REFERENCES `products`(`id`)
);

DROP TABLE IF EXISTS `rental_status_history`;
CREATE TABLE `rental_status_history` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `rental_id` int NOT NULL,
  `old_status` ENUM('pending', 'approved', 'active', 'completed', 'cancelled') NULL,
  `new_status` ENUM('pending', 'approved', 'active', 'completed', 'cancelled') NOT NULL,
  `changed_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP, 
  FOREIGN KEY (`rental_id`) REFERENCES `rentals`(`id`) ON DELETE CASCADE
);

DROP TABLE IF EXISTS `complaints`;
CREATE TABLE `complaints` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `rental_id` int NOT NULL,
  `user_id` int NOT NULL,
  `description` text NOT NULL,
  `status` ENUM('open', 'in_review', 'resolved', 'rejected') NOT NULL DEFAULT 'open',
  `admin_response` text NULL,
  `resolved_by` int NULL,
  `resolved_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT `chk_complaints_desc` CHECK (CHAR_LENGTH(TRIM(`description`)) > 0),
  FOREIGN KEY (`rental_id`) REFERENCES `rentals`(`id`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`),
  FOREIGN KEY (`resolved_by`) REFERENCES `users`(`id`) ON DELETE SET NULL
);


DROP TABLE IF EXISTS `notifications`;
CREATE TABLE `notifications` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `content` varchar(255) NOT NULL,
  `rental_id` int NULL,
  `is_read` tinyint NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`rental_id`) REFERENCES `rentals`(`id`) ON DELETE SET NULL
);

DROP TABLE IF EXISTS `favourites`;
CREATE TABLE `favourites` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `product_id` int NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY `unique_favourite` (`user_id`, `product_id`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE
);

DROP TABLE IF EXISTS `reviews`;
CREATE TABLE `reviews` (
  `id` int PRIMARY KEY AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `product_id` int NOT NULL,
  `rental_id` int NOT NULL,
  `rating` tinyint NOT NULL,
  `comment` text,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `is_deleted` tinyint NULL DEFAULT 0,
  UNIQUE KEY `unique_review_rental` (`rental_id`),
  CONSTRAINT `chk_reviews_rating` CHECK (`rating` BETWEEN 1 AND 5),
  FOREIGN KEY (`rental_id`) REFERENCES `rentals`(`id`),
  FOREIGN KEY (`user_id`) REFERENCES `users`(`id`),
  FOREIGN KEY (`product_id`) REFERENCES `products`(`id`) ON DELETE CASCADE
);
SET FOREIGN_KEY_CHECKS = 1;

-- eljárások:
DELIMITER $$


-- ||||||||| users |||||||||

-- új user létrehozása
DROP PROCEDURE IF EXISTS createUser$$ 
CREATE PROCEDURE createUser(
  IN usernameIN VARCHAR(100),
  IN first_nameIN VARCHAR(50),
  IN last_nameIN VARCHAR(50),
  IN emailIN VARCHAR(255),
  IN phone_numberIN VARCHAR(50),
  IN passwordIN VARCHAR(255)
)
BEGIN
  INSERT INTO users (username, first_name, last_name, email, phone_number, password)
  VALUES (usernameIN, first_nameIN, last_nameIN, emailIN, phone_numberIN, passwordIN);

  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE id = LAST_INSERT_ID();
END$$


-- az összes felhasználó listája (password nincs benne)
DROP PROCEDURE IF EXISTS getAllUser$$
CREATE PROCEDURE getAllUser()
BEGIN
  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE is_deleted = 0
  ORDER BY created_at DESC;
END$$

-- user adatai id alapján
DROP PROCEDURE IF EXISTS getUserById$$
CREATE PROCEDURE getUserById(IN idIN INT)
BEGIN
  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE id = idIN AND is_deleted = 0;
END$$

-- regisztráció foglalt-e a felhasználónév (üres = szabad)
DROP PROCEDURE IF EXISTS getUserByUsername$$
CREATE PROCEDURE getUserByUsername(IN usernameIN VARCHAR(100))
BEGIN
  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE username = usernameIN AND is_deleted = 0;
END$$




-- user lekérése email alapján a belépéshez
DROP PROCEDURE IF EXISTS getUserByEmail$$
CREATE PROCEDURE getUserByEmail(IN emailIN VARCHAR(255))
BEGIN
  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE email = emailIN AND is_deleted = 0;
END$$

DROP PROCEDURE IF EXISTS getUserByLogin$$
CREATE PROCEDURE getUserByLogin(IN loginIN VARCHAR(100))
BEGIN
  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE (username = loginIN OR email = loginIN) AND is_deleted = 0;
END$$



-- profil módosítása
DROP PROCEDURE IF EXISTS updateUser$$
CREATE PROCEDURE updateUser(
  IN idIN INT,
  IN usernameIN VARCHAR(100),
  IN first_nameIN VARCHAR(50),
  IN last_nameIN VARCHAR(50),
  IN avatar_urlIN VARCHAR(255),
  IN emailIN VARCHAR(255),
  IN phone_numberIN VARCHAR(50)

)
BEGIN
  UPDATE users
  SET email_verified_at = IF(email != emailIN, NULL, email_verified_at),
      username = usernameIN,
      first_name = first_nameIN,
      last_name = last_nameIN,
      avatar_url   = avatar_urlIN,
      email = emailIN,
      phone_number = phone_numberIN
  WHERE id = idIN AND is_deleted = 0;

  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE id = idIN AND is_deleted = 0;
END$$


-- profilképnek a módosítása
DROP PROCEDURE IF EXISTS updateUserAvatar$$
CREATE PROCEDURE updateUserAvatar(IN idIN INT, IN avatar_urlIN VARCHAR(255))
BEGIN
  UPDATE users
  SET avatar_url = avatar_urlIN
  WHERE id = idIN AND is_deleted = 0;

  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE id = idIN AND is_deleted = 0;
END$$


-- fiók törlése (0 -> 1)
DROP PROCEDURE IF EXISTS softDeleteUser$$
CREATE PROCEDURE softDeleteUser(IN idIN INT)
BEGIN
  UPDATE users
  SET is_deleted = 1,
      deleted_at = NOW()
  WHERE id = idIN AND is_deleted = 0;
END$$

-- hibás jelszó, 10. próbálkozásnál zárol
DROP PROCEDURE IF EXISTS loginFailed$$
CREATE PROCEDURE loginFailed(IN emailIN VARCHAR(255))
BEGIN
  UPDATE users
  SET failed_login_attempts = IF(
    locked_until IS NOT NULL AND locked_until <= NOW(),
    1,
    failed_login_attempts +1
  ),
  locked_until = IF(
    failed_login_attempts >=10,
    NOW() + INTERVAL 15 MINUTE, NULL)
  WHERE email = emailIN AND is_deleted = 0;
END$$


-- sikeres belépés
DROP PROCEDURE IF EXISTS loginSuccess$$
CREATE PROCEDURE loginSuccess(IN idIN INT)
BEGIN
  UPDATE users
  SET last_login = NOW(),
      failed_login_attempts = 0,
      locked_until = NULL
  WHERE id = idIN AND is_deleted = 0;
END$$

-- jelszó módosítása
DROP PROCEDURE IF EXISTS updateUserPassword$$
CREATE PROCEDURE updateUserPassword(IN idIN INT, IN passwordIN VARCHAR(255))
BEGIN
  UPDATE users
  SET password = passwordIN
  WHERE id = idIN AND is_deleted = 0;

  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE id = idIN AND is_deleted = 0;
END$$

-- szerepkör módosítása(USER, ADMIN)
DROP PROCEDURE IF EXISTS updateUserRole$$
CREATE PROCEDURE updateUserRole(IN idIN INT, IN roleIN VARCHAR(10))
BEGIN
  UPDATE users
  SET role = roleIN
  WHERE id = idIN AND is_deleted = 0;

  SELECT id, username, first_name, last_name, avatar_url, email, phone_number, password, role, email_verified_at, last_login, failed_login_attempts, locked_until, created_at, updated_at, deleted_at, is_deleted
  FROM users
  WHERE id = idIN AND is_deleted = 0;
END$$

-- ||||||||| password_resets |||||||||
-- jelszó visszaállító kód mentése
DROP PROCEDURE IF EXISTS createPasswordReset$$
CREATE PROCEDURE createPasswordReset(
  IN user_idIN INT,
  IN tokenIN VARCHAR(255),
  IN expires_atIN TIMESTAMP
)
BEGIN
  INSERT INTO password_resets (user_id, token, expires_at)
  VALUES (user_idIN, tokenIN, expires_atIN);

  SELECT LAST_INSERT_ID() AS new_password_reset_id;
END$$

-- kód ellenőrzés
DROP PROCEDURE IF EXISTS getPasswordResetByToken$$
CREATE PROCEDURE getPasswordResetByToken(IN tokenIN VARCHAR(255))
BEGIN
  SELECT id, user_id, expires_at
  FROM password_resets
  WHERE token = tokenIN
    AND used_at IS NULL
    AND expires_at > NOW();
END$$

-- jelszó csere
DROP PROCEDURE IF EXISTS resetPassword$$
CREATE PROCEDURE resetPassword(IN tokenIN VARCHAR(255), IN passwordIN VARCHAR(255))
BEGIN
  UPDATE users
  JOIN password_resets ON password_resets.user_id = users.id
  SET users.password = passwordIN,
      users.failed_login_attempts = 0,
      users.locked_until = NULL
  WHERE password_resets.token = tokenIN
    AND password_resets.used_at IS NULL
    AND password_resets.expires_at > NOW()
    AND users.is_deleted = 0;
  
  UPDATE password_resets
  SET used_at = NOW()
  WHERE token = tokenIN
    AND used_at IS NULL
    AND expires_at > NOW();

  SELECT ROW_COUNT() AS affected_rows;
END$$

-- lejárt kódok törlése 
DROP PROCEDURE IF EXISTS deleteExpiredPasswordReset$$
CREATE PROCEDURE deleteExpiredPasswordReset()
BEGIN
  DELETE FROM password_resets
  WHERE expires_at < NOW();

  SELECT ROW_COUNT() AS affected_rows;
END$$


-- ||||||||| sessions |||||||||

-- új munkamenet mentése belépéskor
DROP PROCEDURE IF EXISTS createSession$$
CREATE PROCEDURE createSession(
  IN user_idIN INT,
  IN tokenIN VARCHAR(255),
  IN expires_atIN TIMESTAMP
)
BEGIN
  INSERT INTO sessions (user_id, token, expires_at)
  VALUES (user_idIN, tokenIN, expires_atIN);

  SELECT LAST_INSERT_ID() AS new_session_id;
END$$

-- érvényes munkamenetet ad vissza
DROP PROCEDURE IF EXISTS getSessionByToken$$
CREATE PROCEDURE getSessionByToken(IN tokenIN VARCHAR(255))
BEGIN
  SELECT sessions.id, sessions.user_id, sessions.expires_at, users.role
  FROM sessions
  JOIN users ON users.id = sessions.user_id
  WHERE sessions.token = tokenIN
    AND sessions.revoked = 0
    AND sessions.expires_at > NOW()
    AND users.is_deleted = 0;
END$$

-- kijelentkezés
DROP PROCEDURE IF EXISTS revokeSession$$
CREATE PROCEDURE revokeSession(IN tokenIN VARCHAR(255))
BEGIN
  UPDATE sessions
  SET revoked = 1
  WHERE token = tokenIN AND revoked = 0;

  SELECT ROW_COUNT() AS affected_rows;
END$$

-- kijelentkezés minden eszközről
DROP PROCEDURE IF EXISTS revokeAllSessionByUser$$
CREATE PROCEDURE revokeAllSessionByUser(IN user_idIN INT)
BEGIN
  UPDATE sessions
  SET revoked = 1
  WHERE user_id = user_idIN AND revoked = 0;

  SELECT ROW_COUNT() AS affected_rows;
END$$

-- lejárt munkamenetek törlése
DROP PROCEDURE IF EXISTS deleteExpiredSession$$
CREATE PROCEDURE deleteExpiredSession()
BEGIN
  DELETE FROM sessions
  WHERE expires_at < NOW();

  SELECT ROW_COUNT() AS affected_rows;
END$$


-- ||||||||| user_twofa |||||||||

-- twofa mentése, ha már volt akkor felülírja és kikapcsolja
DROP PROCEDURE IF EXISTS createUserTwoFa$$
CREATE PROCEDURE createUserTwoFa(
  IN user_idIN INT,
  IN secret_keyIN VARCHAR(255),
  IN backup_codesIN VARCHAR(1024)
)
BEGIN
  INSERT INTO user_twofa (user_id, secret_key, backup_codes)
  VALUES (user_idIN, secret_keyIN, backup_codesIN)
  ON DUPLICATE KEY UPDATE
    is_enabled = 0,
    secret_key = secret_keyIN,
    backup_codes = backup_codesIN;


  SELECT ROW_COUNT() AS affected_rows;
END$$


-- belépéskor és a kód ellenőrzésekor
DROP PROCEDURE IF EXISTS getUserTwoFaByUser$$
CREATE PROCEDURE getUserTwoFaByUser(IN user_idIN INT)
BEGIN
  SELECT is_enabled, secret_key, backup_codes
  FROM user_twofa
  WHERE user_id = user_idIN;
END$$


-- a helyes kód beírása után kapcsol be a backend által (majd)
DROP PROCEDURE IF EXISTS enableUserTwoFa$$
CREATE PROCEDURE enableUserTwoFa(IN user_idIN INT)
BEGIN
  UPDATE user_twofa
  SET is_enabled = 1
  WHERE user_id = user_idIN;

  SELECT ROW_COUNT() AS affected_rows;
END$$

DROP PROCEDURE IF EXISTS updateBackupCode$$
CREATE PROCEDURE updateBackupCode(
  IN user_idIN INT,
  IN backup_codesIN VARCHAR(1024)
)
BEGIN
  UPDATE user_twofa
  SET backup_codes = backup_codesIN
  WHERE user_id = user_idIN;

  SELECT ROW_COUNT() AS affected_rows;
END$$


-- twofa kikapcsolása
DROP PROCEDURE IF EXISTS deleteUserTwoFa$$
CREATE PROCEDURE deleteUserTwoFa(IN user_idIN INT)
BEGIN
  DELETE FROM user_twofa
  WHERE user_id = user_idIN;

  SELECT ROW_COUNT() AS affected_rows;
END$$

-- ||||||||| email_verification |||||||||

DROP PROCEDURE IF EXISTS createEmailVerification$$
CREATE PROCEDURE createEmailVerification(
  IN user_idIN INT,
  IN tokenIN VARCHAR(255),
  IN expires_atIN TIMESTAMP
)
BEGIN
  INSERT INTO email_verifications (user_id, token, expires_at)
  VALUES (user_idIN, tokenIN, expires_atIN);

  SELECT LAST_INSERT_ID() AS new_email_verification_id;
END$$

-- kód ellenőrzése
DROP PROCEDURE IF EXISTS getEmailVerificationByToken$$
CREATE PROCEDURE getEmailVerificationByToken(IN tokenIN VARCHAR(255))
BEGIN
  SELECT id, user_id, expires_at
  FROM email_verifications
  WHERE token = tokenIN
    AND verified_at IS NULL
    AND expires_at > NOW();
END$$

-- e-mail megerősítése
DROP PROCEDURE IF EXISTS verifyEmail$$
CREATE PROCEDURE verifyEmail(IN tokenIN VARCHAR(255))
BEGIN
  UPDATE users
  JOIN email_verifications ON email_verifications.user_id = users.id
  SET users.email_verified_at = NOW()
  WHERE email_verifications.token = tokenIN
    AND email_verifications.verified_at IS NULL
    AND email_verifications.expires_at > NOW()
    AND users.is_deleted = 0;

  UPDATE email_verifications
  SET verified_at = NOW()
  WHERE token = tokenIN
    AND verified_at IS NULL
    AND expires_at > NOW();

  SELECT ROW_COUNT() AS affected_rows;
END$$

-- lejárt kódok törlése
DROP PROCEDURE IF EXISTS deleteExpiredEmailVerification$$
CREATE PROCEDURE deleteExpiredEmailVerification()
BEGIN
  DELETE FROM email_verifications
  WHERE expires_at < NOW() AND verified_at IS NULL;

  SELECT ROW_COUNT() AS affected_rows;
END$$


-- ||||||||| login_logs |||||||||


-- ||||||||| categories |||||||||


-- új kategória
DROP PROCEDURE IF EXISTS createCategory$$
CREATE PROCEDURE createCategory(IN nameIN VARCHAR(100))
BEGIN
  INSERT INTO categories (name) VALUES (nameIN);

  SELECT id, name, created_at, updated_at, deleted_at, is_deleted
  FROM categories
  WHERE id = LAST_INSERT_ID();
END$$

-- az összes kategória 
DROP PROCEDURE IF EXISTS getAllCategory$$
CREATE PROCEDURE getAllCategory()
BEGIN
  SELECT id, name, created_at, updated_at, deleted_at, is_deleted
  FROM categories
  WHERE is_deleted = 0
  ORDER BY name;
END$$

-- kategória id alapján
DROP PROCEDURE IF EXISTS getCategoryById$$
CREATE PROCEDURE getCategoryById(IN idIN INT)
BEGIN
  SELECT id, name, created_at, updated_at, deleted_at, is_deleted
  FROM categories
  WHERE id = idIN AND is_deleted = 0;
END$$

-- kategória átnevezése 
DROP PROCEDURE IF EXISTS updateCategory$$
CREATE PROCEDURE updateCategory(IN idIN INT, IN nameIN VARCHAR(100))
BEGIN
  UPDATE categories
  SET name = nameIN
  WHERE id = idIN AND is_deleted = 0;

  SELECT id, name, created_at, updated_at, deleted_at, is_deleted
  FROM categories
  WHERE id = idIN AND is_deleted = 0;
END$$

-- kategória törlése (0 -> 1)
DROP PROCEDURE IF EXISTS softDeleteCategory$$
CREATE PROCEDURE softDeleteCategory(IN idIN INT)
BEGIN
  UPDATE categories
  SET is_deleted = 1,
      deleted_at = NOW()
  WHERE id = idIN
    AND is_deleted = 0
    AND NOT EXISTS (
      SELECT 1 FROM products
      WHERE category_id = idIN AND is_deleted = 0
    );

  SELECT id, name, created_at, updated_at, deleted_at, is_deleted
  FROM categories
  WHERE id = idIN;
END$$

-- kategória név alapján
DROP PROCEDURE IF EXISTS getCategoryByName$$
CREATE PROCEDURE getCategoryByName(IN nameIN VARCHAR(100))
BEGIN
  SELECT id, name, created_at, updated_at, deleted_at, is_deleted
  FROM categories
  WHERE name = nameIN AND is_deleted = 0;
END$$

-- van-e ilyen kategória 
DROP PROCEDURE IF EXISTS existCategoryByName$$
CREATE PROCEDURE existCategoryByName(IN nameIN VARCHAR(100))
BEGIN
  SELECT COUNT(id) AS category_count
  FROM categories
  WHERE name = nameIN;
END$$



-- ||||||||| counties |||||||||


-- ||||||||| products |||||||||

-- új termék létrehozása
DROP PROCEDURE IF EXISTS createProduct$$
CREATE PROCEDURE createProduct(
  IN user_idIN INT,
  IN category_idIN INT,
  IN county_idIN INT,
  IN nameIN VARCHAR(100),
  IN price_per_dayIN INT,
  IN depositIN INT,
  IN descriptionIN TEXT,
  IN cityIN VARCHAR(100)
)
BEGIN
  INSERT INTO products (user_id, category_id, county_id, name, price_per_day, deposit, description, city)
  VALUES (user_idIN, category_idIN, county_idIN, nameIN, price_per_dayIN, depositIN, descriptionIN, cityIN);

  SELECT LAST_INSERT_ID() AS new_product_id;
END$$



-- ||||||||| product_images |||||||||


-- ||||||||| rentals |||||||||

-- a usernek hány folyamatban lévő bérlése van
DROP PROCEDURE IF EXISTS countActiveRentalByUser$$
CREATE PROCEDURE countActiveRentalByUser(IN idIN INT)
BEGIN
  SELECT COUNT(rentals.id) AS active_count
  FROM rentals
  JOIN products ON products.id = rentals.product_id
  WHERE (rentals.user_id = idIN OR products.user_id = idIN) AND rentals.status IN ('pending', 'approved', 'active');
END$$

-- trigger, a rental_status_history táblába írják be automatikusan 
DROP TRIGGER IF EXISTS rentalsAfterInsert$$
CREATE TRIGGER rentalsAfterInsert AFTER INSERT ON rentals
FOR EACH ROW
BEGIN
  INSERT INTO rental_status_history (rental_id, old_status, new_status)
  VALUES (NEW.id, NULL, NEW.status);
END$$

-- ha változik akkor az old és a new status változik
DROP TRIGGER IF EXISTS rentalsAfterUpdate$$
CREATE TRIGGER rentalsAfterUpdate AFTER UPDATE ON rentals
FOR EACH ROW
BEGIN
  IF OLD.status != NEW.status THEN
    INSERT INTO rental_status_history (rental_id, old_status, new_status)
    VALUES (NEW.id, OLD.status, NEW.status);
  END IF;
END$$


-- ||||||||| rental_status_history |||||||||


-- ||||||||| complaints |||||||||


-- ||||||||| notifications |||||||||


-- ||||||||| favourites |||||||||


-- ||||||||| reviews |||||||||



DELIMITER ;