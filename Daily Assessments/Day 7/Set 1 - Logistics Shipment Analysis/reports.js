// Day 7 - Set 1: Logistics $lookup pipelines

const ldb = db.getSiblingDB("logistics_db");

ldb.carriers.drop();
ldb.customers.drop();
ldb.shipments.drop();
ldb.delivery_events.drop();

ldb.carriers.insertMany([
  { _id: 1, carrier_name: "FastFreight",  service_tier: "Express" },
  { _id: 2, carrier_name: "SwiftHaul",    service_tier: "Standard" },
  { _id: 3, carrier_name: "MetroExpress", service_tier: "Express" },
  { _id: 4, carrier_name: "CoastalLine",  service_tier: "Economy" },
  { _id: 5, carrier_name: "ReserveAir",   service_tier: "Express" }
]);

ldb.customers.insertMany([
  { _id: 1, customer_name: "Apex Retail",   tier: "Enterprise", city: "Mumbai" },
  { _id: 2, customer_name: "Nova Pharma",   tier: "Enterprise", city: "Delhi" },
  { _id: 3, customer_name: "GreenMart",     tier: "SMB",        city: "Bengaluru" },
  { _id: 4, customer_name: "Zenith Auto",   tier: "Enterprise", city: "Chennai" },
  { _id: 5, customer_name: "Quiet Traders", tier: "SMB",        city: "Pune" }
]);

ldb.shipments.insertMany([
  { _id: 101, customer_id: 1, carrier_id: 1, origin: "Mumbai",    dest: "Delhi",     expected_days: 2, actual_days: 5, shipping_cost: 4500, status: "Delivered" },
  { _id: 102, customer_id: 1, carrier_id: 2, origin: "Mumbai",    dest: "Bengaluru", expected_days: 3, actual_days: 4, shipping_cost: 3800, status: "Delivered" },
  { _id: 103, customer_id: 1, carrier_id: 3, origin: "Mumbai",    dest: "Chennai",   expected_days: 2, actual_days: 2, shipping_cost: 4200, status: "Delivered" },
  { _id: 104, customer_id: 1, carrier_id: 4, origin: "Delhi",     dest: "Kochi",     expected_days: 4, actual_days: 8, shipping_cost: 2900, status: "Delivered" },
  { _id: 105, customer_id: 1, carrier_id: 1, origin: "Delhi",     dest: "Mumbai",    expected_days: 2, actual_days: 6, shipping_cost: 5100, status: "Delivered" },
  { _id: 106, customer_id: 2, carrier_id: 2, origin: "Delhi",     dest: "Bengaluru", expected_days: 3, actual_days: 3, shipping_cost: 3400, status: "Delivered" },
  { _id: 107, customer_id: 2, carrier_id: 4, origin: "Bengaluru", dest: "Chennai",   expected_days: 3, actual_days: 7, shipping_cost: 2600, status: "Delivered" },
  { _id: 108, customer_id: 3, carrier_id: 3, origin: "Bengaluru", dest: "Mumbai",    expected_days: 2, actual_days: 3, shipping_cost: 4900, status: "Delivered" },
  { _id: 109, customer_id: 3, carrier_id: 1, origin: "Bengaluru", dest: "Delhi",     expected_days: 2, actual_days: 1, shipping_cost: 3900, status: "Delivered" },
  { _id: 110, customer_id: 4, carrier_id: 2, origin: "Chennai",   dest: "Mumbai",    expected_days: 3, actual_days: 6, shipping_cost: 3600, status: "Delivered" },
  { _id: 111, customer_id: 4, carrier_id: 4, origin: "Chennai",   dest: "Bengaluru", expected_days: 3, actual_days: 6, shipping_cost: 2100, status: "Delivered" },
  { _id: 112, customer_id: 4, carrier_id: 3, origin: "Chennai",   dest: "Delhi",     expected_days: 2, actual_days: 2, shipping_cost: 4400, status: "In Transit" },
  { _id: 113, customer_id: 2, carrier_id: null, origin: "Mumbai", dest: "Kochi",     expected_days: 3, actual_days: 3, shipping_cost: 3100, status: "Pending" },
  { _id: 114, customer_id: 3, carrier_id: 1, origin: "Delhi",     dest: "Chennai",   expected_days: 2, actual_days: 5, shipping_cost: 4600, status: "Delayed" }
]);

ldb.delivery_events.insertMany([
  { _id: 1, shipment_id: 101, event_time: ISODate("2026-10-01T08:00:00Z"), event_type: "Dispatched", location: "Mumbai Central" },
  { _id: 2, shipment_id: 101, event_time: ISODate("2026-10-04T14:30:00Z"), event_type: "Delayed",    location: "Jaipur Transit" },
  { _id: 3, shipment_id: 101, event_time: ISODate("2026-10-06T10:15:00Z"), event_type: "Delivered",  location: "Delhi North" },
  { _id: 4, shipment_id: 104, event_time: ISODate("2026-10-04T09:00:00Z"), event_type: "Dispatched", location: "Delhi North" },
  { _id: 5, shipment_id: 104, event_time: ISODate("2026-10-12T16:00:00Z"), event_type: "Delivered",  location: "Kochi Coastal" },
  { _id: 6, shipment_id: 112, event_time: ISODate("2026-10-10T07:45:00Z"), event_type: "Dispatched", location: "Chennai Port" },
  { _id: 7, shipment_id: 114, event_time: ISODate("2026-10-12T08:30:00Z"), event_type: "Dispatched", location: "Delhi North" },
  { _id: 8, shipment_id: 114, event_time: ISODate("2026-10-14T11:00:00Z"), event_type: "Delayed",    location: "Hyderabad" }
]);

// Pipeline 1: shipments with sorted delivery events
print("=== Pipeline 1: Shipments with Delivery Events ===");
const p1 = ldb.shipments.aggregate([
  {
    $lookup: {
      from: "delivery_events",
      localField: "_id",
      foreignField: "shipment_id",
      as: "events"
    }
  },
  {
    $project: {
      _id: 1,
      origin: 1,
      dest: 1,
      status: 1,
      event_count: { $size: "$events" },
      events: { $sortArray: { input: "$events", sortBy: { event_time: 1 } } }
    }
  },
  { $sort: { _id: 1 } }
]).toArray();
printjson(p1);

// Pipeline 2: customers with shipment count and total spend
print("=== Pipeline 2: Customers with Their Shipments ===");
const p2 = ldb.customers.aggregate([
  {
    $lookup: {
      from: "shipments",
      localField: "_id",
      foreignField: "customer_id",
      as: "shipments"
    }
  },
  {
    $project: {
      customer_name: 1,
      tier: 1,
      shipment_count: { $size: "$shipments" },
      total_spend: { $sum: "$shipments.shipping_cost" },
      shipment_ids: "$shipments._id"
    }
  },
  { $sort: { total_spend: -1 } }
]).toArray();
printjson(p2);

// Pipeline 3: carriers with delay stats
print("=== Pipeline 3: Carriers with Delay Statistics ===");
const p3 = ldb.carriers.aggregate([
  {
    $lookup: {
      from: "shipments",
      localField: "_id",
      foreignField: "carrier_id",
      as: "shipments"
    }
  },
  {
    $addFields: {
      shipment_delays: {
        $map: {
          input: "$shipments",
          as: "s",
          in: { $subtract: ["$$s.actual_days", "$$s.expected_days"] }
        }
      }
    }
  },
  {
    $project: {
      carrier_name: 1,
      service_tier: 1,
      shipment_count: { $size: "$shipments" },
      avg_delay_days: {
        $cond: [
          { $gt: [{ $size: "$shipment_delays" }, 0] },
          { $round: [{ $avg: "$shipment_delays" }, 2] },
          null
        ]
      },
      max_delay_days: {
        $cond: [
          { $gt: [{ $size: "$shipment_delays" }, 0] },
          { $max: "$shipment_delays" },
          null
        ]
      },
      delayed_over_2_days: {
        $size: {
          $filter: {
            input: "$shipment_delays",
            as: "d",
            cond: { $gt: ["$$d", 2] }
          }
        }
      }
    }
  },
  { $sort: { avg_delay_days: -1, carrier_name: 1 } }
]).toArray();
printjson(p3);
