-- Day 7 - Set 2: Bank Loan Portfolio
-- Report anchor date '2026-10-14' (60 days prior = '2026-08-15')

IF DB_ID(N'BankLoanDB') IS NULL
    CREATE DATABASE BankLoanDB;
GO

USE BankLoanDB;
GO

-- Reset tables
IF OBJECT_ID(N'dbo.LoanGuarantors', N'U') IS NOT NULL DROP TABLE dbo.LoanGuarantors;
IF OBJECT_ID(N'dbo.Repayments',     N'U') IS NOT NULL DROP TABLE dbo.Repayments;
IF OBJECT_ID(N'dbo.Loans',          N'U') IS NOT NULL DROP TABLE dbo.Loans;
IF OBJECT_ID(N'dbo.Customers',      N'U') IS NOT NULL DROP TABLE dbo.Customers;
IF OBJECT_ID(N'dbo.Branches',       N'U') IS NOT NULL DROP TABLE dbo.Branches;
GO

CREATE TABLE dbo.Branches (
    branch_id   INT         NOT NULL PRIMARY KEY,
    branch_name VARCHAR(60) NOT NULL,
    city        VARCHAR(40) NOT NULL,
    region      VARCHAR(20) NOT NULL
);

CREATE TABLE dbo.Customers (
    customer_id  INT         NOT NULL PRIMARY KEY,
    full_name    VARCHAR(60) NOT NULL,
    city         VARCHAR(40) NOT NULL,
    credit_score INT         NOT NULL
);

CREATE TABLE dbo.Loans (
    loan_id             INT           NOT NULL PRIMARY KEY,
    customer_id         INT           NOT NULL FOREIGN KEY REFERENCES dbo.Customers(customer_id),
    branch_id           INT           NOT NULL FOREIGN KEY REFERENCES dbo.Branches(branch_id),
    loan_type           VARCHAR(20)   NOT NULL,
    principal_amount    DECIMAL(14,2) NOT NULL,
    interest_rate       DECIMAL(5,2)  NOT NULL,
    issue_date          DATE          NOT NULL,
    overdue_instalments INT           NOT NULL,
    status              VARCHAR(20)   NOT NULL
);

CREATE TABLE dbo.Repayments (
    repayment_id INT           NOT NULL PRIMARY KEY,
    loan_id      INT           NOT NULL FOREIGN KEY REFERENCES dbo.Loans(loan_id),
    payment_date DATE          NOT NULL,
    amount_paid  DECIMAL(12,2) NOT NULL,
    payment_mode VARCHAR(20)   NOT NULL
);

CREATE TABLE dbo.LoanGuarantors (
    loan_id               INT           NOT NULL FOREIGN KEY REFERENCES dbo.Loans(loan_id),
    guarantor_customer_id INT           NOT NULL FOREIGN KEY REFERENCES dbo.Customers(customer_id),
    guarantee_amount      DECIMAL(14,2) NOT NULL,
    relationship          VARCHAR(30)   NOT NULL,
    PRIMARY KEY (loan_id, guarantor_customer_id)
);
GO

INSERT INTO dbo.Branches (branch_id, branch_name, city, region) VALUES
    (1, 'MG Road Branch',    'Bengaluru', 'South'),
    (2, 'Anna Salai Branch', 'Chennai',   'South'),
    (3, 'Connaught Place',   'Delhi',     'North'),
    (4, 'BKC Branch',        'Mumbai',    'West'),
    (5, 'Madurai Main',      'Madurai',   'South'); -- no loans

INSERT INTO dbo.Customers (customer_id, full_name, city, credit_score) VALUES
    (1, 'Aarav Sharma',   'Bengaluru', 760),
    (2, 'Diya Krishnan',  'Chennai',   710),
    (3, 'Kabir Malhotra', 'Delhi',     680),
    (4, 'Meera Joshi',    'Mumbai',    790),
    (5, 'Ritesh Gupta',   'Delhi',     650),
    (6, 'Ananya Menon',   'Chennai',   730),
    (7, 'Sanjay Patel',   'Mumbai',    810);

INSERT INTO dbo.Loans
    (loan_id, customer_id, branch_id, loan_type, principal_amount,
     interest_rate, issue_date, overdue_instalments, status)
VALUES
    (1001, 1, 1, 'Home',     5000000.00,  8.50, '2024-03-10', 0, 'Active'),
    (1002, 1, 2, 'Personal',  600000.00, 11.20, '2025-01-15', 4, 'Delinquent'),
    (1003, 2, 2, 'Auto',     1200000.00,  9.40, '2024-08-20', 1, 'Active'),
    (1004, 3, 2, 'Business', 2500000.00, 10.50, '2024-05-05', 5, 'Delinquent'),
    (1005, 3, 3, 'Home',     4200000.00,  8.75, '2023-11-12', 0, 'Active'),
    (1006, 4, 4, 'Home',     6500000.00,  8.30, '2024-02-18', 0, 'Active'),
    (1007, 5, 3, 'Personal',  450000.00, 12.00, '2025-04-01', 6, 'Delinquent'),
    (1008, 6, 1, 'Auto',      900000.00,  9.25, '2025-06-10', 2, 'Active'),
    (1009, 7, 4, 'Business', 3000000.00, 10.10, '2025-02-28', 0, 'Active');

INSERT INTO dbo.Repayments (repayment_id, loan_id, payment_date, amount_paid, payment_mode) VALUES
    (1, 1001, '2026-09-05', 45000.00, 'AutoDebit'),
    (2, 1001, '2026-10-05', 45000.00, 'AutoDebit'),
    (3, 1002, '2026-06-10', 18000.00, 'UPI'),
    (4, 1003, '2026-09-20', 25000.00, 'NEFT'),
    (5, 1004, '2026-05-15', 52000.00, 'NEFT'),
    (6, 1005, '2026-10-01', 38000.00, 'AutoDebit'),
    (7, 1006, '2026-09-28', 58000.00, 'AutoDebit'),
    (8, 1008, '2026-10-10', 19500.00, 'UPI'),
    (9, 1009, '2026-09-12', 62000.00, 'RTGS');

INSERT INTO dbo.LoanGuarantors (loan_id, guarantor_customer_id, guarantee_amount, relationship) VALUES
    (1002, 2,  600000.00, 'Colleague'),
    (1004, 1, 1500000.00, 'Business Partner'),
    (1005, 7, 2000000.00, 'Brother'),
    (1007, 3,  450000.00, 'Friend'),
    (1009, 4, 1500000.00, 'Co-Director');
GO

-- Task 1: 10 join queries

-- Q1: loans overdue by > 3 instalments
SELECT l.loan_id,
       c.full_name,
       b.branch_name,
       l.overdue_instalments,
       l.principal_amount
FROM dbo.Loans AS l
INNER JOIN dbo.Customers AS c ON l.customer_id = c.customer_id
INNER JOIN dbo.Branches  AS b ON l.branch_id   = b.branch_id
WHERE l.overdue_instalments > 3
ORDER BY l.overdue_instalments DESC;

-- Q2: customers with loans in more than one branch
SELECT c.customer_id,
       c.full_name,
       COUNT(DISTINCT l.branch_id) AS branch_count
FROM dbo.Customers AS c
INNER JOIN dbo.Loans AS l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.full_name
HAVING COUNT(DISTINCT l.branch_id) > 1;

-- Q3: guarantors who are also borrowers (self-join on Customers)
SELECT lg.loan_id,
       g.full_name AS guarantor_name,
       b.full_name AS borrower_name,
       lg.relationship,
       lg.guarantee_amount
FROM dbo.LoanGuarantors AS lg
INNER JOIN dbo.Customers AS g ON lg.guarantor_customer_id = g.customer_id
INNER JOIN dbo.Loans     AS l ON lg.loan_id               = l.loan_id
INNER JOIN dbo.Customers AS b ON l.customer_id            = b.customer_id
WHERE EXISTS (
    SELECT 1 FROM dbo.Loans AS l2 WHERE l2.customer_id = g.customer_id
)
ORDER BY lg.loan_id;

-- Q4: branches with no loans
SELECT br.branch_id,
       br.branch_name,
       br.city
FROM dbo.Branches AS br
LEFT JOIN dbo.Loans AS l ON br.branch_id = l.branch_id
WHERE l.loan_id IS NULL;

-- Q5: total exposure per branch (includes Madurai Main = 0)
SELECT br.branch_id,
       br.branch_name,
       COUNT(l.loan_id)                        AS loan_count,
       COALESCE(SUM(l.principal_amount), 0.00) AS total_exposure
FROM dbo.Branches AS br
LEFT JOIN dbo.Loans AS l ON br.branch_id = l.branch_id
GROUP BY br.branch_id, br.branch_name
ORDER BY total_exposure DESC;

-- Q6: loans with zero repayments
SELECT l.loan_id,
       c.full_name,
       l.principal_amount,
       l.status
FROM dbo.Loans AS l
INNER JOIN dbo.Customers AS c ON l.customer_id = c.customer_id
LEFT JOIN dbo.Repayments AS r ON l.loan_id     = r.loan_id
WHERE r.repayment_id IS NULL;

-- Q7: unique pairs of customers in the same branch
SELECT DISTINCT
       l1.branch_id,
       c1.full_name AS cust_1,
       c2.full_name AS cust_2
FROM dbo.Loans AS l1
INNER JOIN dbo.Loans AS l2
    ON l1.branch_id   = l2.branch_id
   AND l1.customer_id < l2.customer_id
INNER JOIN dbo.Customers AS c1 ON l1.customer_id = c1.customer_id
INNER JOIN dbo.Customers AS c2 ON l2.customer_id = c2.customer_id
ORDER BY l1.branch_id, cust_1, cust_2;

-- Q8: repayment coverage % per loan
SELECT l.loan_id,
       c.full_name,
       l.principal_amount,
       COALESCE(SUM(r.amount_paid), 0.00) AS total_repaid,
       CAST(COALESCE(SUM(r.amount_paid), 0.00) * 100.0 / l.principal_amount AS DECIMAL(6,2)) AS repaid_pct
FROM dbo.Loans AS l
INNER JOIN dbo.Customers AS c ON l.customer_id = c.customer_id
LEFT JOIN dbo.Repayments AS r ON l.loan_id     = r.loan_id
GROUP BY l.loan_id, c.full_name, l.principal_amount
ORDER BY repaid_pct DESC;

-- Q9: borrower and guarantor for each loan
SELECT l.loan_id,
       br.branch_name,
       b.full_name AS borrower_name,
       COALESCE(g.full_name, 'Unsecured / None') AS guarantor_name,
       COALESCE(lg.guarantee_amount, 0.00)       AS guarantee_amount
FROM dbo.Loans AS l
INNER JOIN dbo.Branches      AS br ON l.branch_id             = br.branch_id
INNER JOIN dbo.Customers     AS b  ON l.customer_id           = b.customer_id
LEFT JOIN dbo.LoanGuarantors AS lg ON l.loan_id               = lg.loan_id
LEFT JOIN dbo.Customers      AS g  ON lg.guarantor_customer_id = g.customer_id
ORDER BY l.loan_id;

-- Q10: full branch-to-loan reconciliation
SELECT br.branch_id,
       br.branch_name,
       l.loan_id,
       l.loan_type,
       l.principal_amount
FROM dbo.Branches AS br
FULL OUTER JOIN dbo.Loans AS l ON br.branch_id = l.branch_id
ORDER BY br.branch_id, l.loan_id;
GO

-- Task 2: correlated vs uncorrelated subqueries

-- 2A: correlated - customer exposure above that branch's avg loan
SELECT l.branch_id,
       b.branch_name,
       c.customer_id,
       c.full_name,
       SUM(l.principal_amount) AS customer_branch_exposure
FROM dbo.Loans AS l
INNER JOIN dbo.Customers AS c ON l.customer_id = c.customer_id
INNER JOIN dbo.Branches  AS b ON l.branch_id   = b.branch_id
GROUP BY l.branch_id, b.branch_name, c.customer_id, c.full_name
HAVING SUM(l.principal_amount) > (
    SELECT AVG(l2.principal_amount)
    FROM dbo.Loans AS l2
    WHERE l2.branch_id = l.branch_id
)
ORDER BY l.branch_id, customer_branch_exposure DESC;

-- 2B: uncorrelated - total exposure above avg of branch averages (2,864,583.33)
SELECT c.customer_id,
       c.full_name,
       SUM(l.principal_amount) AS total_exposure
FROM dbo.Loans AS l
INNER JOIN dbo.Customers AS c ON l.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name
HAVING SUM(l.principal_amount) > (
    SELECT AVG(branch_avg)
    FROM (
        SELECT AVG(principal_amount) AS branch_avg
        FROM dbo.Loans
        GROUP BY branch_id
    ) AS x
)
ORDER BY total_exposure DESC;
GO

-- Task 3: EXISTS / NOT EXISTS - no repayment in last 60 days
DECLARE @ReportDate DATE = '2026-10-14';
DECLARE @CutoffDate DATE = DATEADD(DAY, -60, @ReportDate); -- '2026-08-15'

-- Customer-level
SELECT c.customer_id,
       c.full_name
FROM dbo.Customers AS c
WHERE EXISTS (
    SELECT 1
    FROM dbo.Loans AS l
    WHERE l.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM dbo.Loans AS l
    INNER JOIN dbo.Repayments AS r ON l.loan_id = r.loan_id
    WHERE l.customer_id = c.customer_id
      AND r.payment_date >= @CutoffDate
)
ORDER BY c.customer_id;
-- Expected: Ritesh Gupta

-- Loan-level (also picks up loans 1002 and 1004)
SELECT l.loan_id,
       c.full_name,
       l.status
FROM dbo.Loans AS l
INNER JOIN dbo.Customers AS c ON l.customer_id = c.customer_id
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Repayments AS r
    WHERE r.loan_id = l.loan_id
      AND r.payment_date >= @CutoffDate
)
ORDER BY l.loan_id;
-- Expected: 1002, 1004, 1007
GO

-- Task 4: nested subquery - branches whose max loan > avg of branch maximums (4,550,000.00)
SELECT b.branch_id,
       b.branch_name,
       MAX(l.principal_amount) AS max_loan
FROM dbo.Branches AS b
INNER JOIN dbo.Loans AS l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.principal_amount) > (
    SELECT AVG(branch_max)
    FROM (
        SELECT MAX(principal_amount) AS branch_max
        FROM dbo.Loans
        GROUP BY branch_id
    ) AS bm
)
ORDER BY max_loan DESC;
-- Expected: BKC Branch (6,500,000), MG Road Branch (5,000,000)
GO
