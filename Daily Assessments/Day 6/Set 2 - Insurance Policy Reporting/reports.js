// Day 6 - Set 2: Insurance claims_notes aggregation pipelines

const dbRef = db.getSiblingDB("insurance_report_db");

dbRef.claims_notes.drop();

dbRef.claims_notes.insertMany([
  { claim_id: 1, policy_number: "POL-2025-100002", status: "Settled",     damage_category: "Hospitalisation", filed_date: new Date("2026-06-12T00:00:00Z"), settled_date: new Date("2026-06-22T00:00:00Z"), notes: "Cashless approval granted." },
  { claim_id: 2, policy_number: "POL-2025-100003", status: "Settled",     damage_category: "Collision",       filed_date: new Date("2026-07-04T00:00:00Z"), settled_date: new Date("2026-07-18T00:00:00Z"), notes: "Garage survey completed." },
  { claim_id: 3, policy_number: "POL-2026-200005", status: "Approved",    damage_category: "Hospitalisation", filed_date: new Date("2026-08-28T00:00:00Z"), settled_date: null,                                notes: "Pending bank payout batch." },
  { claim_id: 4, policy_number: "POL-2026-200007", status: "UnderReview", damage_category: "Hospitalisation", filed_date: new Date("2026-09-10T00:00:00Z"), settled_date: null,                                notes: "Awaiting discharge summary." },
  { claim_id: 5, policy_number: "POL-2026-200009", status: "Settled",     damage_category: "Windshield",      filed_date: new Date("2026-09-30T00:00:00Z"), settled_date: new Date("2026-10-06T00:00:00Z"), notes: "Fast-track glass replacement." },
  { claim_id: 6, policy_number: "POL-2026-200008", status: "Settled",     damage_category: "Collision",       filed_date: new Date("2026-09-08T00:00:00Z"), settled_date: new Date("2026-09-20T00:00:00Z"), notes: "Front bumper replaced." },
  { claim_id: 7, policy_number: "POL-2026-200006", status: "Rejected",    damage_category: "WaterDamage",     filed_date: new Date("2026-08-15T00:00:00Z"), settled_date: null,                                notes: "Excluded pre-existing seepage." },
  { claim_id: 8, policy_number: "POL-2026-200004", status: "UnderReview", damage_category: "Theft",           filed_date: new Date("2026-10-01T00:00:00Z"), settled_date: null,                                notes: "FIR copy verified." },
  { claim_id: 9, policy_number: "POL-2026-200010", status: "Settled",     damage_category: "Hospitalisation", filed_date: new Date("2026-09-01T00:00:00Z"), settled_date: new Date("2026-09-09T00:00:00Z"), notes: "Day-care surgery reimbursed." }
]);

// 1) Claims per status
print("\n--- Pipeline 1: Claims per Status ---");
dbRef.claims_notes.aggregate([
  {
    $group: {
      _id: "$status",
      claim_count: { $sum: 1 }
    }
  },
  { $sort: { claim_count: -1, _id: 1 } }
]).forEach((doc) => printjson(doc));

// 2) Average settlement time in days
print("\n--- Pipeline 2: Average Settlement Time (Days) ---");
dbRef.claims_notes.aggregate([
  { $match: { status: "Settled", settled_date: { $ne: null } } },
  {
    $project: {
      damage_category: 1,
      settlement_days: {
        $divide: [{ $subtract: ["$settled_date", "$filed_date"] }, 86400000]
      }
    }
  },
  {
    $group: {
      _id: null,
      settled_claims: { $sum: 1 },
      avg_settlement_days: { $avg: "$settlement_days" }
    }
  },
  {
    $project: {
      _id: 0,
      settled_claims: 1,
      avg_settlement_days: { $round: ["$avg_settlement_days", 2] }
    }
  }
]).forEach((doc) => printjson(doc));

// 3) Top 3 damage categories
print("\n--- Pipeline 3: Top 3 Damage Categories ---");
dbRef.claims_notes.aggregate([
  {
    $group: {
      _id: "$damage_category",
      claim_count: { $sum: 1 }
    }
  },
  { $sort: { claim_count: -1, _id: 1 } },
  { $limit: 3 }
]).forEach((doc) => printjson(doc));
