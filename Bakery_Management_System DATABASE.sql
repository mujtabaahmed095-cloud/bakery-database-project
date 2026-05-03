-- ================================================
--   BAKERY MANAGEMENT SYSTEM
--   Simple Version | MySQL Workbench
-- ================================================

DROP DATABASE IF EXISTS bakery;
CREATE DATABASE bakery;
USE bakery;

-- ================================================
-- TABLE 1: CATEGORIES
-- Yahan hum product ki qism rakhtay hain
-- Jaise: Bread, Cake, Cookies, Mithai, Drinks
-- ================================================
CREATE TABLE categories (
    id       INT PRIMARY KEY AUTO_INCREMENT,
    name     VARCHAR(100) NOT NULL,
    details  VARCHAR(200)
);

-- ================================================
-- TABLE 2: PRODUCTS
-- Yeh sab cheezein hain jo bakery mein bechti hain
-- Har product ki ek category hoti hai
-- ================================================
CREATE TABLE products (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    category_id  INT,
    name         VARCHAR(150) NOT NULL,
    price        DECIMAL(8,2) NOT NULL,
    stock        INT DEFAULT 0,
    FOREIGN KEY (category_id) REFERENCES categories(id)
);

-- ================================================
-- TABLE 3: CUSTOMERS
-- Jo log bakery se khareedtay hain
-- ================================================
CREATE TABLE customers (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(150) NOT NULL,
    phone      VARCHAR(20),
    address    VARCHAR(255),
    joined_on  DATE DEFAULT (CURDATE())
);

-- ================================================
-- TABLE 4: EMPLOYEES
-- Bakery staff — baker, cashier, manager
-- ================================================
CREATE TABLE employees (
    id         INT PRIMARY KEY AUTO_INCREMENT,
    name       VARCHAR(150) NOT NULL,
    role       VARCHAR(50)  NOT NULL,
    salary     DECIMAL(8,2),
    joined_on  DATE
);

-- ================================================
-- TABLE 5: ORDERS
-- Jab koi customer order karta hai
-- Status: pending → ready → delivered
-- ================================================
CREATE TABLE orders (
    id           INT PRIMARY KEY AUTO_INCREMENT,
    customer_id  INT,
    employee_id  INT,
    order_date   DATETIME DEFAULT CURRENT_TIMESTAMP,
    status       VARCHAR(30) DEFAULT 'pending',
    total        DECIMAL(8,2) DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES customers(id),
    FOREIGN KEY (employee_id) REFERENCES employees(id)
);

-- ================================================
-- TABLE 6: ORDER ITEMS
-- Order mein kya kya tha
-- Jaise: 2 rusk, 1 cake, 3 cookies
-- ================================================
CREATE TABLE order_items (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    order_id    INT,
    product_id  INT,
    qty         INT NOT NULL,
    unit_price  DECIMAL(8,2) NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

-- ================================================
-- TABLE 7: PAYMENTS
-- Order ka payment record
-- Cash, card ya online
-- ================================================
CREATE TABLE payments (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    order_id    INT UNIQUE,
    method      VARCHAR(30) DEFAULT 'cash',
    amount_paid DECIMAL(8,2),
    paid_on     DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id)
);

-- ================================================
-- TABLE 8: EXPENSES
-- Bakery ke kharche — rent, bijli, gas
-- ================================================
CREATE TABLE expenses (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    title       VARCHAR(150) NOT NULL,
    amount      DECIMAL(8,2) NOT NULL,
    expense_date DATE NOT NULL
);

-- ================================================
-- TRIGGER 1
-- Jab order item add ho, product ka stock ghat jaye
-- Khud automatic hota hai — manually update nahi karna
-- ================================================
DELIMITER $$
CREATE TRIGGER reduce_stock
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock = stock - NEW.qty
    WHERE id = NEW.product_id;
END$$
DELIMITER ;

-- ================================================
-- TRIGGER 2
-- Jab order item add ho, order ka total update ho
-- ================================================
DELIMITER $$
CREATE TRIGGER update_order_total
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE orders
    SET total = (
        SELECT SUM(qty * unit_price)
        FROM order_items
        WHERE order_id = NEW.order_id
    )
    WHERE id = NEW.order_id;
END$$
DELIMITER ;

-- ================================================
-- SEED DATA: Categories
-- ================================================
INSERT INTO categories (name, details) VALUES
('Bread',     'Roti, loaves, rolls'),
('Cakes',     'Celebration aur everyday cakes'),
('Cookies',   'Biscuits, rusk, nankhatai'),
('Pastries',  'Croissant, muffin, patties'),
('Mithai',    'Kaju katli, gulab jamun, barfi'),
('Beverages', 'Chai, coffee, cold drinks');

-- ================================================
-- SEED DATA: Products (tasty items!)
-- ================================================
INSERT INTO products (category_id, name, price, stock) VALUES
-- Bread
(1, 'White Bread Loaf',        120,  30),
(1, 'Whole Wheat Bread',       140,  20),
(1, 'Dinner Rolls (6 pcs)',    150,  25),
-- Cakes
(2, 'Chocolate Cake',         1200,   8),
(2, 'Red Velvet Cake',        1400,   5),
(2, 'Vanilla Cupcakes (6)',    350,  15),
(2, 'Brownie',                 130,  20),
(2, 'Black Forest Cake',      1350,   4),
-- Cookies & Rusk
(3, 'Rusk (12 pcs)',           180,  40),
(3, 'Nankhatai (10 pcs)',      260,  25),
(3, 'Choco Chip Cookies (12)', 280,  30),
(3, 'Zeera Biscuits (12)',     200,  20),
(3, 'Coconut Cookies (12)',    220,  25),
-- Pastries
(4, 'Butter Croissant',         90,  35),
(4, 'Blueberry Muffin',         80,  30),
(4, 'Chicken Patties (2)',      160,  40),
(4, 'Cinnamon Roll',            150,  18),
(4, 'Cheese Danish',            110,  20),
-- Mithai
(5, 'Kaju Katli (200g)',        400,  15),
(5, 'Gulab Jamun (6 pcs)',      200,  20),
(5, 'Sheer Khurma Tart',        200,  12),
-- Beverages
(6, 'Doodh Patti Chai',          60,  99),
(6, 'Cold Coffee',              150,  99);

-- ================================================
-- SEED DATA: Customers
-- ================================================
INSERT INTO customers (name, phone, address) VALUES
('Ghulam Abbas',     '0300-1112222', 'DHA Phase 5, Karachi'),
('Ayesha Khan',    '031333923394', 'Gulshan Block 7, Karachi'),
('Mujtaba Abro',    '0300-999999', 'PECHS Block 2, Karachi'),
('Abdul wahab',   '034992323830', 'Clifton Block 4, Karachi'),
('Tariq Mehmood',  '0311-9990000', 'North Nazimabad, Karachi');

-- ================================================
-- SEED DATA: Employees
-- ================================================
INSERT INTO employees (name, role, salary, joined_on) VALUES
('Abdukl wahab',  'Manager',  75000, '2020-01-15'),
('Ghulam abbas',   'Baker',    45000, '2021-03-10'),
('Usman Ali',     'Baker',    45000, '2021-06-20'),
('Zainab Malik',  'Cashier',  35000, '2022-01-05'),
('Imran Butt',    'Delivery', 30000, '2022-08-01');

-- ================================================
-- SEED DATA: Orders & Items & Payments
-- ================================================
INSERT INTO orders (customer_id, employee_id, status) VALUES
(1, 4, 'delivered'),
(2, 4, 'delivered'),
(3, 4, 'ready'),
(4, 4, 'pending');

-- Order 1: Ali ne rusk aur chai liya
INSERT INTO order_items (order_id, product_id, qty, unit_price) VALUES
(1, 9,  2, 180),   -- 2x Rusk
(1, 22, 3,  60);   -- 3x Chai

-- Order 2: Ayesha ne cake liya
INSERT INTO order_items (order_id, product_id, qty, unit_price) VALUES
(2, 4, 1, 1200),   -- 1x Chocolate Cake
(2, 6, 1,  350);   -- 1x Cupcakes

-- Order 3: Omar ne nankhatai aur bread liya
INSERT INTO order_items (order_id, product_id, qty, unit_price) VALUES
(3, 10, 1, 260),   -- Nankhatai
(3,  1, 1, 120);   -- White Bread

-- Order 4: Hina ne mithai order ki
INSERT INTO order_items (order_id, product_id, qty, unit_price) VALUES
(4, 19, 1, 400),   -- Kaju Katli
(4, 20, 2, 200);   -- 2x Gulab Jamun

-- Payments
INSERT INTO payments (order_id, method, amount_paid) VALUES
(1, 'cash',   540),
(2, 'card',  1600),
(3, 'cash',   380),
(4, 'online', 800);

-- Expenses
INSERT INTO expenses (title, amount, expense_date) VALUES
('Shop Rent',        55000, '2026-04-01'),
('Bijli Bill',        8500, '2026-04-30'),
('Gas Bill',          4200, '2026-04-30'),
('Oven Servicing',    3500, '2026-04-15'),
('Packaging Boxes',   6000, '2025-04-10');

-- ================================================
-- USEFUL QUERIES (Run inkay saath Ctrl+Enter)
-- ================================================

-- Sab orders dekho
SELECT o.id, c.name AS customer, e.name AS served_by,
       o.status, o.total, o.order_date
FROM orders o
JOIN customers c ON c.id = o.customer_id
JOIN employees e ON e.id = o.employee_id;

-- Kaunse products khatam honay wale hain (stock < 10)
SELECT name, price, stock
FROM products
WHERE stock < 10
ORDER BY stock ASC;

-- Total revenue aaj tak
SELECT SUM(amount_paid) AS total_revenue FROM payments;

-- Best selling products
SELECT p.name, SUM(oi.qty) AS total_sold
FROM order_items oi
JOIN products p ON p.id = oi.product_id
GROUP BY p.name
ORDER BY total_sold DESC;

-- Har mahine ki kamayi
SELECT MONTHNAME(paid_on) AS month,
       COUNT(*) AS orders,
       SUM(amount_paid) AS revenue
FROM payments
GROUP BY MONTH(paid_on)
ORDER BY MONTH(paid_on);
