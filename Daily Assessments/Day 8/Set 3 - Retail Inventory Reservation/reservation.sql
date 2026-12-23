-- Day 8 - Set 3: Retail inventory reservation and rollback test

IF DB_ID(N'RetailInventoryDB') IS NULL
    CREATE DATABASE RetailInventoryDB;
GO

USE RetailInventoryDB;
GO

-- Reset objects
IF OBJECT_ID(N'dbo.usp_ReserveOrder2Items', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_ReserveOrder2Items;
IF OBJECT_ID(N'dbo.MonthlySales',           N'U') IS NOT NULL DROP TABLE dbo.MonthlySales;
IF OBJECT_ID(N'dbo.OrderLines',             N'U') IS NOT NULL DROP TABLE dbo.OrderLines;
IF OBJECT_ID(N'dbo.Orders',                 N'U') IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID(N'dbo.Products',               N'U') IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID(N'dbo.Categories',             N'U') IS NOT NULL DROP TABLE dbo.Categories;
GO

CREATE TABLE dbo.Categories (
    category_id   INT         NOT NULL PRIMARY KEY,
    category_name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE dbo.Products (
    product_id   INT           NOT NULL PRIMARY KEY,
    sku          VARCHAR(20)   NOT NULL UNIQUE,
    product_name VARCHAR(60)   NOT NULL,
    category_id  INT           NOT NULL FOREIGN KEY REFERENCES dbo.Categories(category_id),
    unit_price   DECIMAL(10,2) NOT NULL,
    stock_qty    INT           NOT NULL CHECK (stock_qty >= 0)
);

CREATE TABLE dbo.Orders (
    order_id      INT           NOT NULL PRIMARY KEY,
    customer_name VARCHAR(60)   NOT NULL,
    order_status  VARCHAR(20)   NOT NULL,
    total_amount  DECIMAL(12,2) NOT NULL,
    created_at    DATETIME2     NOT NULL DEFAULT SYSDATETIME()
);

CREATE TABLE dbo.OrderLines (
    line_id    INT           NOT NULL IDENTITY(1,1) PRIMARY KEY,
    order_id   INT           NOT NULL FOREIGN KEY REFERENCES dbo.Orders(order_id),
    product_id INT           NOT NULL FOREIGN KEY REFERENCES dbo.Products(product_id),
    qty        INT           NOT NULL CHECK (qty > 0),
    unit_price DECIMAL(10,2) NOT NULL
);

CREATE TABLE dbo.MonthlySales (
    sale_id     INT           NOT NULL PRIMARY KEY,
    product_id  INT           NOT NULL FOREIGN KEY REFERENCES dbo.Products(product_id),
    sales_month CHAR(7)       NOT NULL, -- 'YYYY-MM'
    units_sold  INT           NOT NULL,
    revenue     DECIMAL(12,2) NOT NULL
);
GO

INSERT INTO dbo.Categories (category_id, category_name) VALUES
    (1, 'Electronics'),
    (2, 'Home'),
    (3, 'Apparel');

INSERT INTO dbo.Products (product_id, sku, product_name, category_id, unit_price, stock_qty) VALUES
    ( 1, 'SKU-101', 'Laptop Air',       1, 65000.00, 10),
    ( 2, 'SKU-102', 'Noise Headphones', 1,  8000.00,  4),
    ( 3, 'SKU-103', 'USB-C Hub',        1,  2500.00, 25),
    ( 4, 'SKU-104', 'Webcam HD',        1,  4000.00,  9),
    ( 5, 'SKU-201', 'Air Fryer',        2,  7500.00,  6),
    ( 6, 'SKU-202', 'Blender Pro',      2,  4500.00, 18),
    ( 7, 'SKU-203', 'Desk Lamp',        2,  1500.00, 30),
    ( 8, 'SKU-204', 'Coffee Press',     2,  2200.00, 10),
    ( 9, 'SKU-301', 'Denim Jacket',     3,  3500.00,  5),
    (10, 'SKU-302', 'Linen Shirt',      3,  2000.00, 22),
    (11, 'SKU-303', 'Chino Pants',      3,  2400.00, 14),
    (12, 'SKU-304', 'Wool Scarf',       3,  1100.00, 35);

INSERT INTO dbo.MonthlySales (sale_id, product_id, sales_month, units_sold, revenue) VALUES
    ( 1,  1, '2026-08',  5, 325000.00), ( 2,  1, '2026-09',  7, 455000.00), ( 3,  1, '2026-10',  6, 390000.00),
    ( 4,  2, '2026-08', 20, 160000.00), ( 5,  2, '2026-09', 25, 200000.00), ( 6,  2, '2026-10', 30, 240000.00),
    ( 7,  3, '2026-08', 40, 100000.00), ( 8,  3, '2026-09', 35,  87500.00), ( 9,  3, '2026-10', 42, 105000.00),
    (10,  4, '2026-08', 10,  40000.00), (11,  4, '2026-09', 12,  48000.00), (12,  4, '2026-10',  8,  32000.00),
    (13,  5, '2026-08', 18, 135000.00), (14,  5, '2026-09', 22, 165000.00), (15,  5, '2026-10', 24, 180000.00),
    (16,  6, '2026-08', 15,  67500.00), (17,  6, '2026-09', 16,  72000.00), (18,  6, '2026-10', 14,  63000.00),
    (19,  7, '2026-08', 30,  45000.00), (20,  7, '2026-09', 28,  42000.00), (21,  7, '2026-10', 35,  52500.00),
    (22,  8, '2026-08', 12,  26400.00), (23,  8, '2026-09', 10,  22000.00), (24,  8, '2026-10', 11,  24200.00),
    (25,  9, '2026-08', 20,  70000.00), (26,  9, '2026-09', 24,  84000.00), (27,  9, '2026-10', 26,  91000.00),
    (28, 10, '2026-08', 25,  50000.00), (29, 10, '2026-09', 28,  56000.00), (30, 10, '2026-10', 32,  64000.00),
    (31, 11, '2026-08', 18,  43200.00), (32, 11, '2026-09', 20,  48000.00), (33, 11, '2026-10', 19,  45600.00),
    (34, 12, '2026-08', 15,  16500.00), (35, 12, '2026-09', 12,  13200.00), (36, 12, '2026-10', 18,  19800.00);
GO

CREATE PROCEDURE dbo.usp_ReserveOrder2Items
    @OrderId      INT,
    @CustomerName VARCHAR(60),
    @Prod1Id      INT,
    @Qty1         INT,
    @Prod2Id      INT,
    @Qty2         INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @Price1 DECIMAL(10,2),
            @Price2 DECIMAL(10,2),
            @Total  DECIMAL(12,2);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- atomic check + decrement for item 1
        UPDATE dbo.Products WITH (UPDLOCK, ROWLOCK)
        SET stock_qty = stock_qty - @Qty1
        WHERE product_id = @Prod1Id
          AND stock_qty >= @Qty1;

        IF @@ROWCOUNT <> 1
            THROW 52001, 'Insufficient stock for line 1 product.', 1;

        -- atomic check + decrement for item 2
        UPDATE dbo.Products WITH (UPDLOCK, ROWLOCK)
        SET stock_qty = stock_qty - @Qty2
        WHERE product_id = @Prod2Id
          AND stock_qty >= @Qty2;

        IF @@ROWCOUNT <> 1
            THROW 52002, 'Insufficient stock for line 2 product; rolling back entire order.', 1;

        SELECT @Price1 = unit_price FROM dbo.Products WHERE product_id = @Prod1Id;
        SELECT @Price2 = unit_price FROM dbo.Products WHERE product_id = @Prod2Id;
        SET @Total = (@Price1 * @Qty1) + (@Price2 * @Qty2);

        INSERT INTO dbo.Orders (order_id, customer_name, order_status, total_amount)
        VALUES (@OrderId, @CustomerName, 'Reserved', @Total);

        INSERT INTO dbo.OrderLines (order_id, product_id, qty, unit_price)
        VALUES (@OrderId, @Prod1Id, @Qty1, @Price1),
               (@OrderId, @Prod2Id, @Qty2, @Price2);

        COMMIT TRANSACTION;
        PRINT 'Order reserved successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

-- Task 1: valid reservation + rollback test

-- Test 1: valid order (SKU-101: 10->8, SKU-201: 6->5)
EXEC dbo.usp_ReserveOrder2Items
    @OrderId = 1, @CustomerName = 'Rohan Mehta',
    @Prod1Id = 1, @Qty1 = 2,
    @Prod2Id = 5, @Qty2 = 1;

SELECT product_id, sku, stock_qty FROM dbo.Products WHERE product_id IN (1, 2, 5) ORDER BY product_id;
-- Expected: 1 -> 8, 2 -> 4, 5 -> 5

-- Test 2: insufficient stock on item 2 -> full rollback
BEGIN TRY
    EXEC dbo.usp_ReserveOrder2Items
        @OrderId = 2, @CustomerName = 'Priya Kapoor',
        @Prod1Id = 1, @Qty1 = 1,
        @Prod2Id = 2, @Qty2 = 10; -- only 4 left
END TRY
BEGIN CATCH
    PRINT 'Caught expected error: ' + ERROR_MESSAGE();
END CATCH;

SELECT product_id, sku, stock_qty FROM dbo.Products WHERE product_id IN (1, 2, 5) ORDER BY product_id;
-- Expected: unchanged (1 -> 8, 2 -> 4, 5 -> 5), no order 2
SELECT * FROM dbo.Orders;
GO

-- Task 2: correlated subquery - stock below category average
SELECT p.product_id,
       c.category_name,
       p.product_name,
       p.stock_qty,
       CAST((
           SELECT AVG(CAST(p2.stock_qty AS DECIMAL(10,2)))
           FROM dbo.Products AS p2
           WHERE p2.category_id = p.category_id
       ) AS DECIMAL(10,2)) AS category_avg_stock
FROM dbo.Products AS p
INNER JOIN dbo.Categories AS c ON p.category_id = c.category_id
WHERE p.stock_qty < (
    SELECT AVG(CAST(p2.stock_qty AS DECIMAL(10,2)))
    FROM dbo.Products AS p2
    WHERE p2.category_id = p.category_id
)
ORDER BY c.category_name, p.stock_qty;
GO
