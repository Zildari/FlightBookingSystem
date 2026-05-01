import 'package:flutter/material.dart';

import '../models/flight.dart';
import '../services/firestore_flight_service.dart';

class FlightProvider extends ChangeNotifier {
  final FirestoreFlightService _firestoreService = FirestoreFlightService();

  List<Flight> _flights = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Flight> get flights => _flights;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadFlights() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _flights = await _firestoreService.getFlights();
    } catch (e) {
      _errorMessage = "Ошибка загрузки рейсов: $e";
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addFlight(Flight flight) async {
    _errorMessage = null;

    try {
      await _firestoreService.addFlight(flight);
      _flights.add(flight);
    } catch (e) {
      _errorMessage = "Ошибка добавления рейса: $e";
    }

    notifyListeners();
  }

  Future<void> removeFlight(int id) async {
    _errorMessage = null;

    try {
      await _firestoreService.deleteFlight(id);
      _flights.removeWhere((flight) => flight.id == id);
    } catch (e) {
      _errorMessage = "Ошибка удаления рейса: $e";
    }

    notifyListeners();
  }
}