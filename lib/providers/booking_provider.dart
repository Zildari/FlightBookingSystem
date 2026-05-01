import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/flight.dart';
import '../services/firestore_booking_service.dart';
import '../services/local_booking_service.dart';

class BookingProvider extends ChangeNotifier {
  final FirestoreBookingService _firestoreService = FirestoreBookingService();
  final LocalBookingService _localService = LocalBookingService();

  final List<Booking> _bookings = [];

  List<Booking> get bookings => _bookings;

  Future<void> loadBookings() async {
    _bookings.clear();

    final data = await _firestoreService.getMyBookings();
    _bookings.addAll(data);

    await _localService.saveBookings(_bookings);

    notifyListeners();
  }

  Future<void> addBooking(
      Flight flight,
      String passengerName,
      String seatNumber,
      ) async {
    final newBooking = Booking(
      id: DateTime.now().millisecondsSinceEpoch,
      flight: flight,
      passengerName: passengerName,
      seatNumber: seatNumber,
      status: "booked",
    );

    await _firestoreService.addBooking(newBooking);

    _bookings.add(newBooking);

    await _localService.saveBookings(_bookings);

    notifyListeners();
  }

  Future<void> removeBooking(int id) async {
    await _firestoreService.deleteBooking(id);

    _bookings.removeWhere((booking) => booking.id == id);

    await _localService.saveBookings(_bookings);

    notifyListeners();
  }

  Future<void> cancelBooking(int id) async {
    await _firestoreService.cancelBooking(id);

    final booking = _bookings.firstWhere(
          (booking) => booking.id == id,
    );

    booking.status = "cancelled";

    await _localService.saveBookings(_bookings);

    notifyListeners();
  }

  Future<void> clearLocalBookings() async {
    await _localService.clearBookings();
  }
}