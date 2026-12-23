// Day 7 - Set 2: Bank Loan $lookup pipelines

const bdb = db.getSiblingDB("bank_loan_db");

bdb.customers.drop();
bdb.loans.drop();
bdb.repayments.drop();

bdb.customers.insertMany([
  { _id: 1, full_name: "Aarav Sharma",   city: "Bengaluru", credit_score: 760 },
  { _id: 2, full_name: "Diya Krishnan",  city: "Chennai",   credit_score: 710 },
  { _id: 3, full_name: "Kabir Malhotra", city: "Delhi",     credit_score: 680 },
  { _id: 4, full_name: "Meera Joshi",    city: "Mumbai",    credit_score: 790 },
  { _id: 5, full_name: "Ritesh Gupta",   city: "Delhi",     credit_score: 650 },
  { _id: 6, full_name: "Ananya Menon",   city: "Chennai",   credit_score: 730 },
  { _id: 7, full_name: "Sanjay Patel",   city: "Mumbai",    credit_score: 810 }
]);

bdb.loans.insertMany([
  { _id: 1001, customer_id: 1, branch: "MG Road Branch",    loan_type: "Home",     principal_amount: 5000000, status: "Active" },
  { _id: 1002, customer_id: 1, branch: "Anna Salai Branch", loan_type: "Personal", principal_amount:  600000, status: "Delinquent" },
  { _id: 1003, customer_id: 2, branch: "Anna Salai Branch", loan_type: "Auto",     principal_amount: 1200000, status: "Active" },
  { _id: 1004, customer_id: 3, branch: "Anna Salai Branch", loan_type: "Business", principal_amount: 2500000, status: "Delinquent" },
  { _id: 1005, customer_id: 3, branch: "Connaught Place",   loan_type: "Home",     principal_amount: 4200000, status: "Active" },
  { _id: 1006, customer_id: 4, branch: "BKC Branch",        loan_type: "Home",     principal_amount: 6500000, status: "Active" },
  { _id: 1007, customer_id: 5, branch: "Connaught Place",   loan_type: "Personal", principal_amount:  450000, status: "Delinquent" },
  { _id: 1008, customer_id: 6, branch: "MG Road Branch",    loan_type: "Auto",     principal_amount:  900000, status: "Active" },
  { _id: 1009, customer_id: 7, branch: "BKC Branch",        loan_type: "Business", principal_amount: 3000000, status: "Active" }
]);

bdb.repayments.insertMany([
  { _id: 1, loan_id: 1001, payment_date: ISODate("2026-09-05"), amount_paid: 45000, payment_mode: "AutoDebit" },
  { _id: 2, loan_id: 1001, payment_date: ISODate("2026-10-05"), amount_paid: 45000, payment_mode: "AutoDebit" },
  { _id: 3, loan_id: 1002, payment_date: ISODate("2026-06-10"), amount_paid: 18000, payment_mode: "UPI" },
  { _id: 4, loan_id: 1003, payment_date: ISODate("2026-09-20"), amount_paid: 25000, payment_mode: "NEFT" },
  { _id: 5, loan_id: 1004, payment_date: ISODate("2026-05-15"), amount_paid: 52000, payment_mode: "NEFT" },
  { _id: 6, loan_id: 1005, payment_date: ISODate("2026-10-01"), amount_paid: 38000, payment_mode: "AutoDebit" },
  { _id: 7, loan_id: 1006, payment_date: ISODate("2026-09-28"), amount_paid: 58000, payment_mode: "AutoDebit" },
  { _id: 8, loan_id: 1008, payment_date: ISODate("2026-10-10"), amount_paid: 19500, payment_mode: "UPI" },
  { _id: 9, loan_id: 1009, payment_date: ISODate("2026-09-12"), amount_paid: 62000, payment_mode: "RTGS" }
]);

// Pipeline 1: loans with customer info
print("=== Pipeline 1: Loans with Customer Details ===");
const p1 = bdb.loans.aggregate([
  {
    $lookup: {
      from: "customers",
      localField: "customer_id",
      foreignField: "_id",
      as: "customer"
    }
  },
  { $unwind: "$customer" },
  {
    $project: {
      _id: 1,
      branch: 1,
      loan_type: 1,
      principal_amount: 1,
      status: 1,
      customer_name: "$customer.full_name",
      credit_score: "$customer.credit_score"
    }
  },
  { $sort: { _id: 1 } }
]).toArray();
printjson(p1);

// Pipeline 2: loans with full repayment history
print("=== Pipeline 2: Loans with Customer & Repayment History ===");
const p2 = bdb.loans.aggregate([
  {
    $lookup: {
      from: "customers",
      localField: "customer_id",
      foreignField: "_id",
      as: "customer"
    }
  },
  {
    $lookup: {
      from: "repayments",
      localField: "_id",
      foreignField: "loan_id",
      as: "repayments"
    }
  },
  { $unwind: "$customer" },
  {
    $project: {
      _id: 1,
      customer_name: "$customer.full_name",
      principal_amount: 1,
      repayment_count: { $size: "$repayments" },
      total_repaid: { $sum: "$repayments.amount_paid" },
      repayments: 1
    }
  },
  { $sort: { _id: 1 } }
]).toArray();
printjson(p2);

// Pipeline 3: loans with most recent repayment only (preserveNullAndEmptyArrays keeps loan 1007)
print("=== Pipeline 3: Loans with Last (Most Recent) Repayment ===");
const p3 = bdb.loans.aggregate([
  {
    $lookup: {
      from: "customers",
      localField: "customer_id",
      foreignField: "_id",
      as: "customer"
    }
  },
  {
    $lookup: {
      from: "repayments",
      let: { lid: "$_id" },
      pipeline: [
        { $match: { $expr: { $eq: ["$loan_id", "$$lid"] } } },
        { $sort: { payment_date: -1, _id: -1 } },
        { $limit: 1 }
      ],
      as: "last_repayment"
    }
  },
  { $unwind: "$customer" },
  {
    $unwind: {
      path: "$last_repayment",
      preserveNullAndEmptyArrays: true
    }
  },
  {
    $project: {
      _id: 1,
      customer_name: "$customer.full_name",
      status: 1,
      last_payment_date: { $ifNull: ["$last_repayment.payment_date", null] },
      last_amount_paid:  { $ifNull: ["$last_repayment.amount_paid", 0] },
      last_payment_mode: { $ifNull: ["$last_repayment.payment_mode", "None"] }
    }
  },
  { $sort: { _id: 1 } }
]).toArray();
printjson(p3);
