import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/flight.dart';

class FirestoreFlightService {
  final _db = FirebaseFirestore.instance;

  Future<List<Flight>> getFlights() async {
    final snapshot = await _db.collection("flights").get();

    return snapshot.docs.map((doc) {
      final data = doc.data();

      return Flight(
        id: data["id"],
        flightNumber: data["flightNumber"],
        departureCity: data["departureCity"],
        arrivalCity: data["arrivalCity"],
        departureTime: data["departureTime"],
        arrivalTime: data["arrivalTime"],
        price: (data["price"] as num).toDouble(),
      );
    }).toList();
  }

  Future<void> addFlight(Flight flight) async {
    await _db.collection("flights").doc(flight.id.toString()).set({
      "id": flight.id,
      "flightNumber": flight.flightNumber,
      "departureCity": flight.departureCity,
      "arrivalCity": flight.arrivalCity,
      "departureTime": flight.departureTime,
      "arrivalTime": flight.arrivalTime,
      "price": flight.price,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteFlight(int id) async {
    await _db.collection("flights").doc(id.toString()).delete();
  }
}