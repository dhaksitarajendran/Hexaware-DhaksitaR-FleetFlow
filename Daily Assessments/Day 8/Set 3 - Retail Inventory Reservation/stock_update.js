// Day 8 - Set 3: Single-document atomic stock update

const invDb = db.getSiblingDB("retail_inventory_db");

invDb.products.drop();
invDb.products.insertMany([
  { sku: "SKU-101", product_name: "Laptop Air",       category: "Electronics", stock_qty: 10 },
  { sku: "SKU-102", product_name: "Noise Headphones", category: "Electronics", stock_qty:  4 }
]);

function reserveSingleSkuAtomic(sku, qty) {
  // atomic check + decrement (no multi-doc txn needed for one doc)
  const res = invDb.products.updateOne(
    { sku: sku, stock_qty: { $gte: qty } },
    { $inc: { stock_qty: -qty } }
  );

  if (res.modifiedCount === 1) {
    print(`RESERVED: ${qty} unit(s) of ${sku}.`);
    return true;
  } else {
    print(`REJECTED: Insufficient stock or unknown SKU for ${sku} (requested ${qty}).`);
    return false;
  }
}

reserveSingleSkuAtomic("SKU-101", 2);  // 10 -> 8
reserveSingleSkuAtomic("SKU-102", 10); // rejected (only 4 left)

print("--- Final Product Stock ---");
printjson(invDb.products.find({}, { _id: 0 }).sort({ sku: 1 }).toArray());

// For multi-SKU updates or writing to an orders collection together,
// wrap the writes in session.startTransaction() / commitTransaction().
