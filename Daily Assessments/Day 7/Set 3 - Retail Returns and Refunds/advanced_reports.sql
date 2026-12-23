-- Day 7 - Set 3: Retail Returns and Refunds

IF DB_ID(N'RetailReturnsDB') IS NULL
    CREATE DATABASE RetailReturnsDB;
GO

USE RetailReturnsDB;
GO

-- Reset tables
IF OBJECT_ID(N'dbo.Refunds',   N'U') IS NOT NULL DROP TABLE dbo.Refunds;
IF OBJECT_ID(N'dbo.Returns',   N'U') IS NOT NULL DROP TABLE dbo.Returns;
IF OBJECT_ID(N'dbo.Customers', N'U') IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID(N'dbo.Products',  N'U') IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID(N'dbo.Employees', N'U') IS NOT NULL DROP TABLE dbo.Employees;
IF OBJECT_ID(N'dbo.Stores',    N'U') IS NOT NULL DROP TABLE dbo.Stores;
GO

CREATE TABLE dbo.Stores (
    store_id   INT         NOT NULL PRIMARY KEY,
    store_name VARCHAR(60) NOT NULL,
    region     VARCHAR(20) NOT NULL,
    city       VARCHAR(40) NOT NULL
);

CREATE TABLE dbo.Employees (
    emp_id     INT         NOT NULL PRIMARY KEY,
    emp_name   VARCHAR(60) NOT NULL,
    role       VARCHAR(40) NOT NULL,
    store_id   INT         NOT NULL FOREIGN KEY REFERENCES dbo.Stores(store_id),
    manager_id INT         NULL     FOREIGN KEY REFERENCES dbo.Employees(emp_id)
);

CREATE TABLE dbo.Products (
    product_id   INT           NOT NULL PRIMARY KEY,
    product_name VARCHAR(60)   NOT NULL,
    category     VARCHAR(30)   NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL,
    units_sold   INT           NOT NULL
);

CREATE TABLE dbo.Customers (
    customer_id   INT         NOT NULL PRIMARY KEY,
    customer_name VARCHAR(60) NOT NULL,
    city          VARCHAR(40) NOT NULL,
    email         VARCHAR(80) NOT NULL
);

CREATE TABLE dbo.Returns (
    return_id    INT         NOT NULL PRIMARY KEY,
    customer_id  INT         NOT NULL FOREIGN KEY REFERENCES dbo.Customers(customer_id),
    product_id   INT         NOT NULL FOREIGN KEY REFERENCES dbo.Products(product_id),
    store_id     INT         NOT NULL FOREIGN KEY REFERENCES dbo.Stores(store_id),
    processed_by INT         NOT NULL FOREIGN KEY REFERENCES dbo.Employees(emp_id),
    return_date  DATE        NOT NULL,
    qty_returned INT         NOT NULL,
    reason       VARCHAR(40) NOT NULL
);

CREATE TABLE dbo.Refunds (
    refund_id     INT           NOT NULL PRIMARY KEY,
    return_id     INT           NULL     FOREIGN KEY REFERENCES dbo.Returns(return_id),
    refund_date   DATE          NOT NULL,
    refund_amount DECIMAL(12,2) NOT NULL,
    refund_status VARCHAR(20)   NOT NULL,
    approved_by   INT           NOT NULL FOREIGN KEY REFERENCES dbo.Employees(emp_id)
);
GO

INSERT INTO dbo.Stores (store_id, store_name, region, city) VALUES
    (1, 'Flagship South', 'South', 'Bengaluru'),
    (2, 'Marina Mall',    'South', 'Chennai'),
    (3, 'Kochi Arcade',   'South', 'Kochi'),
    (4, 'Delhi Galleria', 'North', 'Delhi'),
    (5, 'Jaipur Plaza',   'North', 'Jaipur');

INSERT INTO dbo.Employees (emp_id, emp_name, role, store_id, manager_id) VALUES
    (1, 'Rakesh Menon', 'Regional Manager',  1, NULL),
    (2, 'Divya Sood',   'Store Manager',     1, 1),
    (3, 'Kiran Rao',    'Store Manager',     2, 1),
    (4, 'Sneha Bose',   'Store Manager',     4, 1),
    (5, 'Amit Joshi',   'Returns Associate', 1, 2),
    (6, 'Pooja Nair',   'Returns Associate', 2, 3),
    (7, 'Tarun Khanna', 'Returns Associate', 4, 4);

INSERT INTO dbo.Products (product_id, product_name, category, unit_price, units_sold) VALUES
    (10, 'Wireless Earbuds', 'Electronics', 2500.00, 100),
    (11, 'Smart Watch',      'Electronics', 8000.00,  50),
    (12, 'Running Shoes',    'Footwear',    3200.00,  80),
    (13, 'Cotton Kurta',     'Apparel',     1200.00, 150),
    (14, 'Ceramic Mug Set',  'Home',         800.00, 200),
    (15, 'Laptop Stand',     'Electronics', 1800.00,  60); -- no returns

INSERT INTO dbo.Customers (customer_id, customer_name, city, email) VALUES
    (1, 'Nikhil Verma',  'Bengaluru', 'nikhil@example.com'),
    (2, 'Shruti Iyer',   'Chennai',   'shruti@example.com'),
    (3, 'Manish Kapoor', 'Delhi',     'manish@example.com'),
    (4, 'Lakshmi Nair',  'Kochi',     'lakshmi@example.com'),
    (5, 'Vivek Arora',   'Jaipur',    'vivek@example.com'),
    (6, 'Riya Sen',      'Bengaluru', 'riya@example.com');

INSERT INTO dbo.Returns
    (return_id, customer_id, product_id, store_id, processed_by, return_date, qty_returned, reason)
VALUES
    ( 1, 1, 10, 1, 5, '2026-10-01', 5, 'Defective'),
    ( 2, 2, 10, 2, 6, '2026-10-02', 8, 'Audio issue'),
    ( 3, 3, 11, 4, 7, '2026-10-03', 4, 'Battery drain'),
    ( 4, 4, 11, 3, 6, '2026-10-04', 3, 'Dead pixel'),
    ( 5, 1, 12, 1, 5, '2026-10-05', 3, 'Wrong size'),
    ( 6, 5, 13, 5, 7, '2026-10-06', 6, 'Color fade'),
    ( 7, 2, 14, 2, 6, '2026-10-07', 2, 'Cracked'),
    ( 8, 3, 12, 4, 7, '2026-10-08', 2, 'Comfort'),
    ( 9, 6, 10, 1, 5, '2026-10-09', 1, 'Changed mind'), -- unrefunded
    (10, 4, 13, 3, 6, '2026-10-10', 4, 'Stitching');    -- unrefunded

INSERT INTO dbo.Refunds
    (refund_id, return_id, refund_date, refund_amount, refund_status, approved_by)
VALUES
    (1,    1, '2026-10-02', 12500.00, 'Completed', 2),
    (2,    2, '2026-10-03', 20000.00, 'Completed', 3),
    (3,    3, '2026-10-04', 32000.00, 'Completed', 4),
    (4,    4, '2026-10-05', 24000.00, 'Completed', 3),
    (5,    5, '2026-10-06',  9600.00, 'Completed', 2),
    (6,    6, '2026-10-07',  7200.00, 'Completed', 4),
    (7,    7, '2026-10-08',  1600.00, 'Completed', 3),
    (8,    8, '2026-10-09',  6400.00, 'Completed', 4),
    (9, NULL, '2026-10-11',  1500.00, 'Goodwill',  1); -- NULL here breaks NOT IN
GO

-- Task 1: 10 join queries

-- Q1: products with return rate > 10%
SELECT p.product_id,
       p.product_name,
       p.units_sold,
       COALESCE(SUM(r.qty_returned), 0) AS total_returned,
       CAST(COALESCE(SUM(r.qty_returned), 0) * 100.0 / p.units_sold AS DECIMAL(6,2)) AS return_rate_pct
FROM dbo.Products AS p
LEFT JOIN dbo.Returns AS r ON p.product_id = r.product_id
GROUP BY p.product_id, p.product_name, p.units_sold
HAVING (COALESCE(SUM(r.qty_returned), 0) * 100.0 / p.units_sold) > 10.0
ORDER BY return_rate_pct DESC;

-- Q2: returns with no refund yet
SELECT r.return_id,
       c.customer_name,
       p.product_name,
       r.reason
FROM dbo.Returns AS r
INNER JOIN dbo.Customers AS c  ON r.customer_id = c.customer_id
INNER JOIN dbo.Products  AS p  ON r.product_id  = p.product_id
LEFT JOIN dbo.Refunds    AS rf ON r.return_id   = rf.return_id
WHERE rf.refund_id IS NULL
ORDER BY r.return_id;

-- Q3: stores ranked by total refund value
SELECT s.store_id,
       s.store_name,
       s.region,
       COALESCE(SUM(rf.refund_amount), 0.00) AS total_refunds
FROM dbo.Stores AS s
LEFT JOIN dbo.Returns AS r  ON s.store_id  = r.store_id
LEFT JOIN dbo.Refunds AS rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name, s.region
ORDER BY total_refunds DESC;

-- Q4: employees and managers (LEFT keeps top manager)
SELECT e.emp_id,
       e.emp_name,
       e.role,
       COALESCE(m.emp_name, 'None (Top Level)') AS manager_name
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON e.manager_id = m.emp_id
ORDER BY e.emp_id;

-- Q5: returns count and units by region and reason
SELECT s.region,
       r.reason,
       COUNT(*)            AS return_count,
       SUM(r.qty_returned) AS units_returned
FROM dbo.Returns AS r
INNER JOIN dbo.Stores AS s ON r.store_id = s.store_id
GROUP BY s.region, r.reason
ORDER BY s.region, units_returned DESC;

-- Q6: products with zero returns
SELECT p.product_id,
       p.product_name,
       p.category
FROM dbo.Products AS p
LEFT JOIN dbo.Returns AS r ON p.product_id = r.product_id
WHERE r.return_id IS NULL;

-- Q7: store refund-to-return ratio (NULLIF avoids divide by zero)
SELECT s.store_id,
       s.store_name,
       COUNT(DISTINCT r.return_id)  AS total_returns,
       COUNT(DISTINCT rf.refund_id) AS refunded_returns,
       CAST(COUNT(DISTINCT rf.refund_id) * 100.0 / NULLIF(COUNT(DISTINCT r.return_id), 0) AS DECIMAL(6,2)) AS refund_completion_pct
FROM dbo.Stores AS s
LEFT JOIN dbo.Returns AS r  ON s.store_id  = r.store_id
LEFT JOIN dbo.Refunds AS rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name
ORDER BY s.store_id;

-- Q8: customers who returned items at different stores
SELECT DISTINCT
       c.customer_id,
       c.customer_name,
       r1.store_id AS store_1,
       r2.store_id AS store_2
FROM dbo.Returns AS r1
INNER JOIN dbo.Returns AS r2
    ON r1.customer_id = r2.customer_id
   AND r1.store_id    < r2.store_id
INNER JOIN dbo.Customers AS c ON r1.customer_id = c.customer_id
ORDER BY c.customer_id;

-- Q9: full reconciliation of returns and refunds
SELECT r.return_id,
       r.reason,
       rf.refund_id,
       rf.refund_status,
       rf.refund_amount
FROM dbo.Returns AS r
FULL OUTER JOIN dbo.Refunds AS rf ON r.return_id = rf.return_id
ORDER BY COALESCE(r.return_id, 999), rf.refund_id;

-- Q10: employees who approved refunds above average
SELECT DISTINCT
       e.emp_id,
       e.emp_name,
       rf.refund_id,
       rf.refund_amount
FROM dbo.Refunds AS rf
INNER JOIN dbo.Employees AS e ON rf.approved_by = e.emp_id
WHERE rf.refund_amount > (
    SELECT AVG(refund_amount) FROM dbo.Refunds
)
ORDER BY rf.refund_amount DESC;
GO

-- Task 2: NOT IN NULL pitfall vs NOT EXISTS

-- 2A: IN works fine even with NULL
SELECT r.return_id, c.customer_name
FROM dbo.Returns AS r
INNER JOIN dbo.Customers AS c ON r.customer_id = c.customer_id
WHERE r.return_id IN (SELECT rf.return_id FROM dbo.Refunds AS rf)
ORDER BY r.return_id;

-- 2B: NOT IN pitfall -> returns 0 rows because of NULL return_id in refund 9
SELECT r.return_id, c.customer_name
FROM dbo.Returns AS r
INNER JOIN dbo.Customers AS c ON r.customer_id = c.customer_id
WHERE r.return_id NOT IN (SELECT rf.return_id FROM dbo.Refunds AS rf);
-- Expected: 0 rows

-- 2C: workaround - filter out NULLs
SELECT r.return_id, c.customer_name
FROM dbo.Returns AS r
INNER JOIN dbo.Customers AS c ON r.customer_id = c.customer_id
WHERE r.return_id NOT IN (
    SELECT rf.return_id FROM dbo.Refunds AS rf WHERE rf.return_id IS NOT NULL
)
ORDER BY r.return_id;
-- Expected: 9 (Riya Sen), 10 (Lakshmi Nair)

-- 2D: NOT EXISTS fix (safe with NULLs)
SELECT r.return_id, c.customer_name
FROM dbo.Returns AS r
INNER JOIN dbo.Customers AS c ON r.customer_id = c.customer_id
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Refunds AS rf
    WHERE rf.return_id = r.return_id
)
ORDER BY r.return_id;
-- Expected: 9 (Riya Sen), 10 (Lakshmi Nair)
GO

-- Task 3: ANY and ALL within same region

-- 3A: > ALL other stores in the same region
SELECT s1.store_id,
       s1.store_name,
       s1.region,
       COALESCE(SUM(rf1.refund_amount), 0.00) AS store_refunds
FROM dbo.Stores AS s1
LEFT JOIN dbo.Returns AS r1  ON s1.store_id  = r1.store_id
LEFT JOIN dbo.Refunds AS rf1 ON r1.return_id = rf1.return_id
GROUP BY s1.store_id, s1.store_name, s1.region
HAVING COALESCE(SUM(rf1.refund_amount), 0.00) > ALL (
    SELECT COALESCE(SUM(rf2.refund_amount), 0.00)
    FROM dbo.Stores AS s2
    LEFT JOIN dbo.Returns AS r2  ON s2.store_id  = r2.store_id
    LEFT JOIN dbo.Refunds AS rf2 ON r2.return_id = rf2.return_id
    WHERE s2.region   = s1.region
      AND s2.store_id <> s1.store_id
    GROUP BY s2.store_id
)
ORDER BY s1.region, store_refunds DESC;
-- Expected: Kochi Arcade (24000), Delhi Galleria (38400)

-- 3B: > ANY other store in the same region
SELECT s1.store_id,
       s1.store_name,
       s1.region,
       COALESCE(SUM(rf1.refund_amount), 0.00) AS store_refunds
FROM dbo.Stores AS s1
LEFT JOIN dbo.Returns AS r1  ON s1.store_id  = r1.store_id
LEFT JOIN dbo.Refunds AS rf1 ON r1.return_id = rf1.return_id
GROUP BY s1.store_id, s1.store_name, s1.region
HAVING COALESCE(SUM(rf1.refund_amount), 0.00) > ANY (
    SELECT COALESCE(SUM(rf2.refund_amount), 0.00)
    FROM dbo.Stores AS s2
    LEFT JOIN dbo.Returns AS r2  ON s2.store_id  = r2.store_id
    LEFT JOIN dbo.Refunds AS rf2 ON r2.return_id = rf2.return_id
    WHERE s2.region   = s1.region
      AND s2.store_id <> s1.store_id
    GROUP BY s2.store_id
)
ORDER BY s1.region, store_refunds DESC;
-- Expected: Delhi Galleria (38400), Kochi Arcade (24000), Flagship South (22100)
GO

-- Task 4: two nested subqueries

-- Products with total refund > avg product refund (22,660.00)
SELECT p.product_id,
       p.product_name,
       SUM(rf.refund_amount) AS total_refund
FROM dbo.Products AS p
INNER JOIN dbo.Returns AS r  ON p.product_id = r.product_id
INNER JOIN dbo.Refunds AS rf ON r.return_id  = rf.return_id
GROUP BY p.product_id, p.product_name
HAVING SUM(rf.refund_amount) > (
    SELECT AVG(prod_total)
    FROM (
        SELECT SUM(rf2.refund_amount) AS prod_total
        FROM dbo.Returns AS r2
        INNER JOIN dbo.Refunds AS rf2 ON r2.return_id = rf2.return_id
        GROUP BY r2.product_id
    ) AS x
)
ORDER BY total_refund DESC;
-- Expected: Smart Watch (56000), Wireless Earbuds (32500)

-- Highest refund store in each region
SELECT st.region,
       st.store_id,
       st.store_name,
       SUM(rf.refund_amount) AS store_refunds
FROM dbo.Stores AS st
INNER JOIN dbo.Returns AS r  ON st.store_id  = r.store_id
INNER JOIN dbo.Refunds AS rf ON r.return_id  = rf.return_id
GROUP BY st.region, st.store_id, st.store_name
HAVING SUM(rf.refund_amount) = (
    SELECT MAX(reg_total)
    FROM (
        SELECT s2.store_id, SUM(rf2.refund_amount) AS reg_total
        FROM dbo.Stores AS s2
        INNER JOIN dbo.Returns AS r2  ON s2.store_id  = r2.store_id
        INNER JOIN dbo.Refunds AS rf2 ON r2.return_id = rf2.return_id
        WHERE s2.region = st.region
        GROUP BY s2.store_id
    ) AS t
)
ORDER BY st.region;
-- Expected: North -> Delhi Galleria (38400), South -> Kochi Arcade (24000)
GO
