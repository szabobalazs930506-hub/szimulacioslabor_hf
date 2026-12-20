-- ============================================================================
-- File: szabo_balazs_20261010.sql
-- Author: Szabó Balázs
-- Copyright: 2026, Szabó Balázs
-- Group: 2026/27 SZOFT II/E
-- Date: 2026-12-20
-- Github: https://github.com
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. FELADAT: Az órai lekérdezés átírása INNER JOIN megoldásra
-- (Késztermékek és alkatrészeik listázása mennyiséggel)
-- ----------------------------------------------------------------------------
SELECT 
    t1.vonalkod AS kesztermek_kod,
    t1.megnevezes AS kesztermek,
    t2.vonalkod AS alkatresz_kod,
    t2.megnevezes AS alkatresz,
    aj.mennyiseg
FROM anyagjegyzekek AS aj
INNER JOIN termekek AS t1 ON t1.vonalkod = aj.kesztermek
INNER JOIN termekek AS t2 ON t2.vonalkod = aj.alkatresz;


-- ----------------------------------------------------------------------------
-- 2. FELADAT: Olyan KÉSZTERMÉK-ek kimutatása, amelyekhez még nem készült anyagjegyzék
-- (Feltételezve, hogy a termekek táblában van tipus / kategoria mező, vagy 'KÉSZTERMÉK' megjelölés)
-- ----------------------------------------------------------------------------
SELECT 
    t.vonalkod,
    t.megnevezes
FROM termekek AS t
LEFT JOIN anyagjegyzekek AS aj ON t.vonalkod = aj.kesztermek
WHERE t.tipus = 'KÉSZTERMÉK' 
  AND aj.kesztermek IS NULL;


-- ----------------------------------------------------------------------------
-- 3. FELADAT: Lottóstatisztika egyszerűsített (normalizált) adatbázis-terve
-- Indoklás: Az 1NF sértésének (szam1, szam2, ..., szam6 ismétlődő oszlopok) 
-- megszüntetésével a kihúzott számok gyakorisága és statisztikája egyetlen 
-- egyszerű GROUP BY lekérdezéssel (UNION ALL nélkül) kiszámítható.
-- ----------------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS lottostatisztika_v2 
    CHARACTER SET utf8mb4 COLLATE utf8mb4_hungarian_ci;
USE lottostatisztika_v2;

CREATE TABLE huzasok (
    id INT AUTO_INCREMENT PRIMARY KEY,
    ev INT NOT NULL,
    het INT NOT NULL,
    huzas_datuma DATE,
    UNIQUE KEY uq_ev_het (ev, het)
);

CREATE TABLE huzott_szamok (
    id INT AUTO_INCREMENT PRIMARY KEY,
    huzas_id INT NOT NULL,
    szam TINYINT UNSIGNED NOT NULL CHECK (szam BETWEEN 1 AND 90),
    FOREIGN KEY (huzas_id) REFERENCES huzasok(id) ON DELETE CASCADE,
    UNIQUE KEY uq_huzas_szam (huzas_id, szam)
);

-- Példa lekérdezés az új tervvel (melyik szám hányszor fordult elő):
-- SELECT szam, COUNT(*) AS elofordulas FROM huzott_szamok GROUP BY szam ORDER BY elofordulas DESC;


-- ----------------------------------------------------------------------------
-- 4. FELADAT: Vizsgaprojekt (Webáruház / Termék- és rendeléskezelő) kezdetleges adatbázis-terve
-- Leírás: Felhasználók (users), kategóriák (categories), termékek (products),
-- rendelések (orders) és rendelési tételek (order_items) N:M kapcsolattal.
-- ----------------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS vizsgaprojekt_terv 
    CHARACTER SET utf8mb4 COLLATE utf8mb4_hungarian_ci;
USE vizsgaprojekt_terv;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('user', 'admin') DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(80) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    status ENUM('uj', 'feldolgozas_alatt', 'kiszallitva', 'torolve') DEFAULT 'uj',
    total_amount DECIMAL(10, 2) NOT NULL DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id)
);