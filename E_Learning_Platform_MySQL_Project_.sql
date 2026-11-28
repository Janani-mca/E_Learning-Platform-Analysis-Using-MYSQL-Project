
-- PROJECT: Analyzing E-Learning Platform Purchases using MySQL
-- Module: Data Analytics - Module End Assignment 3

-- 1. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS elearning_platform;
USE elearning_platform;

-- Optional: remove existing tables so this script can be rerun safely.
DROP TABLE IF EXISTS purchases;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS learners;

-- 2. CREATE TABLES
CREATE TABLE learners (
    learner_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    country VARCHAR(60) NOT NULL
);

CREATE TABLE courses (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(120) NOT NULL,
    category VARCHAR(60) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE purchases (
    purchase_id INT PRIMARY KEY,
    learner_id INT NOT NULL,
    course_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    purchase_date DATE NOT NULL,
    CONSTRAINT fk_purchases_learner
        FOREIGN KEY (learner_id) REFERENCES learners(learner_id),
    CONSTRAINT fk_purchases_course
        FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- 3. INSERT SAMPLE DATA
INSERT INTO learners (learner_id, full_name, country) VALUES
(1, 'Asha Kumar', 'India'),
(2, 'Rahul Sharma', 'India'),
(3, 'Maria Garcia', 'USA'),
(4, 'Chen Wei', 'Singapore'),
(5, 'Daniel Smith', 'United Kingdom');

INSERT INTO courses (course_id, course_name, category, unit_price) VALUES
(101, 'SQL Basics', 'Data Analytics', 499.00),
(102, 'Python for Data Science', 'Data Science', 799.00),
(103, 'Power BI Dashboard', 'Data Analytics', 599.00),
(104, 'Advanced Excel', 'Business', 399.00),
(105, 'Machine Learning Fundamentals', 'Artificial Intelligence', 999.00);

INSERT INTO purchases
(purchase_id, learner_id, course_id, quantity, purchase_date) VALUES
(1001, 1, 101, 2, '2026-01-05'),
(1002, 1, 102, 1, '2026-01-08'),
(1003, 2, 101, 1, '2026-01-10'),
(1004, 2, 103, 2, '2026-01-12'),
(1005, 3, 102, 1, '2026-01-15'),
(1006, 3, 104, 1, '2026-01-18'),
(1007, 4, 103, 1, '2026-01-20'),
(1008, 5, 101, 1, '2026-01-22');

-- 4. VERIFY TABLES AND SAMPLE DATA
SELECT * FROM learners;
SELECT * FROM courses;
SELECT * FROM purchases;

-- 5. DATA EXPLORATION USING JOINS

-- 5A. INNER JOIN: show only records with matching learner, purchase and course.
SELECT
    l.learner_id,
    l.full_name AS learner_name,
    l.country,
    c.course_name,
    c.category,
    p.quantity,
    FORMAT(p.quantity * c.unit_price, 2) AS total_amount,
    p.purchase_date
FROM learners AS l
INNER JOIN purchases AS p
    ON l.learner_id = p.learner_id
INNER JOIN courses AS c
    ON p.course_id = c.course_id
ORDER BY total_amount DESC;

-- 5B. LEFT JOIN: show every learner, including learners with no purchases.
SELECT
    l.learner_id,
    l.full_name AS learner_name,
    c.course_name,
    c.category,
    p.quantity,
    FORMAT(COALESCE(p.quantity * c.unit_price, 0), 2) AS total_amount,
    p.purchase_date
FROM learners AS l
LEFT JOIN purchases AS p
    ON l.learner_id = p.learner_id
LEFT JOIN courses AS c
    ON p.course_id = c.course_id
ORDER BY l.learner_id, p.purchase_date;

-- 5C. RIGHT JOIN: show every course, including courses never purchased.
SELECT
    c.course_id,
    c.course_name,
    c.category,
    l.full_name AS learner_name,
    p.quantity,
    FORMAT(COALESCE(p.quantity * c.unit_price, 0), 2) AS total_amount,
    p.purchase_date
FROM purchases AS p
RIGHT JOIN courses AS c
    ON p.course_id = c.course_id
LEFT JOIN learners AS l
    ON p.learner_id = l.learner_id
ORDER BY c.course_id, p.purchase_date;

-- 6. ANALYTICAL QUERIES

-- Q1. Each learner's total spending and country.
SELECT
    l.learner_id,
    l.full_name AS learner_name,
    l.country,
    FORMAT(COALESCE(SUM(p.quantity * c.unit_price), 0), 2) AS total_spending
FROM learners AS l
LEFT JOIN purchases AS p
    ON l.learner_id = p.learner_id
LEFT JOIN courses AS c
    ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name, l.country
ORDER BY COALESCE(SUM(p.quantity * c.unit_price), 0) DESC;

-- Q2. Top 3 most purchased courses based on total quantity sold.
SELECT
    c.course_id,
    c.course_name,
    SUM(p.quantity) AS total_quantity_sold
FROM courses AS c
INNER JOIN purchases AS p
    ON c.course_id = p.course_id
GROUP BY c.course_id, c.course_name
ORDER BY total_quantity_sold DESC
LIMIT 3;

-- Q3. Category-wise total revenue and number of unique learners.
SELECT
    c.category,
    FORMAT(COALESCE(SUM(p.quantity * c.unit_price), 0), 2) AS total_revenue,
    COUNT(DISTINCT p.learner_id) AS unique_learners
FROM courses AS c
LEFT JOIN purchases AS p
    ON c.course_id = p.course_id
GROUP BY c.category
ORDER BY COALESCE(SUM(p.quantity * c.unit_price), 0) DESC;

-- Q4. Learners who purchased courses from more than one category.
SELECT
    l.learner_id,
    l.full_name AS learner_name,
    COUNT(DISTINCT c.category) AS category_count
FROM learners AS l
INNER JOIN purchases AS p
    ON l.learner_id = p.learner_id
INNER JOIN courses AS c
    ON p.course_id = c.course_id
GROUP BY l.learner_id, l.full_name
HAVING COUNT(DISTINCT c.category) > 1
ORDER BY category_count DESC, learner_name;

-- Q5. Courses that have not been purchased.
SELECT
    c.course_id,
    c.course_name,
    c.category,
    FORMAT(c.unit_price, 2) AS unit_price
FROM courses AS c
LEFT JOIN purchases AS p
    ON c.course_id = p.course_id
WHERE p.purchase_id IS NULL
ORDER BY c.course_id;


-- END OF PROJECT

