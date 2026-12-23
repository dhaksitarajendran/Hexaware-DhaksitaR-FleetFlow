-- Day 7 - Set 1: Logistics Shipment Analysis

IF DB_ID(N'LogisticsDB') IS NULL
    CREATE DATABASE LogisticsDB;
GO

USE LogisticsDB;
GO

-- Reset tables
IF OBJECT_ID(N'dbo.DeliveryEvents', N'U') IS NOT NULL DROP TABLE dbo.DeliveryEvents;
IF OBJECT_ID(N'dbo.Shipments',      N'U') IS NOT NULL DROP TABLE dbo.Shipments;
IF OBJECT_ID(N'dbo.Employees',      N'U') IS NOT NULL DROP TABLE dbo.Employees;
IF OBJECT_ID(N'dbo.Customers',      N'U') IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID(N'dbo.Carriers',       N'U') IS NOT NULL DROP TABLE dbo.Carriers;
IF OBJECT_ID(N'dbo.Hubs',           N'U') IS NOT NULL DROP TABLE dbo.Hubs;
GO

CREATE TABLE dbo.Hubs (
    hub_id   INT          NOT NULL PRIMARY KEY,
    hub_name VARCHAR(60)  NOT NULL,
    city     VARCHAR(40)  NOT NULL,
    region   VARCHAR(20)  NOT NULL
);

CREATE TABLE dbo.Carriers (
    carrier_id   INT         NOT NULL PRIMARY KEY,
    carrier_name VARCHAR(50) NOT NULL,
    service_tier VARCHAR(20) NOT NULL
);

CREATE TABLE dbo.Customers (
    customer_id   INT         NOT NULL PRIMARY KEY,
    customer_name VARCHAR(60) NOT NULL,
    tier          VARCHAR(20) NOT NULL,
    city          VARCHAR(40) NOT NULL
);

CREATE TABLE dbo.Employees (
    emp_id     INT         NOT NULL PRIMARY KEY,
    emp_name   VARCHAR(60) NOT NULL,
    role       VARCHAR(40) NOT NULL,
    hub_id     INT         NOT NULL FOREIGN KEY REFERENCES dbo.Hubs(hub_id),
    manager_id INT         NULL     FOREIGN KEY REFERENCES dbo.Employees(emp_id)
);

CREATE TABLE dbo.Shipments (
    shipment_id   INT            NOT NULL PRIMARY KEY,
    customer_id   INT            NOT NULL FOREIGN KEY REFERENCES dbo.Customers(customer_id),
    carrier_id    INT            NULL     FOREIGN KEY REFERENCES dbo.Carriers(carrier_id),
    origin_hub_id INT            NOT NULL FOREIGN KEY REFERENCES dbo.Hubs(hub_id),
    dest_hub_id   INT            NOT NULL FOREIGN KEY REFERENCES dbo.Hubs(hub_id),
    expected_days INT            NOT NULL,
    actual_days   INT            NOT NULL,
    shipping_cost DECIMAL(10,2)  NOT NULL,
    ship_date     DATE           NOT NULL,
    status        VARCHAR(20)    NOT NULL,
    handled_by    INT            NOT NULL FOREIGN KEY REFERENCES dbo.Employees(emp_id)
);

CREATE TABLE dbo.DeliveryEvents (
    event_id    INT          NOT NULL PRIMARY KEY,
    shipment_id INT          NOT NULL FOREIGN KEY REFERENCES dbo.Shipments(shipment_id),
    event_time  DATETIME2    NOT NULL,
    event_type  VARCHAR(30)  NOT NULL,
    location    VARCHAR(60)  NOT NULL,
    notes       VARCHAR(120) NULL
);
GO

INSERT INTO dbo.Hubs (hub_id, hub_name, city, region) VALUES
    (1, 'Mumbai Central', 'Mumbai',    'West'),
    (2, 'Delhi North',    'Delhi',     'North'),
    (3, 'Bengaluru Tech', 'Bengaluru', 'South'),
    (4, 'Chennai Port',   'Chennai',   'South'),
    (5, 'Kochi Coastal',  'Kochi',     'South'); -- no outbound shipments

INSERT INTO dbo.Carriers (carrier_id, carrier_name, service_tier) VALUES
    (1, 'FastFreight',  'Express'),
    (2, 'SwiftHaul',    'Standard'),
    (3, 'MetroExpress', 'Express'),
    (4, 'CoastalLine',  'Economy'),
    (5, 'ReserveAir',   'Express'); -- unused carrier

INSERT INTO dbo.Customers (customer_id, customer_name, tier, city) VALUES
    (1, 'Apex Retail',   'Enterprise', 'Mumbai'), -- shipped to all 5 hubs
    (2, 'Nova Pharma',   'Enterprise', 'Delhi'),
    (3, 'GreenMart',     'SMB',        'Bengaluru'),
    (4, 'Zenith Auto',   'Enterprise', 'Chennai'),
    (5, 'Quiet Traders', 'SMB',        'Pune');   -- no shipments

INSERT INTO dbo.Employees (emp_id, emp_name, role, hub_id, manager_id) VALUES
    (1, 'Arjun Mehta',   'VP Operations', 1, NULL),
    (2, 'Priya Nair',    'Hub Manager',   1, 1),
    (3, 'Rohan Das',     'Hub Manager',   2, 1),
    (4, 'Kavya Iyer',    'Hub Manager',   3, 1),
    (5, 'Vikram Rao',    'Dispatch Lead', 1, 2),
    (6, 'Neha Verma',    'Dispatch Lead', 2, 3),
    (7, 'Suresh Pillai', 'Coordinator',   3, 4);

INSERT INTO dbo.Shipments
    (shipment_id, customer_id, carrier_id, origin_hub_id, dest_hub_id,
     expected_days, actual_days, shipping_cost, ship_date, status, handled_by)
VALUES
    (101, 1, 1,    1, 2, 2, 5, 4500.00, '2026-10-01', 'Delivered',  5),
    (102, 1, 2,    1, 3, 3, 4, 3800.00, '2026-10-02', 'Delivered',  5),
    (103, 1, 3,    1, 4, 2, 2, 4200.00, '2026-10-03', 'Delivered',  2),
    (104, 1, 4,    2, 5, 4, 8, 2900.00, '2026-10-04', 'Delivered',  6),
    (105, 1, 1,    2, 1, 2, 6, 5100.00, '2026-10-05', 'Delivered',  6),
    (106, 2, 2,    2, 3, 3, 3, 3400.00, '2026-10-05', 'Delivered',  3),
    (107, 2, 4,    3, 4, 3, 7, 2600.00, '2026-10-06', 'Delivered',  7),
    (108, 3, 3,    3, 1, 2, 3, 4900.00, '2026-10-07', 'Delivered',  4),
    (109, 3, 1,    3, 2, 2, 1, 3900.00, '2026-10-08', 'Delivered',  7),
    (110, 4, 2,    4, 1, 3, 6, 3600.00, '2026-10-08', 'Delivered',  4),
    (111, 4, 4,    4, 3, 3, 6, 2100.00, '2026-10-09', 'Delivered',  7),
    (112, 4, 3,    4, 2, 2, 2, 4400.00, '2026-10-10', 'In Transit', 2),
    (113, 2, NULL, 1, 5, 3, 3, 3100.00, '2026-10-11', 'Pending',    5), -- unassigned carrier
    (114, 3, 1,    2, 4, 2, 5, 4600.00, '2026-10-12', 'Delayed',    6);

INSERT INTO dbo.DeliveryEvents
    (event_id, shipment_id, event_time, event_type, location, notes)
VALUES
    (1, 101, '2026-10-01T08:00:00', 'Dispatched', 'Mumbai Central', 'Left origin hub'),
    (2, 101, '2026-10-04T14:30:00', 'Delayed',    'Jaipur Transit', 'Heavy rain'),
    (3, 101, '2026-10-06T10:15:00', 'Delivered',  'Delhi North',    'Signed by dock mgr'),
    (4, 104, '2026-10-04T09:00:00', 'Dispatched', 'Delhi North',    'Loaded on CoastalLine'),
    (5, 104, '2026-10-12T16:00:00', 'Delivered',  'Kochi Coastal',  'Completed with delay'),
    (6, 112, '2026-10-10T07:45:00', 'Dispatched', 'Chennai Port',   'Departed on schedule'),
    (7, 114, '2026-10-12T08:30:00', 'Dispatched', 'Delhi North',    'Priority air-road'),
    (8, 114, '2026-10-14T11:00:00', 'Delayed',    'Hyderabad',      'Vehicle breakdown');
GO

-- Task 1: 10 join queries

-- Q1: delayed shipments > 2 days
SELECT s.shipment_id,
       c.carrier_name,
       cu.customer_name,
       (s.actual_days - s.expected_days) AS delay_days,
       s.status
FROM dbo.Shipments AS s
INNER JOIN dbo.Carriers  AS c  ON s.carrier_id  = c.carrier_id
INNER JOIN dbo.Customers AS cu ON s.customer_id = cu.customer_id
WHERE (s.actual_days - s.expected_days) > 2
ORDER BY delay_days DESC, s.shipment_id;

-- Q2: hubs with no outbound shipments
SELECT h.hub_id,
       h.hub_name,
       h.city
FROM dbo.Hubs AS h
LEFT JOIN dbo.Shipments AS s ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;

-- Q3: all carriers vs all shipments (shows ReserveAir and shipment 113)
SELECT c.carrier_id,
       c.carrier_name,
       s.shipment_id,
       s.status
FROM dbo.Carriers AS c
FULL OUTER JOIN dbo.Shipments AS s ON c.carrier_id = s.carrier_id
ORDER BY c.carrier_id, s.shipment_id;

-- Q4: employees with supervisors (LEFT keeps VP)
SELECT e.emp_id,
       e.emp_name,
       e.role,
       COALESCE(m.emp_name, 'None (Top Level)') AS supervisor_name
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON e.manager_id = m.emp_id
ORDER BY e.emp_id;

-- Q5: customer total spend (includes 0 shipments)
SELECT cu.customer_id,
       cu.customer_name,
       COUNT(s.shipment_id)                  AS shipment_count,
       COALESCE(SUM(s.shipping_cost), 0.00)  AS total_spend
FROM dbo.Customers AS cu
LEFT JOIN dbo.Shipments AS s ON cu.customer_id = s.customer_id
GROUP BY cu.customer_id, cu.customer_name
ORDER BY total_spend DESC;

-- Q6: delivery events for In Transit or Delayed shipments
SELECT s.shipment_id,
       c.carrier_name,
       de.event_time,
       de.event_type,
       de.location
FROM dbo.Shipments AS s
INNER JOIN dbo.DeliveryEvents AS de ON s.shipment_id = de.shipment_id
INNER JOIN dbo.Carriers       AS c  ON s.carrier_id  = c.carrier_id
WHERE s.status IN ('In Transit', 'Delayed')
ORDER BY s.shipment_id, de.event_time;

-- Q7: unique shipment pairs with same origin hub and carrier
SELECT s1.shipment_id AS ship_1,
       s2.shipment_id AS ship_2,
       s1.origin_hub_id,
       s1.carrier_id
FROM dbo.Shipments AS s1
INNER JOIN dbo.Shipments AS s2
    ON s1.origin_hub_id = s2.origin_hub_id
   AND s1.carrier_id    = s2.carrier_id
   AND s1.shipment_id   < s2.shipment_id
ORDER BY s1.shipment_id, s2.shipment_id;

-- Q8: route summary (cast to avoid integer division)
SELECT oh.city AS origin_city,
       dh.city AS dest_city,
       COUNT(*) AS shipment_count,
       CAST(AVG(CAST(s.actual_days - s.expected_days AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS avg_delay
FROM dbo.Shipments AS s
INNER JOIN dbo.Hubs AS oh ON s.origin_hub_id = oh.hub_id
INNER JOIN dbo.Hubs AS dh ON s.dest_hub_id   = dh.hub_id
GROUP BY oh.city, dh.city
ORDER BY origin_city, dest_city;

-- Q9: shipments handled by employees whose manager is at a different hub
SELECT s.shipment_id,
       e.emp_name AS handler,
       e.hub_id   AS handler_hub,
       m.emp_name AS manager,
       m.hub_id   AS manager_hub
FROM dbo.Shipments AS s
INNER JOIN dbo.Employees AS e ON s.handled_by = e.emp_id
INNER JOIN dbo.Employees AS m ON e.manager_id = m.emp_id
WHERE e.hub_id <> m.hub_id
ORDER BY s.shipment_id;

-- Q10: hubs vs outbound shipment counts
SELECT h.hub_id,
       h.hub_name,
       COUNT(s.shipment_id) AS outbound_shipments
FROM dbo.Hubs AS h
FULL OUTER JOIN dbo.Shipments AS s ON h.hub_id = s.origin_hub_id
GROUP BY h.hub_id, h.hub_name
ORDER BY h.hub_id;
GO

-- Task 2: subqueries

-- 2A: IN - shipments going to South region hubs
SELECT s.shipment_id,
       s.dest_hub_id,
       s.shipping_cost
FROM dbo.Shipments AS s
WHERE s.dest_hub_id IN (
    SELECT h.hub_id
    FROM dbo.Hubs AS h
    WHERE h.region = 'South'
)
ORDER BY s.shipment_id;

-- 2B: EXISTS - customers with at least one shipment delayed > 2 days
SELECT cu.customer_id,
       cu.customer_name
FROM dbo.Customers AS cu
WHERE EXISTS (
    SELECT 1
    FROM dbo.Shipments AS s
    WHERE s.customer_id = cu.customer_id
      AND (s.actual_days - s.expected_days) > 2
)
ORDER BY cu.customer_id;

-- 2C: relational division (double NOT EXISTS) - customers who shipped to every hub
SELECT cu.customer_id,
       cu.customer_name
FROM dbo.Customers AS cu
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Hubs AS h
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.Shipments AS s
        WHERE s.customer_id = cu.customer_id
          AND s.dest_hub_id = h.hub_id
    )
);
-- Expected: Apex Retail

-- 2D: carriers with avg delay above overall avg (1.92)
SELECT c.carrier_id,
       c.carrier_name,
       CAST(AVG(CAST(s.actual_days - s.expected_days AS DECIMAL(10,2))) AS DECIMAL(10,2)) AS avg_delay
FROM dbo.Carriers AS c
INNER JOIN dbo.Shipments AS s ON c.carrier_id = s.carrier_id
GROUP BY c.carrier_id, c.carrier_name
HAVING AVG(CAST(s.actual_days - s.expected_days AS DECIMAL(10,2))) > (
    SELECT AVG(CAST(actual_days - expected_days AS DECIMAL(10,2)))
    FROM dbo.Shipments
    WHERE carrier_id IS NOT NULL
)
ORDER BY avg_delay DESC;
-- Expected: CoastalLine (3.67), FastFreight (2.25)

-- 2E: > ANY Economy shipment (> 2100.00)
SELECT s.shipment_id,
       s.shipping_cost
FROM dbo.Shipments AS s
WHERE s.shipping_cost > ANY (
    SELECT s2.shipping_cost
    FROM dbo.Shipments AS s2
    INNER JOIN dbo.Carriers AS c2 ON s2.carrier_id = c2.carrier_id
    WHERE c2.service_tier = 'Economy'
)
ORDER BY s.shipping_cost;

-- 2F: > ALL Economy shipments (> 2900.00)
SELECT s.shipment_id,
       s.shipping_cost
FROM dbo.Shipments AS s
WHERE s.shipping_cost > ALL (
    SELECT s2.shipping_cost
    FROM dbo.Shipments AS s2
    INNER JOIN dbo.Carriers AS c2 ON s2.carrier_id = c2.carrier_id
    WHERE c2.service_tier = 'Economy'
)
ORDER BY s.shipping_cost;
GO

-- Task 3: subquery rewrites as joins

-- Rewrite A: 2A using INNER JOIN
SELECT s.shipment_id,
       s.dest_hub_id,
       s.shipping_cost
FROM dbo.Shipments AS s
INNER JOIN dbo.Hubs AS h ON s.dest_hub_id = h.hub_id
WHERE h.region = 'South'
ORDER BY s.shipment_id;

-- Rewrite B: 2B using INNER JOIN + DISTINCT
SELECT DISTINCT
       cu.customer_id,
       cu.customer_name
FROM dbo.Customers AS cu
INNER JOIN dbo.Shipments AS s ON cu.customer_id = s.customer_id
WHERE (s.actual_days - s.expected_days) > 2
ORDER BY cu.customer_id;
GO

-- Task 4: nested subquery - 2nd-highest shipping cost per origin hub
SELECT h.hub_id,
       h.hub_name,
       s.shipment_id,
       s.shipping_cost
FROM dbo.Shipments AS s
INNER JOIN dbo.Hubs AS h ON s.origin_hub_id = h.hub_id
WHERE s.shipping_cost = (
    SELECT MAX(s2.shipping_cost)
    FROM dbo.Shipments AS s2
    WHERE s2.origin_hub_id = s.origin_hub_id
      AND s2.shipping_cost < (
          SELECT MAX(s3.shipping_cost)
          FROM dbo.Shipments AS s3
          WHERE s3.origin_hub_id = s.origin_hub_id
      )
)
ORDER BY h.hub_id;
-- Expected: Hub 1 -> 103 (4200), Hub 2 -> 114 (4600), Hub 3 -> 109 (3900), Hub 4 -> 110 (3600)
GO
