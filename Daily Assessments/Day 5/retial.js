
use("RetailDB")

db.createCollection("reviews", {validator: {
        $jsonSchema: {bsonType: "object",
            required: ["SKU", "customer", "rating", "review"],
            properties: {
                SKU: { bsonType: "string" },
                customer: { bsonType: "string" },
             rating: {
                    bsonType: "int",
                    minimum: 1,
                    maximum: 5
                },
                review: { bsonType: "string" }
            }
        }
    }
})

db.reviews.insertMany([
    {
        SKU: "P101",
        customer: "Arun",
        rating: 5,
        review: "Excellent laptop"
    },
    {
        SKU: "P102",
        customer: "Priya",
        rating: 4,
        review: "Good quality shirt"
    },
    {
        SKU: "P103",
        customer: "Ravi",
        rating: 3,
        review: "Average sofa"
    }
])

db.reviews.find({ SKU: "P101" })

db.reviews.updateOne(
    { customer: "Arun", SKU: "P101" },
    { $set: { rating: 4, review: "Good laptop" } }
)

db.reviews.deleteOne({
    customer: "Ravi",
    SKU: "P103"
})
