db.order_items.aggregate([
    {
        $group: {
            _id: "$orderId",
            total: {
                $sum: {
                    $multiply: ["$quantity", "$unitPrice"]
                }
            }
        }
    },
    {
        $group: {
            _id: null,
            averageBasket: { $avg: "$total" }
        }
    }
]);