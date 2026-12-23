// Day 7 - Set 3: Retail Returns $lookup pipelines

const rdb = db.getSiblingDB("retail_returns_db");

rdb.products.drop();
rdb.returns.drop();
rdb.returns_feedback.drop();

rdb.products.insertMany([
  { _id: 10, product_name: "Wireless Earbuds", category: "Electronics", unit_price: 2500 },
  { _id: 11, product_name: "Smart Watch",      category: "Electronics", unit_price: 8000 },
  { _id: 12, product_name: "Running Shoes",    category: "Footwear",    unit_price: 3200 },
  { _id: 13, product_name: "Cotton Kurta",     category: "Apparel",     unit_price: 1200 },
  { _id: 14, product_name: "Ceramic Mug Set",  category: "Home",        unit_price:  800 }
]);

rdb.returns.insertMany([
  { _id: 1, customer: "Nikhil Verma",  product_id: 10, store: "Flagship South", region: "South", qty: 5, reason: "Defective",     refund_amount: 12500 },
  { _id: 2, customer: "Shruti Iyer",   product_id: 10, store: "Marina Mall",    region: "South", qty: 8, reason: "Audio issue",   refund_amount: 20000 },
  { _id: 3, customer: "Manish Kapoor", product_id: 11, store: "Delhi Galleria", region: "North", qty: 4, reason: "Battery drain", refund_amount: 32000 },
  { _id: 4, customer: "Lakshmi Nair",  product_id: 11, store: "Kochi Arcade",   region: "South", qty: 3, reason: "Dead pixel",    refund_amount: 24000 },
  { _id: 5, customer: "Nikhil Verma",  product_id: 12, store: "Flagship South", region: "South", qty: 3, reason: "Wrong size",    refund_amount:  9600 },
  { _id: 9, customer: "Riya Sen",      product_id: 10, store: "Flagship South", region: "South", qty: 1, reason: "Changed mind",  refund_amount:  null }
]);

rdb.returns_feedback.insertMany([
  { _id: "FB-1", return_id: 1, rating: 2, sentiment: "Negative", comment: "Left earbud stopped charging." },
  { _id: "FB-2", return_id: 2, rating: 3, sentiment: "Neutral",  comment: "Replacement refund was quick." },
  { _id: "FB-3", return_id: 3, rating: 1, sentiment: "Negative", comment: "Battery dies within 4 hours." },
  { _id: "FB-4", return_id: 4, rating: 4, sentiment: "Positive", comment: "Store staff handled swap politely." },
  { _id: "FB-5", return_id: 5, rating: 5, sentiment: "Positive", comment: "Easy size exchange process." },
  { _id: "FB-6", return_id: 9, rating: 2, sentiment: "Negative", comment: "Still waiting for refund update." }
]);

// Pipeline 1: feedback joined with returns
print("=== Pipeline 1: returns_feedback joined with returns ===");
const p1 = rdb.returns_feedback.aggregate([
  {
    $lookup: {
      from: "returns",
      localField: "return_id",
      foreignField: "_id",
      as: "return_doc"
    }
  },
  { $unwind: "$return_doc" },
  {
    $project: {
      rating: 1,
      sentiment: 1,
      comment: 1,
      customer: "$return_doc.customer",
      store: "$return_doc.store",
      reason: "$return_doc.reason",
      refund_amount: "$return_doc.refund_amount"
    }
  },
  { $sort: { rating: 1 } }
]).toArray();
printjson(p1);

// Pipeline 2: chained $lookup (feedback -> returns -> products)
print("=== Pipeline 2: returns_feedback -> returns -> products ===");
const p2 = rdb.returns_feedback.aggregate([
  {
    $lookup: {
      from: "returns",
      localField: "return_id",
      foreignField: "_id",
      as: "ret"
    }
  },
  { $unwind: "$ret" },
  {
    $lookup: {
      from: "products",
      localField: "ret.product_id",
      foreignField: "_id",
      as: "prod"
    }
  },
  { $unwind: "$prod" },
  {
    $group: {
      _id: { category: "$prod.category", product_name: "$prod.product_name" },
      feedback_count: { $sum: 1 },
      avg_rating: { $round: [{ $avg: "$rating" }, 2] },
      negative_count: {
        $sum: { $cond: [{ $eq: ["$sentiment", "Negative"] }, 1, 0] }
      }
    }
  },
  { $sort: { avg_rating: 1 } }
]).toArray();
printjson(p2);

// Pipeline 3: negative feedback where refund is still null
print("=== Pipeline 3: Negative feedback with pending (null) refunds ===");
const p3 = rdb.returns_feedback.aggregate([
  { $match: { sentiment: "Negative" } },
  {
    $lookup: {
      from: "returns",
      let: { rid: "$return_id" },
      pipeline: [
        {
          $match: {
            $expr: {
              $and: [
                { $eq: ["$_id", "$$rid"] },
                { $eq: ["$refund_amount", null] }
              ]
            }
          }
        }
      ],
      as: "unrefunded_return"
    }
  },
  { $match: { "unrefunded_return.0": { $exists: true } } },
  { $unwind: "$unrefunded_return" },
  {
    $project: {
      rating: 1,
      comment: 1,
      return_id: 1,
      customer: "$unrefunded_return.customer",
      store: "$unrefunded_return.store",
      reason: "$unrefunded_return.reason"
    }
  }
]).toArray();
printjson(p3);
