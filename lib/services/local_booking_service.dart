import 'package:hive/hive.dart';
import '../models/booking.dart';

class LocalBookingService {
  final Box _box = Hive.box('bookingsBox');

  Future<void> saveBookings(List<Booking> bookings) async {
    final data = bookings.map((booking) {
      return {
        "id": booking.id,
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
      };
    }).toList();

    await _box.put("bookings", data);
  }

  List<Map<String, dynamic>> getLocalBookings() {
    final data = _box.get("bookings", defaultValue: []);

    return List<Map<String, dynamic>>.from(
      data.map((item) => Map<String, dynamic>.from(item)),
    );
  }

  Future<void> clearBookings() async {
    await _box.delete("bookings");
  }
}