# Day 7 - Set 3: Retail Returns and Refunds Notes

## 1. Join & Subquery Summary (Q1-Q10)

| # | Question | Construct | Result Summary |
|---|----------|-----------|----------------|
| Q1 | Products with return rate > 10% | `LEFT JOIN` + `HAVING` | `Wireless Earbuds` (`14/100 = 14.00%`), `Smart Watch` (`7/50 = 14.00%`). |
| Q2 | Returns with no refund | `LEFT JOIN` (`IS NULL`) | `9 | Riya Sen | Wireless Earbuds`, `10 | Lakshmi Nair | Cotton Kurta`. |
| Q3 | Stores ranked by refund value | `LEFT JOIN` + `GROUP BY` | Delhi Galleria (`38,400`), Kochi Arcade (`24,000`), Flagship South (`22,100`), Marina Mall (`21,600`), Jaipur Plaza (`7,200`). |
| Q4 | Employees & managers | `LEFT JOIN` (self-join) | Keeps `Rakesh Menon` (`None (Top Level)`). |
| Q5 | Returns by region & reason | `INNER JOIN` + `GROUP BY` | Counts returns per region and reason. |
| Q6 | Products with zero returns | `LEFT JOIN` (`IS NULL`) | `15 | Laptop Stand`. |
| Q7 | Store refund-to-return ratio | `LEFT JOIN` + `NULLIF` | `NULLIF(..., 0)` avoids divide-by-zero. |
| Q8 | Customers returning at multiple stores | `INNER JOIN` (self-join) | `r1.store_id < r2.store_id` prevents duplicate pairs. |
| Q9 | Returns vs refunds reconciliation | `FULL OUTER JOIN` | Shows unrefunded returns (`9`, `10`) and goodwill refund `9` (`return_id = NULL`). |
| Q10 | Staff approving above-avg refunds | `INNER JOIN` + scalar subquery | Compares each refund to `AVG(refund_amount)`. |

## 2. `NOT IN` NULL Pitfall vs `NOT EXISTS`

`Refunds` has refund_id `9` (`Goodwill`) with `return_id = NULL`.

| Pattern | Query | Rows Returned | Why |
|---------|-------|---------------|-----|
| `NOT IN` (broken) | `WHERE r.return_id NOT IN (SELECT return_id FROM Refunds)` | **0 rows** | `x <> NULL` evaluates to `UNKNOWN`, so the whole `AND` check fails for every row. |
| `NOT IN` (workaround) | `WHERE r.return_id NOT IN (SELECT return_id FROM Refunds WHERE return_id IS NOT NULL)` | **2 rows** (`9 | Riya Sen`, `10 | Lakshmi Nair`) | Filtering out `NULL` avoids the `UNKNOWN` result. |
| `NOT EXISTS` (better) | `WHERE NOT EXISTS (SELECT 1 FROM Refunds rf WHERE rf.return_id = r.return_id)` | **2 rows** (`9 | Riya Sen`, `10 | Lakshmi Nair`) | Only checks if a matching row exists, so `NULL` rows don't break it. |

## 3. `ANY` vs `ALL` (Store Refunds vs Same Region)

| Store | Region | Total Refunds | `> ALL` others? | `> ANY` others? |
|-------|--------|---------------|-----------------|-----------------|
| Kochi Arcade | South | `24,000.00` | Yes (beats 22,100 & 21,600) | Yes |
| Flagship South | South | `22,100.00` | No | Yes (beats 21,600) |
| Marina Mall | South | `21,600.00` | No | No |
| Delhi Galleria | North | `38,400.00` | Yes (beats 7,200) | Yes |
| Jaipur Plaza | North | `7,200.00` | No | No |

## 4. Nested Subqueries — Expected Results

- **Nested 1 (total refund > avg product refund of `22,660.00`):**
  - `11 | Smart Watch | 56,000.00`
  - `10 | Wireless Earbuds | 32,500.00`
- **Nested 2 (highest refund store per region):**
  - `North | 4 | Delhi Galleria | 38,400.00`
  - `South | 3 | Kochi Arcade | 24,000.00`

## 5. MongoDB `$lookup` vs SQL Server Joins

| Aspect | SQL Server Joins | MongoDB `$lookup` |
|--------|------------------|-------------------|
| Output | Flat rows (1-to-many repeats parent columns). | Nested array inside parent doc. |
| Join types | `INNER`, `LEFT`, `RIGHT`, `FULL OUTER`, `CROSS`. | Left outer join only (use `$unwind` for inner-like results). |
| Multi-table | Chain joins in `FROM`. | Chain multiple `$lookup` stages (`returns_feedback -> returns -> products`). |
| Performance | Optimizer picks hash, merge, or nested-loop. | Needs indexes on `foreignField` to stay fast. |
| Good for | Reporting, ad-hoc queries, strict FKs. | Returning nested JSON documents directly for APIs. |
