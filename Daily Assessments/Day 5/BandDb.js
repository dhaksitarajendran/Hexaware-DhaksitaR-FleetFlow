use("BankDB")
db["BankDB"].find()
db.createCollection("activityLogs", {
    capped: true,
    size: 100000,
    max: 1000
})
{ ok: 1 }
let logs = [];

for (let i = 1; i <= 20; i++) {
    logs.push({
        customerId: "C101",
        activity: i % 2 === 0 ? "LOGIN" : "LOGOUT",
        device: "Mobile",
        date: new Date(Date.now() - (20 - i) * 60000)
    });
}

db.activityLogs.insertMany(logs);

db.activityLogs.find({
    customerId: "C101",
    activity: "LOGIN"
}).sort({
    date: -1
}).limit(5);

db.activityLogs.countDocuments();
20
db.activityLogs.find({
    customerId: "C101",
    activity: "LOGIN"
}).sort({date: -1}).limit(5)
