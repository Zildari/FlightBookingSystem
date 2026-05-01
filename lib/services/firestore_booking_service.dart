import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/booking.dart';
import '../models/flight.dart';

class FirestoreBookingService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> addBooking(Booking booking) async {
    final uid = _auth.currentUser!.uid;

    await _db.collection("bookings").doc(booking.id.toString()).set({
      "id": booking.id,
      "userId": uid,
      "flightId": booking.flight.id,
      "flightNumber": booking.flight.flightNumber,
      "departureCity": booking.flight.departureCity,
      "arrivalCity": booking.flight.arrivalCity,
      "departureTime": booking.flight.departureTime,
      "arrivalTime": booking.flight.arrivalTime,
      "price": booking.flight.price,
      "passengerName": booking.passengerName,
      "seatNumber": booking.seatNumber,
      "status": booking.status,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  Future<List<Booking>> getMyBookings() async {
    final uid = _auth.currentUser!.uid;

    final snapshot = await _db
        .collection("bookings")
        .where("userId", isEqualTo: uid)
        .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      final flight = Flight(
        id: data["flightId"],
        flightNumber: data["flightNumber"],
        departureCity: data["departureCity"],
        arrivalCity: data["arrivalCity"],
        departureTime: data["departureTime"],
        arrivalTime: data["arrivalTime"],
        price: (data["price"] as num).toDouble(),
      );

      return Booking(
        id: data["id"],
        flight: flight,
        passengerName: data["passengerName"],
        seatNumber: data["seatNumber"],
        status: data["status"],
      );
    }).toList();
  }

  Future<void> cancelBooking(int bookingId) async {
    await _db.collection("bookings").doc(bookingId.toString()).update({
      "status": "cancelled",
    });
  }

  Future<void> deleteBooking(int bookingId) async {
    await _db.collection("bookings").doc(bookingId.toString()).delete();
  }
}