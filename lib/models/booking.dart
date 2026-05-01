import 'flight.dart';

class Booking {
  final int id;
  final Flight flight;
  final String passengerName;
  final String seatNumber;
  String status;

  Booking({
    required this.id,
    required this.flight,
    required this.passengerName,
    required this.seatNumber,
    required this.status,
  });
}