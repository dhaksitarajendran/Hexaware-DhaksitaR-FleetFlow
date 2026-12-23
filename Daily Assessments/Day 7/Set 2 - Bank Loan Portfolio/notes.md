# Day 7 - Set 2: Bank Loan Portfolio Notes

Report anchor date: `2026-10-14` (60-day cutoff: `2026-08-15`).

## 1. Join Selection (Q1-Q10)

| # | Question | Join Type | Why |
|---|----------|-----------|-----|
| Q1 | Loans overdue > 3 instalments | `INNER JOIN` | Every loan has a customer and branch; returns `1007` (6), `1004` (5), `1002` (4). |
| Q2 | Customers with loans in > 1 branch | `INNER JOIN` + `HAVING` | `COUNT(DISTINCT branch_id) > 1` -> `Aarav Sharma` (2), `Kabir Malhotra` (2). |
| Q3 | Guarantors who are also borrowers | `INNER JOIN` (self-join on `Customers`) + `EXISTS` | Joins `Customers` twice (`g` and `b`) and checks `g` has a loan. Returns all 5 rows. |
| Q4 | Branches with no loans | `LEFT JOIN` (`IS NULL`) | Keeps `5 | Madurai Main`. |
| Q5 | Branch total exposure | `LEFT JOIN` + `GROUP BY` | Includes `Madurai Main` with `0` loans and `0.00` exposure. |
| Q6 | Loans with zero repayments | `LEFT JOIN` (`IS NULL`) | Finds `1007 | Ritesh Gupta | 450000.00 | Delinquent`. |
| Q7 | Customers sharing a branch | `INNER JOIN` (self-join on `Loans`) | `l1.customer_id < l2.customer_id` gives 6 unique pairs. |
| Q8 | Repayment coverage ratio | `LEFT JOIN` + `GROUP BY` | `COALESCE` keeps loan `1007` at `0.00%`. |
| Q9 | Borrower & guarantor summary | `LEFT JOIN` | Keeps unsecured loans that have no guarantor. |
| Q10 | Branch-to-loan reconciliation | `FULL OUTER JOIN` | Shows unused branches (`Madurai Main`) and any orphan loans. |

## 2. Correlated vs Uncorrelated Subqueries

| Aspect | Correlated (2A) | Uncorrelated (2B) |
|--------|-----------------|-------------------|
| How it runs | Inner query uses outer `l.branch_id` and runs logically per group. | Inner query runs once and returns `2,864,583.33`. |
| Question | Exposure at branch X > **branch X's avg loan**? | Total exposure > **avg of all branch averages**? |
| Results | 4 rows: Aarav @ MG Road (`5,000,000`), Kabir @ Anna Salai (`2,500,000`), Kabir @ Connaught Place (`4,200,000`), Meera @ BKC (`6,500,000`). | 4 rows: Kabir (`6,700,000`), Meera (`6,500,000`), Aarav (`5,600,000`), Sanjay (`3,000,000`). |
| Index tip | Index `Loans(branch_id, principal_amount)` to speed it up. | Usually cheaper since the subquery executes once. |

## 3. `EXISTS` / `NOT EXISTS` (No Repayment in Last 60 Days)

- **Customer-level:** `Ritesh Gupta` (id `5`) has loan `1007` and no payment on or after `2026-08-15`. Aarav (`1002` stale, `1001` paid `2026-10-05`) and Kabir (`1004` stale, `1005` paid `2026-10-01`) are excluded because they paid on their other loan.
- **Loan-level:** returns all 3 stale loans (`1002`, `1004`, `1007`).

## 4. Nested Subquery (Branch Max > Avg of Branch Maxes)

- Branch maximums: BKC `6,500,000`, MG Road `5,000,000`, Connaught Place `4,200,000`, Anna Salai `2,500,000`.
- Average of branch maximums: **`4,550,000.00`**.
- Qualifying branches:
  - `4 | BKC Branch | 6,500,000.00`
  - `1 | MG Road Branch | 5,000,000.00`

## 5. MongoDB `$lookup` Notes

- Pipelines 1 & 2 use simple `localField` / `foreignField` lookups.
- Pipeline 3 uses `let` + `pipeline` with `$sort` and `$limit: 1` so only the latest repayment is fetched.
- Add index `{ loan_id: 1, payment_date: -1 }` on `repayments` to avoid in-memory sorts.
- `preserveNullAndEmptyArrays: true` acts like a `LEFT JOIN`, keeping loan `1007` with `last_payment_mode: "None"`.
