# Day 8 - Set 1: Bank Funds Transfer Notes

## 1. Rollback & Savepoint Results (`transfer.sql`)

| Test Case | Operation | `A101` Balance | `A102` Balance | `A103` Balance | `FeeLedger` Rows | Outcome |
|-----------|-----------|----------------|----------------|----------------|------------------|---------|
| Initial Seed | Baseline | `50,000.00` | `20,000.00` | `15,000.00` (Frozen) | `0` | Ready |
| Test 1 | Valid transfer `5,000.00` (`A101 -> A102`) | **`45,000.00`** | **`25,000.00`** | `15,000.00` | `0` | `COMMIT` |
| Test 2 | Transfer from Frozen `A103` | `45,000.00` | `25,000.00` | `15,000.00` | `0` | Rejected (`THROW`) |
| Test 3 | Crash after debiting `7,000.00` | **`45,000.00`** | **`25,000.00`** | `15,000.00` | `0` | Full `ROLLBACK` (unchanged) |
| Test 4 | Transfer `2,000.00` + failing fee (`50.00`) | **`43,000.00`** | **`27,000.00`** | `15,000.00` | **`0`** | `ROLLBACK TO FeePostingSavepoint` + `COMMIT` |

## 2. Monthly Statement CTE Output (`statement_cte.sql`)

| account_id | row_num | txn_date | txn_type | amount | prev_balance | balance_after | description |
|------------|---------|----------|----------|--------|--------------|---------------|-------------|
| A101 | 1 | 2026-10-01 | Credit | 50000.00 | 0.00 | 50000.00 | Opening Balance |
| A101 | 2 | 2026-10-03 | Debit | 4000.00 | 50000.00 | 46000.00 | Rent Payment |
| A101 | 3 | 2026-10-07 | Credit | 12000.00 | 46000.00 | 58000.00 | Consulting Fee |
| A101 | 4 | 2026-10-10 | Debit | 8000.00 | 58000.00 | 50000.00 | Card Bill |
| A102 | 1 | 2026-10-01 | Credit | 20000.00 | 0.00 | 20000.00 | Opening Balance |
| A102 | 2 | 2026-10-05 | Debit | 3500.00 | 20000.00 | 16500.00 | Utilities |
| A102 | 3 | 2026-10-09 | Credit | 3500.00 | 16500.00 | 20000.00 | Reimbursement |

## 3. `READ COMMITTED` vs `SNAPSHOT` — Two-Session Timeline

`SNAPSHOT` requires `ALTER DATABASE BankTransferDB SET ALLOW_SNAPSHOT_ISOLATION ON;` and stores row versions in `tempdb`.

| Step | Session A (Writer: Transfer `5,000`) | Session B (`READ COMMITTED`) | Session B (`SNAPSHOT`) |
|------|--------------------------------------|------------------------------|------------------------|
| T1 | `BEGIN TRAN;` | `BEGIN TRAN;` | `SET TRANSACTION ISOLATION LEVEL SNAPSHOT; BEGIN TRAN;` |
| T2 | `UPDATE Accounts SET balance = balance - 5000 WHERE account_id = 'A101';` (holds X-lock) | `SELECT balance ...` blocks waiting on X-lock. | `SELECT balance ...` reads `50,000.00` right away from version store (no block). |
| T3 | `COMMIT;` (releases X-lock) | Unblocks and reads `45,000.00`. | Re-running `SELECT` in the same txn still sees `50,000.00`. |
| T4 | - | Second `SELECT` in same txn reads `45,000.00` (non-repeatable read). | After `COMMIT`, a new txn sees `45,000.00`. |

Takeaway: `READ COMMITTED` prevents dirty reads but readers can block on writers. `SNAPSHOT` avoids blocking readers, though it uses extra `tempdb` space and can hit error `3960` if two snapshot txns edit the same row.

## 4. MongoDB Multi-Document Transaction Overhead (`transaction.js`)

- Needs a replica set or sharded cluster (doesn't work on standalone `mongod`).
- Long txns keep WiredTiger snapshots open, using more cache and memory.
- `w: "majority"` adds latency waiting for majority node acknowledgment.
- Default timeout is 60 seconds (`transactionLifetimeLimitSeconds`).
- Keep txns small (2-3 docs). If a write fits in one document, use `$inc` or conditional `updateOne` instead.
