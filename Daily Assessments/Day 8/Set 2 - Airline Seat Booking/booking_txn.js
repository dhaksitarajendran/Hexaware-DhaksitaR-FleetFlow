// Day 8 - Set 2: Airline seat booking multi-doc transaction
// replica set required for multi-doc txns

const airDb = db.getSiblingDB("airline_booking_db");

airDb.seats.drop();
airDb.bookings.drop();

airDb.seats.insertMany([
  { _id: "AI101-12A", flight_no: "AI101", seat_no: "12A", seat_class: "Economy", status: "Booked" },
  { _id: "AI101-12C", flight_no: "AI101", seat_no: "12C", seat_class: "Economy", status: "Available" }
]);

function bookSeatAtomic(bookingId, seatId, passengerName, farePaid) {
  const session = db.getMongo().startSession();
  const sdb = session.getDatabase("airline_booking_db");

  try {
    session.startTransaction({
      readConcern: { level: "snapshot" },
      writeConcern: { w: "majority" }
    });

    // conditional update checks availability and books atomically
    const seatUpdate = sdb.seats.updateOne(
      { _id: seatId, status: "Available" },
      { $set: { status: "Booked", booked_by: passengerName, booked_at: new Date() } }
    );

    if (seatUpdate.modifiedCount !== 1) {
      throw new Error(`Seat ${seatId} is unavailable or does not exist.`);
    }

    sdb.bookings.insertOne({
      _id: bookingId,
      seat_id: seatId,
      passenger_name: passengerName,
      fare_paid: farePaid,
      status: "Confirmed",
      booked_at: new Date()
    });

    session.commitTransaction();
    print(`COMMITTED: Booking ${bookingId} reserved seat ${seatId} for ${passengerName}.`);
  } catch (err) {
    if (session.inTransaction()) {
      session.abortTransaction();
    }
    print(`ABORTED: ${err.message}`);
  } finally {
    session.endSession();
  }
}

bookSeatAtomic(105, "AI101-12C", "Farhan", 5500.00);
// second booking on same seat gets aborted
bookSeatAtomic(106, "AI101-12C", "Gita", 5500.00);

print("--- Final Seat State ---");
printjson(airDb.seats.find().sort({ _id: 1 }).toArray());
print("--- Final Bookings ---");
printjson(airDb.bookings.find().toArray());
