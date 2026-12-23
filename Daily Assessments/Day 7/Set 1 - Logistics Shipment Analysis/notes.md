# Day 7 - Set 1: Logistics Shipment Analysis Notes

## 1. Join Type Chosen (Q1-Q10)

| # | Question | Join Type | Why |
|---|----------|-----------|-----|
| Q1 | Shipments delayed > 2 days with carrier & customer | `INNER JOIN` | Only assigned shipments with valid carrier and customer matter. |
| Q2 | Hubs with no outbound shipments | `LEFT JOIN` (`IS NULL`) | Keeps `Kochi Coastal` (hub 5) which has no shipments. |
| Q3 | Reconcile all carriers vs all shipments | `FULL OUTER JOIN` | Shows unmatched rows on both sides: `ReserveAir` (id 5) and shipment `113` (`carrier_id = NULL`). |
| Q4 | Employees with supervisors | `LEFT JOIN` (self-join) | Joins `Employees` to itself and keeps VP Operations (`manager_id IS NULL`). |
| Q5 | Customers and total shipping spend | `LEFT JOIN` + `GROUP BY` | Includes `Quiet Traders` with `0.00` spend. |
| Q6 | Delivery events for In Transit / Delayed shipments | `INNER JOIN` | Only active shipments with tracking events are needed. |
| Q7 | Unique shipment pairs (same origin & carrier) | `INNER JOIN` (self-join) | `s1.shipment_id < s2.shipment_id` avoids self-pairs and reversed duplicates. |
| Q8 | Route summary (origin -> dest city) | `INNER JOIN` x 2 on `Hubs` | Uses two aliases (`oh`, `dh`) to look up both hub cities. |
| Q9 | Staff whose manager is at another hub | `INNER JOIN` + self-join | Compares `e.hub_id <> m.hub_id`. |
| Q10 | Hubs vs outbound shipment counts | `FULL OUTER JOIN` + `GROUP BY` | Keeps hubs with count `0` and catches any bad hub IDs. |

## 2. Expected Outputs

- **Q1 (Delayed > 2 days, 7 rows):** `104` (CoastalLine, 4d), `105` (FastFreight, 4d), `107` (CoastalLine, 4d), `101` (FastFreight, 3d), `110` (SwiftHaul, 3d), `111` (CoastalLine, 3d), `114` (FastFreight, 3d).
- **Q2 (No outbound shipments):** `5 | Kochi Coastal | Kochi`.
- **Q3 (`FULL OUTER JOIN`):** 15 rows total, including `(5, ReserveAir, NULL, NULL)` and `(NULL, NULL, 113, Pending)`.
- **Q5 (Customer spend):** Apex Retail `20500.00` (5), GreenMart `13400.00` (3), Zenith Auto `10100.00` (3), Nova Pharma `9100.00` (3), Quiet Traders `0.00` (0).
- **Q7 (Same origin & carrier):** `(105, 114)` at origin hub `2`, carrier `1`.
- **Relational division (shipped to every hub):** `1 | Apex Retail` (hubs 1, 2, 3, 4, 5).
- **Carriers above overall avg delay (`1.9231` days):** `CoastalLine` (`3.67`), `FastFreight` (`2.25`).
- **2nd-highest shipping cost per origin hub:**

| hub_id | hub_name | shipment_id | shipping_cost |
|--------|----------|-------------|---------------|
| 1 | Mumbai Central | 103 | 4200.00 |
| 2 | Delhi North | 114 | 4600.00 |
| 3 | Bengaluru Tech | 109 | 3900.00 |
| 4 | Chennai Port | 110 | 3600.00 |

- **`> ANY` Economy (`> 2100.00`):** 13 shipments. **`> ALL` Economy (`> 2900.00`):** 11 shipments (`3100.00`-`5100.00`).

Note: SQL Server `AVG()` on integers truncates decimals (`1.9231` -> `1`), so cast to `DECIMAL(10,2)` first.

## 3. Subquery vs Join Rewrites

| Rewrite | Original | Join Version | Rows | Readability |
|---------|----------|--------------|------|-------------|
| A | `dest_hub_id IN (SELECT ... WHERE region = 'South')` | `INNER JOIN Hubs h ... WHERE h.region = 'South'` | `[102, 103, 104, 106, 107, 111, 113, 114]` | Join is clearer if you also need hub columns like `hub_name`. `IN` is fine when you only want to filter. |
| B | `EXISTS (SELECT 1 FROM Shipments ... delay > 2)` | `SELECT DISTINCT cu.* FROM Customers cu INNER JOIN Shipments s ...` | `[(1, Apex Retail), (2, Nova Pharma), (3, GreenMart), (4, Zenith Auto)]` | `EXISTS` is cleaner because it won't duplicate customer rows, so no `DISTINCT` is needed. |

SQL Server usually compiles `IN` and `EXISTS` to the same semi-join plan when no columns from the inner table are returned.

## 4. Embedding vs `$lookup` in MongoDB

| Case | Prefer Embedding | Prefer `$lookup` |
|------|------------------|------------------|
| **Delivery events in a shipment** | Usually only 3-15 events, always loaded with the shipment, so one read is faster. | Only if there are thousands of GPS updates (16 MB doc limit) or events are queried on their own. |
| **Carrier details** | Copying a small snapshot like `carrier_name` avoids extra lookups. | Better referenced if carrier SLA/tier fields change often and need one source of truth. |
| **Customer + all shipments** | Don't embed - shipments grow forever and bloat the customer doc. | Good fit for `$lookup` with an index on `shipments.customer_id`. |
