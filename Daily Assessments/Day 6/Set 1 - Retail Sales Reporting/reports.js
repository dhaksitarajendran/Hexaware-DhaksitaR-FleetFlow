// Day 6 - Set 1: Retail sales aggregation pipelines

const dbRef = db.getSiblingDB("retail_sales_report_db");

dbRef.orders.drop();

dbRef.orders.insertMany([
  { order_id: 1001, city: "Chennai",   order_date: new Date("2026-07-05T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 101, product_name: "Noise-Cancelling Headphones", qty: 1, unit_price: 4000 }, { product_id: 102, product_name: "USB-C Fast Charger 65W", qty: 2, unit_price: 1500 }] },
  { order_id: 1002, city: "Bengaluru", order_date: new Date("2026-07-12T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 103, product_name: "Mechanical Keyboard", qty: 1, unit_price: 3500 }] },
  { order_id: 1003, city: "Chennai",   order_date: new Date("2026-07-20T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 104, product_name: "Electric Kettle 1.5L", qty: 1, unit_price: 1800 }, { product_id: 105, product_name: "Cotton Polo T-Shirt", qty: 2, unit_price: 800 }] },
  { order_id: 1004, city: "Chennai",   order_date: new Date("2026-08-03T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 101, product_name: "Noise-Cancelling Headphones", qty: 1, unit_price: 4000 }, { product_id: 107, product_name: "Laptop Sleeve 15-inch", qty: 1, unit_price: 1000 }] },
  { order_id: 1005, city: "Bengaluru", order_date: new Date("2026-08-10T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 106, product_name: "Smart Fitness Band", qty: 2, unit_price: 2500 }] },
  { order_id: 1006, city: "Mumbai",    order_date: new Date("2026-08-10T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 103, product_name: "Mechanical Keyboard", qty: 2, unit_price: 3500 }, { product_id: 102, product_name: "USB-C Fast Charger 65W", qty: 1, unit_price: 1500 }] },
  { order_id: 1007, city: "Chennai",   order_date: new Date("2026-08-18T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 106, product_name: "Smart Fitness Band", qty: 1, unit_price: 2500 }] },
  { order_id: 1008, city: "Bengaluru", order_date: new Date("2026-09-02T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 104, product_name: "Electric Kettle 1.5L", qty: 2, unit_price: 1800 }] },
  { order_id: 1009, city: "Bengaluru", order_date: new Date("2026-09-09T00:00:00Z"), order_status: "PendingPayment", paid: false, items: [{ product_id: 101, product_name: "Noise-Cancelling Headphones", qty: 1, unit_price: 4000 }] },
  { order_id: 1010, city: "Chennai",   order_date: new Date("2026-09-15T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 105, product_name: "Cotton Polo T-Shirt", qty: 3, unit_price: 800 }] },
  { order_id: 1011, city: "Mumbai",    order_date: new Date("2026-09-22T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 103, product_name: "Mechanical Keyboard", qty: 1, unit_price: 3500 }, { product_id: 107, product_name: "Laptop Sleeve 15-inch", qty: 2, unit_price: 1000 }] },
  { order_id: 1012, city: "Chennai",   order_date: new Date("2026-10-01T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 101, product_name: "Noise-Cancelling Headphones", qty: 1, unit_price: 4000 }, { product_id: 102, product_name: "USB-C Fast Charger 65W", qty: 1, unit_price: 1500 }] },
  { order_id: 1013, city: "Bengaluru", order_date: new Date("2026-10-04T00:00:00Z"), order_status: "Completed", paid: true,  items: [{ product_id: 104, product_name: "Electric Kettle 1.5L", qty: 1, unit_price: 1800 }] },
  { order_id: 1014, city: "Hyderabad", order_date: new Date("2026-10-10T00:00:00Z"), order_status: "PendingPayment", paid: false, items: [{ product_id: 105, product_name: "Cotton Polo T-Shirt", qty: 2, unit_price: 800 }] }
]);

// 1) Month-wise sales (paid orders)
print("\n--- Pipeline 1: Month-wise Sales ---");
dbRef.orders.aggregate([
  { $match: { paid: true } },
  { $unwind: "$items" },
  {
    $group: {
      _id: {
        sales_month: { $dateToString: { format: "%Y-%m", date: "$order_date" } },
        order_id: "$order_id"
      },
      order_total: { $sum: { $multiply: ["$items.qty", "$items.unit_price"] } }
    }
  },
  {
    $group: {
      _id: "$_id.sales_month",
      paid_orders: { $sum: 1 },
      total_sales: { $sum: "$order_total" }
    }
  },
  { $sort: { _id: 1 } }
]).forEach((doc) => printjson(doc));

// 2) Top 5 products by revenue
print("\n--- Pipeline 2: Top 5 Products by Revenue ---");
dbRef.orders.aggregate([
  { $match: { paid: true } },
  { $unwind: "$items" },
  {
    $group: {
      _id: { product_id: "$items.product_id", product_name: "$items.product_name" },
      units_sold: { $sum: "$items.qty" },
      revenue: { $sum: { $multiply: ["$items.qty", "$items.unit_price"] } }
    }
  },
  { $sort: { revenue: -1, "_id.product_id": 1 } },
  { $limit: 5 }
]).forEach((doc) => printjson(doc));

// 3) Average basket value per city
print("\n--- Pipeline 3: Average Basket Value per City ---");
dbRef.orders.aggregate([
  { $match: { paid: true } },
  {
    $project: {
      city: 1,
      order_value: {
        $sum: {
          $map: {
            input: "$items",
            as: "it",
            in: { $multiply: ["$$it.qty", "$$it.unit_price"] }
          }
        }
      }
    }
  },
  {
    $group: {
      _id: "$city",
      paid_orders: { $sum: 1 },
      avg_basket_value: { $avg: "$order_value" }
    }
  },
  {
    $project: {
      city: "$_id",
      _id: 0,
      paid_orders: 1,
      avg_basket_value: { $round: ["$avg_basket_value", 2] }
    }
  },
  { $sort: { avg_basket_value: -1 } }
]).forEach((doc) => printjson(doc));
