# Day 8 - Set 3: Retail Inventory Reservation Notes

## 1. Rollback Proof (`reservation.sql`)

| Test Case | Operation | `SKU-101` (`Laptop Air`) | `SKU-102` (`Headphones`) | `SKU-201` (`Air Fryer`) | `Orders` Count | Outcome |
|-----------|-----------|--------------------------|--------------------------|-------------------------|----------------|---------|
| Initial Seed | Baseline | `10` | `4` | `6` | `0` | Ready |
| Test 1 | Valid reserve (`SKU-101 x 2`, `SKU-201 x 1`) | **`8`** | `4` | **`5`** | **`1`** | `COMMIT` |
| Test 2 | Reserve (`SKU-101 x 1` OK, `SKU-102 x 10` fails) | **`8`** *(restored)* | **`4`** | **`5`** | **`1`** *(no order 2)* | Full `ROLLBACK` |

## 2. Correlated Subquery Output (Stock Below Category Average)

| product_id | category_name | product_name | stock_qty | category_avg_stock |
|------------|---------------|--------------|-----------|--------------------|
| 9 | Apparel | Denim Jacket | 5 | 19.00 |
| 11 | Apparel | Chino Pants | 14 | 19.00 |
| 2 | Electronics | Noise Headphones | 4 | 11.50 |
| 1 | Electronics | Laptop Air | 8 | 11.50 |
| 4 | Electronics | Webcam HD | 9 | 11.50 |
| 5 | Home | Air Fryer | 5 | 15.75 |
| 8 | Home | Coffee Press | 10 | 15.75 |

## 3. Top 3 Products per Category by Revenue (`rank_report.sql`)

| category_name | rn | product_id | product_name | total_revenue |
|---------------|----|------------|--------------|---------------|
| Apparel | 1 | 9 | Denim Jacket | 245,000.00 |
| Apparel | 2 | 10 | Linen Shirt | 170,000.00 |
| Apparel | 3 | 11 | Chino Pants | 136,800.00 |
| Electronics | 1 | 1 | Laptop Air | 1,170,000.00 |
| Electronics | 2 | 2 | Noise Headphones | 600,000.00 |
| Electronics | 3 | 3 | USB-C Hub | 292,500.00 |
| Home | 1 | 5 | Air Fryer | 480,000.00 |
| Home | 2 | 6 | Blender Pro | 202,500.00 |
| Home | 3 | 7 | Desk Lamp | 139,500.00 |

*(4th place excluded: `Wool Scarf`, `Webcam HD`, `Coffee Press`.)*

## 4. Sample `LAG` / `LEAD` Month-on-Month Change (`rank_report.sql`)

| product_name | sales_month | revenue | prev_rev | mom_change | next_rev | next_change |
|--------------|-------------|---------|----------|------------|----------|-------------|
| Laptop Air | 2026-08 | 325,000.00 | `NULL` | `NULL` | 455,000.00 | `+130,000.00` |
| Laptop Air | 2026-09 | 455,000.00 | 325,000.00 | `+130,000.00` | 390,000.00 | `-65,000.00` |
| Laptop Air | 2026-10 | 390,000.00 | 455,000.00 | `-65,000.00` | `NULL` | `NULL` |
| Noise Headphones | 2026-08 | 160,000.00 | `NULL` | `NULL` | 200,000.00 | `+40,000.00` |
| Noise Headphones | 2026-09 | 200,000.00 | 160,000.00 | `+40,000.00` | 240,000.00 | `+40,000.00` |
| Noise Headphones | 2026-10 | 240,000.00 | 200,000.00 | `+40,000.00` | `NULL` | `NULL` |
| Air Fryer | 2026-08 | 135,000.00 | `NULL` | `NULL` | 165,000.00 | `+30,000.00` |
| Air Fryer | 2026-09 | 165,000.00 | 135,000.00 | `+30,000.00` | 180,000.00 | `+15,000.00` |
| Air Fryer | 2026-10 | 180,000.00 | 165,000.00 | `+15,000.00` | `NULL` | `NULL` |

## 5. Single-Document `$inc` vs Multi-Document Transaction

| Case | Single-Doc Atomic (`$inc` + filter) | Multi-Doc Transaction (`startTransaction()`) |
|------|-------------------------------------|----------------------------------------------|
| Reserve **one SKU** stock | Best choice — atomic even on standalone, low latency (`stock_update.js`). | Extra overhead for no gain. |
| Reserve **multiple SKUs** all-or-nothing | Can't roll back SKU-1 if SKU-2 fails. | Needed so all SKUs succeed or fail together. |
| Update stock **and** insert `orders`/`payments` | Can't span multiple collections atomically. | Needed to commit across collections together. |
| Release stock on later payment failure | Safe with `updateOne({ sku }, { $inc: { stock_qty: +qty } })` and an idempotency key. | Only needed if order, payment, and stock must update in one commit. |
