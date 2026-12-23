-- Day 8 - Set 3: Top 3 products per category CTE and LAG/LEAD MoM report

USE RetailInventoryDB;
GO

-- Task 3: top 3 products by total revenue per category
WITH ProductTotals AS (
    SELECT c.category_name,
           p.product_id,
           p.product_name,
           SUM(ms.revenue) AS total_revenue
    FROM dbo.MonthlySales AS ms
    INNER JOIN dbo.Products   AS p ON ms.product_id = p.product_id
    INNER JOIN dbo.Categories AS c ON p.category_id = c.category_id
    GROUP BY c.category_name, p.product_id, p.product_name
),
RankedProducts AS (
    SELECT category_name,
           product_id,
           product_name,
           total_revenue,
           ROW_NUMBER() OVER (
               PARTITION BY category_name
               ORDER BY total_revenue DESC, product_id
           ) AS rn
    FROM ProductTotals
)
SELECT category_name,
       rn,
       product_id,
       product_name,
       total_revenue
FROM RankedProducts
WHERE rn <= 3
ORDER BY category_name, rn;
GO

-- Task 4: month-on-month revenue change using LAG and LEAD
SELECT p.product_name,
       ms.sales_month,
       ms.revenue,
       LAG(ms.revenue) OVER (
           PARTITION BY ms.product_id ORDER BY ms.sales_month
       ) AS prev_month_revenue,
       ms.revenue - LAG(ms.revenue) OVER (
           PARTITION BY ms.product_id ORDER BY ms.sales_month
       ) AS mom_change,
       LEAD(ms.revenue) OVER (
           PARTITION BY ms.product_id ORDER BY ms.sales_month
       ) AS next_month_revenue,
       LEAD(ms.revenue) OVER (
           PARTITION BY ms.product_id ORDER BY ms.sales_month
       ) - ms.revenue AS next_month_change
FROM dbo.MonthlySales AS ms
INNER JOIN dbo.Products AS p ON ms.product_id = p.product_id
ORDER BY p.product_id, ms.sales_month;
GO
