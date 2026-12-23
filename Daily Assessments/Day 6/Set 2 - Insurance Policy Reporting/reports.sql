-- Day 6 - Set 2: Insurance Policy Reporting (reference date: 2026-10-14)

IF DB_ID(N'InsuranceReportDB') IS NULL
BEGIN
    CREATE DATABASE InsuranceReportDB;
END;
GO

USE InsuranceReportDB;
GO

DROP TABLE IF EXISTS dbo.claims;
DROP TABLE IF EXISTS dbo.premiums;
DROP TABLE IF EXISTS dbo.policies;
DROP TABLE IF EXISTS dbo.products;
DROP TABLE IF EXISTS dbo.agents;
DROP TABLE IF EXISTS dbo.customers;
GO

CREATE TABLE dbo.customers (
    customer_id     INT             PRIMARY KEY,
    full_name       NVARCHAR(100)   NOT NULL,
    date_of_birth   DATE            NOT NULL,
    city            NVARCHAR(60)    NOT NULL
);

CREATE TABLE dbo.agents (
    agent_id        INT             PRIMARY KEY,
    agent_name      NVARCHAR(100)   NOT NULL,
    region          NVARCHAR(40)    NOT NULL
);

CREATE TABLE dbo.products (
    product_id      INT             PRIMARY KEY,
    product_name    NVARCHAR(100)   NOT NULL,
    category        NVARCHAR(40)    NOT NULL
);

CREATE TABLE dbo.policies (
    policy_id       INT             PRIMARY KEY,
    policy_number   VARCHAR(20)     NOT NULL UNIQUE,
    customer_id     INT             NOT NULL REFERENCES dbo.customers (customer_id),
    product_id      INT             NOT NULL REFERENCES dbo.products (product_id),
    agent_id        INT             NOT NULL REFERENCES dbo.agents (agent_id),
    start_date      DATE            NOT NULL,
    end_date        DATE            NOT NULL,
    annual_premium  DECIMAL(12, 2)  NOT NULL CHECK (annual_premium >= 0),
    status          VARCHAR(20)     NOT NULL
);

CREATE TABLE dbo.premiums (
    premium_id      INT             PRIMARY KEY,
    policy_id       INT             NOT NULL REFERENCES dbo.policies (policy_id),
    paid_date       DATE            NOT NULL,
    amount          DECIMAL(12, 2)  NOT NULL CHECK (amount > 0)
);

CREATE TABLE dbo.claims (
    claim_id        INT             PRIMARY KEY,
    policy_id       INT             NOT NULL REFERENCES dbo.policies (policy_id),
    claim_date      DATE            NOT NULL,
    claim_amount    DECIMAL(12, 2)  NOT NULL CHECK (claim_amount >= 0),
    status          VARCHAR(20)     NOT NULL
);
GO

INSERT INTO dbo.customers (customer_id, full_name, date_of_birth, city) VALUES
    (1, N'Kavya Raman',       '1999-05-10', N'Chennai'),
    (2, N'Nikhil Rao',        '1990-02-14', N'Bengaluru'),
    (3, N'Sonia Desai',       '1985-11-20', N'Mumbai'),
    (4, N'Rajeshwari Iyer',   '1974-08-03', N'Chennai'),
    (5, N'Harish Kulkarni',   '1969-01-25', N'Pune'),
    (6, N'Gopalakrishnan S',  '1960-06-15', N'Coimbatore'),
    (7, N'Aarti Joshi',       '2000-09-01', N'Hyderabad'),
    (8, N'Vivek Malhotra',    '1962-03-30', N'New Delhi');

INSERT INTO dbo.agents (agent_id, agent_name, region) VALUES
    (1, N'Deepak Nair',     N'South'),
    (2, N'Swati Sharma',    N'West'),
    (3, N'Ramesh Babu',     N'South'),
    (4, N'Anjali Verma',    N'North'),
    (5, N'Suresh Patil',    N'West'),
    (6, N'Lakshmi Menon',   N'South');

INSERT INTO dbo.products (product_id, product_name, category) VALUES
    (10, N'Term Life Shield',   N'Life'),
    (20, N'Family Health Plus', N'Health'),
    (30, N'Motor Comprehensive',N'Motor'),
    (40, N'Home Protect Max',   N'Property');

-- policies 1-3 expire within 30 days of 2026-10-14
INSERT INTO dbo.policies (policy_id, policy_number, customer_id, product_id, agent_id, start_date, end_date, annual_premium, status) VALUES
    (1,  'POL-2025-100001', 1, 10, 1, '2025-10-25', '2026-10-25', 12000.00, 'Active'),
    (2,  'POL-2025-100002', 2, 20, 1, '2025-11-05', '2026-11-05', 24000.00, 'Active'),
    (3,  'POL-2025-100003', 3, 30, 2, '2025-11-12', '2026-11-12', 18000.00, 'Active'),
    (4,  'POL-2026-200004', 2, 10, 2, '2026-07-10', '2027-07-10', 15000.00, 'Active'),
    (5,  'POL-2026-200005', 4, 20, 3, '2026-07-22', '2027-07-22', 30000.00, 'Active'),
    (6,  'POL-2026-200006', 5, 40, 4, '2026-08-05', '2027-08-05', 20000.00, 'Active'),
    (7,  'POL-2026-200007', 6, 20, 1, '2026-08-19', '2027-08-19', 42000.00, 'Active'),
    (8,  'POL-2026-200008', 4, 30, 5, '2026-09-04', '2027-09-04', 16000.00, 'Active'),
    (9,  'POL-2026-200009', 7, 30, 3, '2026-09-18', '2027-09-18', 14000.00, 'Active'),
    (10, 'POL-2026-200010', 8, 20, 4, '2026-10-02', '2027-10-02', 40000.00, 'Active'),
    (11, 'POL-2025-100011', 3, 40, 6, '2025-09-01', '2026-09-01', 10000.00, 'Expired'),
    (12, 'POL-2026-200012', 1, 20, 5, '2026-10-08', '2027-10-08', 18000.00, 'Active');

INSERT INTO dbo.premiums (premium_id, policy_id, paid_date, amount) VALUES
    (1,  1, '2025-10-25', 12000.00),
    (2,  2, '2025-11-05', 12000.00),
    (3,  2, '2026-05-05', 12000.00),
    (4,  3, '2025-11-12', 18000.00),
    (5,  4, '2026-07-10', 15000.00),
    (6,  5, '2026-07-22', 30000.00),
    (7,  6, '2026-08-05', 20000.00),
    (8,  7, '2026-08-19', 21000.00),
    (9,  7, '2026-09-19', 21000.00),
    (10, 8, '2026-09-04', 16000.00),
    (11, 9, '2026-09-18', 14000.00),
    (12,10, '2026-10-02', 40000.00),
    (13,11, '2025-09-01', 10000.00),
    (14,12, '2026-10-08', 18000.00);

INSERT INTO dbo.claims (claim_id, policy_id, claim_date, claim_amount, status) VALUES
    (1, 2, '2026-06-12', 15000.00, 'Settled'),
    (2, 3, '2026-07-04', 12000.00, 'Settled'),
    (3, 5, '2026-08-28', 25000.00, 'Approved'),
    (4, 7, '2026-09-10', 32000.00, 'UnderReview'),
    (5, 9, '2026-09-30',  8000.00, 'Settled');
GO

DECLARE @AsOfDate DATE = '2026-10-14';

-- Q1: policies expiring in next 30 days
SELECT
    p.policy_number,
    c.full_name AS customer_name,
    pr.product_name,
    p.end_date,
    DATEDIFF(DAY, @AsOfDate, p.end_date) AS days_to_expiry
FROM dbo.policies AS p
INNER JOIN dbo.customers AS c ON c.customer_id = p.customer_id
INNER JOIN dbo.products AS pr ON pr.product_id = p.product_id
WHERE p.status = 'Active'
  AND p.end_date BETWEEN @AsOfDate AND DATEADD(DAY, 30, @AsOfDate)
ORDER BY p.end_date ASC;

-- Q2: premium collected per product
SELECT
    pr.product_id,
    pr.product_name,
    SUM(pm.amount) AS total_premium_collected
FROM dbo.products AS pr
INNER JOIN dbo.policies AS p ON p.product_id = pr.product_id
INNER JOIN dbo.premiums AS pm ON pm.policy_id = p.policy_id
GROUP BY pr.product_id, pr.product_name
ORDER BY total_premium_collected DESC;

-- Q3: customers with more than one active policy
SELECT
    c.customer_id,
    c.full_name,
    COUNT(p.policy_id) AS active_policy_count,
    SUM(p.annual_premium) AS total_annual_premium
FROM dbo.customers AS c
INNER JOIN dbo.policies AS p ON p.customer_id = c.customer_id
WHERE p.status = 'Active'
GROUP BY c.customer_id, c.full_name
HAVING COUNT(p.policy_id) > 1
ORDER BY active_policy_count DESC, total_annual_premium DESC;

-- Q4: claim ratio per product (claims / premium * 100)
WITH ProdPremium AS (
    SELECT p.product_id, SUM(pm.amount) AS total_premium
    FROM dbo.policies AS p
    INNER JOIN dbo.premiums AS pm ON pm.policy_id = p.policy_id
    GROUP BY p.product_id
),
ProdClaims AS (
    SELECT p.product_id, SUM(cl.claim_amount) AS total_claims
    FROM dbo.policies AS p
    INNER JOIN dbo.claims AS cl ON cl.policy_id = p.policy_id
    GROUP BY p.product_id
)
SELECT
    pr.product_name,
    COALESCE(pp.total_premium, 0.00) AS total_premium,
    COALESCE(pc.total_claims, 0.00) AS total_claims,
    ROUND(
        CASE WHEN COALESCE(pp.total_premium, 0) = 0 THEN 0
             ELSE 100.0 * COALESCE(pc.total_claims, 0) / pp.total_premium
        END,
        2
    ) AS claim_ratio_pct
FROM dbo.products AS pr
LEFT JOIN ProdPremium AS pp ON pp.product_id = pr.product_id
LEFT JOIN ProdClaims  AS pc ON pc.product_id = pr.product_id
ORDER BY claim_ratio_pct DESC;

-- Q5: policies without claims
SELECT
    p.policy_number,
    c.full_name AS customer_name,
    pr.product_name,
    p.status
FROM dbo.policies AS p
INNER JOIN dbo.customers AS c ON c.customer_id = p.customer_id
INNER JOIN dbo.products AS pr ON pr.product_id = p.product_id
LEFT JOIN dbo.claims AS cl ON cl.policy_id = p.policy_id
WHERE cl.claim_id IS NULL
ORDER BY p.policy_id ASC;

-- Q6: average premium by age band
WITH PolicyAge AS (
    SELECT
        p.annual_premium,
        DATEDIFF(YEAR, c.date_of_birth, @AsOfDate)
            - CASE WHEN DATEADD(YEAR, DATEDIFF(YEAR, c.date_of_birth, @AsOfDate), c.date_of_birth) > @AsOfDate
                   THEN 1 ELSE 0 END AS age_years
    FROM dbo.policies AS p
    INNER JOIN dbo.customers AS c ON c.customer_id = p.customer_id
)
SELECT
    CASE
        WHEN age_years < 30 THEN '18-29'
        WHEN age_years BETWEEN 30 AND 44 THEN '30-44'
        WHEN age_years BETWEEN 45 AND 59 THEN '45-59'
        ELSE '60+'
    END AS age_band,
    COUNT(*) AS policy_count,
    ROUND(AVG(annual_premium), 2) AS avg_annual_premium
FROM PolicyAge
GROUP BY
    CASE
        WHEN age_years < 30 THEN '18-29'
        WHEN age_years BETWEEN 30 AND 44 THEN '30-44'
        WHEN age_years BETWEEN 45 AND 59 THEN '45-59'
        ELSE '60+'
    END
ORDER BY age_band ASC;

-- Q7: monthly new policies
SELECT
    FORMAT(p.start_date, 'yyyy-MM') AS start_month,
    COUNT(*) AS new_policies,
    SUM(p.annual_premium) AS written_premium
FROM dbo.policies AS p
GROUP BY FORMAT(p.start_date, 'yyyy-MM')
ORDER BY start_month ASC;

-- Q8: top 5 agents by premium collected
SELECT TOP (5)
    a.agent_id,
    a.agent_name,
    a.region,
    SUM(pm.amount) AS total_premium_collected
FROM dbo.agents AS a
INNER JOIN dbo.policies AS p ON p.agent_id = a.agent_id
INNER JOIN dbo.premiums AS pm ON pm.policy_id = p.policy_id
GROUP BY a.agent_id, a.agent_name, a.region
ORDER BY total_premium_collected DESC, a.agent_id ASC;

-- Q9: masked policy numbers and tenure band
SELECT
    CONCAT(LEFT(p.policy_number, 9), REPLICATE('*', 4), RIGHT(p.policy_number, 2)) AS masked_policy_number,
    c.full_name,
    DATEDIFF(DAY, p.start_date, @AsOfDate) AS policy_age_days,
    CASE
        WHEN DATEDIFF(DAY, p.start_date, @AsOfDate) < 90  THEN 'New (<90d)'
        WHEN DATEDIFF(DAY, p.start_date, @AsOfDate) < 365 THEN 'Seasoned (90-364d)'
        ELSE 'Renewal Cohort (365d+)'
    END AS policy_age_band,
    p.status
FROM dbo.policies AS p
INNER JOIN dbo.customers AS c ON c.customer_id = p.customer_id
ORDER BY p.policy_id ASC;

-- Q10: WHERE filters rows before grouping; HAVING filters groups after
SELECT
    a.agent_name,
    COUNT(p.policy_id) AS active_policies_sold,
    SUM(p.annual_premium) AS active_annual_premium
FROM dbo.agents AS a
INNER JOIN dbo.policies AS p ON p.agent_id = a.agent_id
WHERE p.status = 'Active'
GROUP BY a.agent_name
HAVING SUM(p.annual_premium) >= 40000
ORDER BY active_annual_premium DESC;
GO
