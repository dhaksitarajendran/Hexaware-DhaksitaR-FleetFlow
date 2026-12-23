-- Day 8 - Set 1: Monthly statement CTE with ROW_NUMBER and LAG

USE BankTransferDB;
GO

IF OBJECT_ID(N'dbo.MonthlyStatementDemo', N'U') IS NOT NULL
    DROP TABLE dbo.MonthlyStatementDemo;

CREATE TABLE dbo.MonthlyStatementDemo (
    txn_id        INT           NOT NULL PRIMARY KEY,
    account_id    VARCHAR(10)   NOT NULL,
    txn_date      DATE          NOT NULL,
    txn_type      VARCHAR(10)   NOT NULL,
    amount        DECIMAL(14,2) NOT NULL,
    balance_after DECIMAL(14,2) NOT NULL,
    description   VARCHAR(80)   NOT NULL
);

INSERT INTO dbo.MonthlyStatementDemo VALUES
    (1, 'A101', '2026-10-01', 'Credit', 50000.00, 50000.00, 'Opening Balance'),
    (2, 'A101', '2026-10-03', 'Debit',   4000.00, 46000.00, 'Rent Payment'),
    (3, 'A101', '2026-10-07', 'Credit', 12000.00, 58000.00, 'Consulting Fee'),
    (4, 'A101', '2026-10-10', 'Debit',   8000.00, 50000.00, 'Card Bill'),
    (5, 'A102', '2026-10-01', 'Credit', 20000.00, 20000.00, 'Opening Balance'),
    (6, 'A102', '2026-10-05', 'Debit',   3500.00, 16500.00, 'Utilities'),
    (7, 'A102', '2026-10-09', 'Credit',  3500.00, 20000.00, 'Reimbursement');
GO

WITH MonthlyStmt AS (
    SELECT txn_id,
           account_id,
           txn_date,
           txn_type,
           amount,
           balance_after,
           description,
           ROW_NUMBER() OVER (
               PARTITION BY account_id
               ORDER BY txn_date, txn_id
           ) AS row_num,
           LAG(balance_after, 1, 0.00) OVER (
               PARTITION BY account_id
               ORDER BY txn_date, txn_id
           ) AS prev_balance
    FROM dbo.MonthlyStatementDemo
    WHERE txn_date >= '2026-10-01'
      AND txn_date <  '2026-11-01'
)
SELECT account_id,
       row_num,
       txn_date,
       txn_type,
       amount,
       prev_balance,
       balance_after,
       description
FROM MonthlyStmt
ORDER BY account_id, row_num;
GO
