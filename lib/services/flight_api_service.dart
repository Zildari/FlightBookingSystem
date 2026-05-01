import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/flight.dart';

class FlightApiService {
  static const String baseUrl = "https://dummyjson.com/users";

  Future<List<Flight>> getFlights() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final Map<String, dynamic> json = jsonDecode(response.body);
      final List data = json["users"];

      return data.take(5).map((item) {
        final int id = item["id"];

        return Flight(
          id: id,
          flightNumber: "SU${100 + id}",
          departureCity: "Moscow",
          arrivalCity: item["address"]["city"],
          departureTime: "10:00",
          arrivalTime: "13:30",
          price: (250 + id * 20).toDouble(),
        );
      }).toList();
    } else {
      throw Exception("Failed to load flights. Status: ${response.statusCode}");
    }
  }

  Future<bool> addFlight(Flight flight) async {
    final response = await http.post(
      Uri.parse("https://dummyjson.com/users/add"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "firstName": flight.flightNumber,
        "lastName": flight.arrivalCity,
        "age": 25,
      }),
    );

    return response.statusCode == 200 || response.statusCode == 201;
  }
}