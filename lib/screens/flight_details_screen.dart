import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flight.dart';
import '../providers/booking_provider.dart';
import 'success_screen.dart';
import '../services/user_service.dart';

class FlightDetailsScreen extends StatefulWidget {
  final Flight flight;

  const FlightDetailsScreen({
    super.key,
    required this.flight,
  });

  @override
  State<FlightDetailsScreen> createState() => _FlightDetailsScreenState();
}

class _FlightDetailsScreenState extends State<FlightDetailsScreen> {
  final nameController = TextEditingController();
  final seatController = TextEditingController();
  String? role;
  bool isRoleLoading = true;

  @override
  void dispose() {
    nameController.dispose();
    seatController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    loadRole();
  }

  Future<void> loadRole() async {
    final result = await UserService().getUserRole();

    if (!mounted) return;

    setState(() {
      role = result;
      isRoleLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final flight = widget.flight;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Flight Details"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Text(
              "Flight ${flight.flightNumber}",
              style: const TextStyle(fontSize: 24),
            ),

            const SizedBox(height: 20),

            Text("${flight.departureCity} → ${flight.arrivalCity}"),
            Text("Departure: ${flight.departureTime}"),
            Text("Arrival: ${flight.arrivalTime}"),
            Text("Price: \$${flight.price}"),

            const SizedBox(height: 30),

            const Text(
              "Passenger Name",
              style: TextStyle(fontSize: 16),
            ),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                hintText: "Enter name",
              ),
            ),

            const SizedBox(height: 15),

            const Text(
              "Seat Number",
              style: TextStyle(fontSize: 16),
            ),
            TextField(
              controller: seatController,
              decoration: const InputDecoration(
                hintText: "A1, B2...",
              ),
            ),

            const SizedBox(height: 30),

            if (!isRoleLoading && role == "client")
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final seat = seatController.text.trim();

                    if (name.isEmpty || seat.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Заполните все поля"),
                        ),
                      );
                      return;
                    }

                    final bookingProvider = context.read<BookingProvider>();

                    await bookingProvider.addBooking(
                      flight,
                      name,
                      seat,
                    );

                    if (!context.mounted) return;

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SuccessScreen(),
                      ),
                    );
                  },
                  child: const Text("Book Ticket"),
                ),
              ),

            if (!isRoleLoading && role == "admin")
              const Center(
                child: Text(
                  "Admin mode: booking is disabled",
                  style: TextStyle(fontSize: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }
}