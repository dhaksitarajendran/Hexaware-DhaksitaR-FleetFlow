// Day 6 - Set 3: Telecom usage_events aggregation pipelines

const dbRef = db.getSiblingDB("telecom_report_db");

dbRef.usage_events.drop();

dbRef.usage_events.insertMany([
  { msisdn: "9840100001", tower_id: "TWR-CHN-01", event_type: "DATA",  data_mb: 120, session_sec: 300, event_time: new Date("2026-10-14T08:05:00Z") },
  { msisdn: "9840100002", tower_id: "TWR-CHN-01", event_type: "VOICE", data_mb:   0, session_sec: 420, event_time: new Date("2026-10-14T08:22:00Z") },
  { msisdn: "9840100003", tower_id: "TWR-CHN-02", event_type: "DATA",  data_mb: 250, session_sec: 600, event_time: new Date("2026-10-14T08:45:00Z") },
  { msisdn: "9820100005", tower_id: "TWR-MUM-01", event_type: "DATA",  data_mb: 180, session_sec: 480, event_time: new Date("2026-10-14T09:10:00Z") },
  { msisdn: "9820100006", tower_id: "TWR-CHN-01", event_type: "DATA",  data_mb: 310, session_sec: 720, event_time: new Date("2026-10-14T09:20:00Z") },
  { msisdn: "9820100007", tower_id: "TWR-MUM-01", event_type: "DATA",  data_mb: 400, session_sec: 900, event_time: new Date("2026-10-14T09:35:00Z") },
  { msisdn: "9811100009", tower_id: "TWR-DEL-01", event_type: "VOICE", data_mb:   0, session_sec: 240, event_time: new Date("2026-10-14T09:50:00Z") },
  { msisdn: "9840100001", tower_id: "TWR-CHN-01", event_type: "DATA",  data_mb: 150, session_sec: 360, event_time: new Date("2026-10-14T10:05:00Z") },
  { msisdn: "9840100004", tower_id: "TWR-CHN-02", event_type: "DATA",  data_mb: 210, session_sec: 540, event_time: new Date("2026-10-14T10:15:00Z") },
  { msisdn: "9820100008", tower_id: "TWR-MUM-01", event_type: "VOICE", data_mb:   0, session_sec: 180, event_time: new Date("2026-10-14T10:30:00Z") },
  { msisdn: "9811100010", tower_id: "TWR-CHN-01", event_type: "DATA",  data_mb: 190, session_sec: 420, event_time: new Date("2026-10-14T10:42:00Z") },
  { msisdn: "9840100002", tower_id: "TWR-DEL-01", event_type: "DATA",  data_mb:  90, session_sec: 240, event_time: new Date("2026-10-14T10:55:00Z") }
]);

// 1) Hourly usage (UTC)
print("\n--- Pipeline 1: Hourly Usage ---");
dbRef.usage_events.aggregate([
  {
    $group: {
      _id: { $hour: "$event_time" },
      event_count: { $sum: 1 },
      total_data_mb: { $sum: "$data_mb" },
      total_session_sec: { $sum: "$session_sec" }
    }
  },
  { $sort: { _id: 1 } }
]).forEach((doc) => printjson(doc));

// 2) Average session length by event type
print("\n--- Pipeline 2: Average Session Length (Seconds) ---");
dbRef.usage_events.aggregate([
  {
    $group: {
      _id: "$event_type",
      events: { $sum: 1 },
      avg_session_sec: { $avg: "$session_sec" }
    }
  },
  {
    $project: {
      event_type: "$_id",
      _id: 0,
      events: 1,
      avg_session_sec: { $round: ["$avg_session_sec", 2] }
    }
  },
  { $sort: { avg_session_sec: -1 } }
]).forEach((doc) => printjson(doc));

// 3) Busiest cell tower
print("\n--- Pipeline 3: Busiest Cell Tower ---");
dbRef.usage_events.aggregate([
  {
    $group: {
      _id: "$tower_id",
      event_count: { $sum: 1 },
      total_data_mb: { $sum: "$data_mb" }
    }
  },
  { $sort: { event_count: -1, total_data_mb: -1 } },
  { $limit: 1 }
]).forEach((doc) => printjson(doc));
