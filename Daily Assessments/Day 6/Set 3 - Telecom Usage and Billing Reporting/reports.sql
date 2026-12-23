-- Day 6 - Set 3: Telecom Usage and Billing Reporting (reference date: 2026-10-14)

IF DB_ID(N'TelecomReportDB') IS NULL
BEGIN
    CREATE DATABASE TelecomReportDB;
END;
GO

USE TelecomReportDB;
GO

DROP TABLE IF EXISTS dbo.invoices;
DROP TABLE IF EXISTS dbo.call_records;
DROP TABLE IF EXISTS dbo.subscribers;
DROP TABLE IF EXISTS dbo.plans;
GO

CREATE TABLE dbo.plans (
    plan_id             INT             PRIMARY KEY,
    plan_name           NVARCHAR(80)    NOT NULL,
    monthly_fee         DECIMAL(10, 2)  NOT NULL CHECK (monthly_fee >= 0),
    data_limit_gb       DECIMAL(6, 2)   NOT NULL CHECK (data_limit_gb >= 0),
    voice_minutes_limit INT             NOT NULL CHECK (voice_minutes_limit >= 0)
);

CREATE TABLE dbo.subscribers (
    subscriber_id       INT             PRIMARY KEY,
    msisdn              VARCHAR(15)     NOT NULL UNIQUE,
    full_name           NVARCHAR(100)   NOT NULL,
    circle              NVARCHAR(40)    NOT NULL,
    plan_id             INT             NOT NULL REFERENCES dbo.plans (plan_id),
    activated_date      DATE            NOT NULL
);

CREATE TABLE dbo.call_records (
    record_id           INT             PRIMARY KEY,
    subscriber_id       INT             NOT NULL REFERENCES dbo.subscribers (subscriber_id),
    call_date           DATE            NOT NULL,
    duration_minutes    INT             NOT NULL CHECK (duration_minutes >= 0),
    data_used_gb        DECIMAL(6, 2)   NOT NULL CHECK (data_used_gb >= 0)
);

CREATE TABLE dbo.invoices (
    invoice_id          INT             PRIMARY KEY,
    subscriber_id       INT             NOT NULL REFERENCES dbo.subscribers (subscriber_id),
    billing_month       DATE            NOT NULL,
    due_date            DATE            NOT NULL,
    amount              DECIMAL(10, 2)  NOT NULL CHECK (amount >= 0),
    paid_date           DATE            NULL
);
GO

INSERT INTO dbo.plans (plan_id, plan_name, monthly_fee, data_limit_gb, voice_minutes_limit) VALUES
    (1, N'Basic 299',      299.00,  20.00,  300),
    (2, N'Value 499',      499.00,  50.00,  800),
    (3, N'Unlimited 799',  799.00, 100.00, 2000),
    (4, N'Enterprise 1299',1299.00,200.00, 5000);

-- subscribers 11 and 12 have no usage rows
INSERT INTO dbo.subscribers (subscriber_id, msisdn, full_name, circle, plan_id, activated_date) VALUES
    ( 1, '9840100001', N'Arun Prakash',     N'South', 1, '2026-01-15'),
    ( 2, '9840100002', N'Deepa Krishnan',   N'South', 2, '2026-02-10'),
    ( 3, '9840100003', N'Senthil Kumar',    N'South', 3, '2026-03-05'),
    ( 4, '9840100004', N'Vani Sundaram',    N'South', 2, '2026-04-12'),
    ( 5, '9820100005', N'Rohan Deshpande',  N'West',  2, '2026-01-20'),
    ( 6, '9820100006', N'Neha Kulkarni',    N'West',  3, '2026-03-18'),
    ( 7, '9820100007', N'Karan Shah',       N'West',  4, '2026-05-01'),
    ( 8, '9820100008', N'Pooja Mehta',      N'West',  1, '2026-06-11'),
    ( 9, '9811100009', N'Amit Singh',       N'North', 3, '2026-02-22'),
    (10, '9811100010', N'Ritu Sharma',      N'North', 2, '2026-04-30'),
    (11, '9811100011', N'Manish Kapoor',    N'North', 1, '2026-09-20'),
    (12, '9840100012', N'Shruti Nair',      N'South', 1, '2026-09-25');

-- subscribers 1, 2, and 8 exceed their plan data limits
INSERT INTO dbo.call_records (record_id, subscriber_id, call_date, duration_minutes, data_used_gb) VALUES
    ( 1,  1, '2026-09-05', 140,  14.00),
    ( 2,  1, '2026-09-18', 110,  11.00),
    ( 3,  2, '2026-09-08', 220,  32.00),
    ( 4,  2, '2026-09-22', 190,  28.00),
    ( 5,  3, '2026-09-10', 480,  75.00),
    ( 6,  4, '2026-09-12', 160,  30.00),
    ( 7,  5, '2026-09-14', 210,  42.00),
    ( 8,  6, '2026-09-16', 390,  88.00),
    ( 9,  7, '2026-09-19', 620, 145.00),
    (10,  8, '2026-09-21',  95,  15.00),
    (11,  8, '2026-09-27',  85,  12.00),
    (12,  9, '2026-09-25', 510,  92.00),
    (13, 10, '2026-09-28', 175,  38.00),
    (14,  7, '2026-09-29', 180,  35.00);

-- invoices 4, 6, 11 are overdue > 15 days; 14 is not due yet
INSERT INTO dbo.invoices (invoice_id, subscriber_id, billing_month, due_date, amount, paid_date) VALUES
    ( 1,  1, '2026-08-01', '2026-08-20',  299.00, '2026-08-18'),
    ( 2,  2, '2026-08-01', '2026-08-20',  499.00, '2026-08-19'),
    ( 3,  3, '2026-08-01', '2026-08-20',  799.00, '2026-08-22'),
    ( 4,  5, '2026-08-01', '2026-08-20',  499.00, NULL),
    ( 5,  6, '2026-08-01', '2026-08-20',  799.00, '2026-08-17'),
    ( 6,  1, '2026-09-01', '2026-09-20',  349.00, NULL),
    ( 7,  2, '2026-09-01', '2026-09-20',  599.00, '2026-09-19'),
    ( 8,  3, '2026-09-01', '2026-09-20',  799.00, '2026-09-20'),
    ( 9,  4, '2026-09-01', '2026-09-20',  499.00, '2026-09-15'),
    (10,  7, '2026-09-01', '2026-09-20', 1299.00, '2026-09-18'),
    (11,  8, '2026-09-01', '2026-09-20',  399.00, NULL),
    (12,  9, '2026-09-01', '2026-09-20',  799.00, '2026-09-17'),
    (13, 10, '2026-09-01', '2026-09-20',  499.00, '2026-09-19'),
    (14, 11, '2026-10-01', '2026-10-20',  299.00, NULL),
    (15, 12, '2026-10-01', '2026-10-20',  299.00, '2026-10-10');
GO

DECLARE @AsOfDate DATE = '2026-10-14';

-- Q1: total call minutes per plan
SELECT
    pl.plan_name,
    COALESCE(SUM(cr.duration_minutes), 0) AS total_call_minutes
FROM dbo.plans AS pl
LEFT JOIN dbo.subscribers AS s ON s.plan_id = pl.plan_id
LEFT JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id
GROUP BY pl.plan_id, pl.plan_name
ORDER BY total_call_minutes DESC;

-- Q2: subscribers exceeding data limit
SELECT
    s.subscriber_id,
    s.full_name,
    pl.plan_name,
    pl.data_limit_gb,
    SUM(cr.data_used_gb) AS total_data_used_gb,
    SUM(cr.data_used_gb) - pl.data_limit_gb AS overage_gb
FROM dbo.subscribers AS s
INNER JOIN dbo.plans AS pl ON pl.plan_id = s.plan_id
INNER JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.full_name, pl.plan_name, pl.data_limit_gb
HAVING SUM(cr.data_used_gb) > pl.data_limit_gb
ORDER BY overage_gb DESC;

-- Q3: month-wise billed vs collected revenue
SELECT
    FORMAT(billing_month, 'yyyy-MM') AS bill_month,
    SUM(amount) AS billed_revenue,
    SUM(CASE WHEN paid_date IS NOT NULL THEN amount ELSE 0.00 END) AS collected_revenue
FROM dbo.invoices
GROUP BY FORMAT(billing_month, 'yyyy-MM')
ORDER BY bill_month ASC;

-- Q4: invoices overdue > 15 days
SELECT
    i.invoice_id,
    s.full_name AS subscriber_name,
    i.due_date,
    DATEDIFF(DAY, i.due_date, @AsOfDate) AS days_overdue,
    i.amount
FROM dbo.invoices AS i
INNER JOIN dbo.subscribers AS s ON s.subscriber_id = i.subscriber_id
WHERE i.paid_date IS NULL
  AND DATEDIFF(DAY, i.due_date, @AsOfDate) > 15
ORDER BY days_overdue DESC, i.invoice_id ASC;

-- Q5: subscribers with no usage
SELECT
    s.subscriber_id,
    s.msisdn,
    s.full_name,
    s.circle,
    s.activated_date
FROM dbo.subscribers AS s
LEFT JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id
WHERE cr.record_id IS NULL
ORDER BY s.subscriber_id ASC;

-- Q6: ARPU by circle
SELECT
    s.circle,
    COUNT(DISTINCT s.subscriber_id) AS subscriber_count,
    COALESCE(SUM(i.amount), 0.00) AS total_billed,
    ROUND(
        COALESCE(SUM(i.amount), 0.00) / NULLIF(COUNT(DISTINCT s.subscriber_id), 0),
        2
    ) AS arpu
FROM dbo.subscribers AS s
LEFT JOIN dbo.invoices AS i ON i.subscriber_id = s.subscriber_id
GROUP BY s.circle
ORDER BY arpu DESC;

-- Q7: plan popularity
SELECT
    pl.plan_name,
    COUNT(s.subscriber_id) AS subscriber_count,
    ROUND(
        100.0 * COUNT(s.subscriber_id) / SUM(COUNT(s.subscriber_id)) OVER (),
        2
    ) AS share_pct
FROM dbo.plans AS pl
LEFT JOIN dbo.subscribers AS s ON s.plan_id = pl.plan_id
GROUP BY pl.plan_id, pl.plan_name
ORDER BY subscriber_count DESC, pl.plan_name ASC;

-- Q8: top 10 data consumers
SELECT TOP (10)
    s.subscriber_id,
    s.full_name,
    s.circle,
    SUM(cr.data_used_gb) AS total_data_gb
FROM dbo.subscribers AS s
INNER JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.full_name, s.circle
ORDER BY total_data_gb DESC, s.subscriber_id ASC;

-- Q9: formatted invoice numbers and due status
SELECT
    CONCAT('INV-', FORMAT(i.billing_month, 'yyyyMM'), '-', RIGHT('0000' + CAST(i.invoice_id AS VARCHAR(4)), 4)) AS formatted_invoice_no,
    UPPER(s.circle) AS circle_code,
    FORMAT(i.due_date, 'dd MMM yyyy') AS due_date_label,
    CASE
        WHEN i.paid_date IS NOT NULL THEN 'Paid'
        WHEN DATEDIFF(DAY, i.due_date, @AsOfDate) > 0
            THEN CONCAT('Overdue (', DATEDIFF(DAY, i.due_date, @AsOfDate), 'd)')
        ELSE 'Due Soon'
    END AS due_status,
    i.amount
FROM dbo.invoices AS i
INNER JOIN dbo.subscribers AS s ON s.subscriber_id = i.subscriber_id
ORDER BY i.invoice_id ASC;

-- Q10: NULL effect on SUM and AVG (subscribers 11 & 12 have NULL usage)
WITH SubUsage AS (
    SELECT
        s.subscriber_id,
        s.full_name,
        SUM(cr.duration_minutes) AS raw_total_minutes
    FROM dbo.subscribers AS s
    LEFT JOIN dbo.call_records AS cr ON cr.subscriber_id = s.subscriber_id
    GROUP BY s.subscriber_id, s.full_name
)
SELECT
    COUNT(*) AS total_subscribers,
    COUNT(raw_total_minutes) AS active_subscribers_non_null,
    SUM(raw_total_minutes) AS sum_minutes_ignores_null,
    ROUND(AVG(CAST(raw_total_minutes AS DECIMAL(10, 2))), 2) AS avg_over_10_non_null,
    ROUND(AVG(CAST(COALESCE(raw_total_minutes, 0) AS DECIMAL(10, 2))), 2) AS avg_over_all_12_with_zero
FROM SubUsage;
GO
