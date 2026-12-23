// Day 8 - Set 1: Bank transfer multi-doc transaction
// replica set required for multi-doc txns

const bankDb = db.getSiblingDB("bank_transfer_db");

bankDb.accounts.drop();
bankDb.ledger.drop();

bankDb.accounts.insertMany([
  { _id: "A101", holder_name: "Arun Kumar",  balance: 50000.00, status: "Active" },
  { _id: "A102", holder_name: "Meera Devi",  balance: 20000.00, status: "Active" },
  { _id: "A103", holder_name: "Frozen Corp", balance: 15000.00, status: "Frozen" }
]);

function transferFunds(fromId, toId, amount, simulateCrashAfterDebit = false) {
  const session = db.getMongo().startSession();
  const sdb = session.getDatabase("bank_transfer_db");

  try {
    session.startTransaction({
      readConcern: { level: "snapshot" },
      writeConcern: { w: "majority" }
    });

    const fromAcc = sdb.accounts.findOne({ _id: fromId });
    const toAcc   = sdb.accounts.findOne({ _id: toId });

    if (!fromAcc || !toAcc) throw new Error("Account not found.");
    if (fromAcc.status !== "Active" || toAcc.status !== "Active") {
      throw new Error("Both accounts must be Active.");
    }
    if (amount <= 0) throw new Error("Amount must be positive.");
    if (fromAcc.balance < amount) throw new Error("Insufficient funds.");

    const debitRes = sdb.accounts.updateOne(
      { _id: fromId, status: "Active", balance: { $gte: amount } },
      { $inc: { balance: -amount } }
    );
    if (debitRes.modifiedCount !== 1) throw new Error("Debit failed.");

    if (simulateCrashAfterDebit) {
      throw new Error("Simulated crash immediately after debit!");
    }

    const creditRes = sdb.accounts.updateOne(
      { _id: toId, status: "Active" },
      { $inc: { balance: amount } }
    );
    if (creditRes.modifiedCount !== 1) throw new Error("Credit failed.");

    sdb.ledger.insertMany([
      { account_id: fromId, type: "Debit",  amount: amount, ts: new Date(), note: `Transfer to ${toId}` },
      { account_id: toId,   type: "Credit", amount: amount, ts: new Date(), note: `Transfer from ${fromId}` }
    ]);

    session.commitTransaction();
    print(`COMMITTED: ${amount} transferred from ${fromId} to ${toId}`);
  } catch (err) {
    if (session.inTransaction()) {
      session.abortTransaction();
    }
    print(`ABORTED (rolled back): ${err.message}`);
  } finally {
    session.endSession();
  }
}

print("--- Initial Balances ---");
printjson(bankDb.accounts.find().sort({ _id: 1 }).toArray());

transferFunds("A101", "A102", 5000.00, false);

// fail after debit to test abortTransaction()
transferFunds("A101", "A102", 7000.00, true);

print("--- Final Balances (Expected: A101=45000, A102=25000, A103=15000) ---");
printjson(bankDb.accounts.find().sort({ _id: 1 }).toArray());
