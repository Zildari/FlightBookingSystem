import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/flight.dart';
import '../providers/flight_provider.dart';
import '../services/user_service.dart';
import 'flight_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? role;
  bool isRoleLoading = true;

  final flightNumberController = TextEditingController();
  final departureCityController = TextEditingController();
  final arrivalCityController = TextEditingController();
  final departureTimeController = TextEditingController();
  final arrivalTimeController = TextEditingController();
  final priceController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<FlightProvider>().loadFlights();

      final result = await UserService().getUserRole();

      if (!mounted) return;

      setState(() {
        role = result;
        isRoleLoading = false;
      });
    });
  }

  @override
  void dispose() {
    flightNumberController.dispose();
    departureCityController.dispose();
    arrivalCityController.dispose();
    departureTimeController.dispose();
    arrivalTimeController.dispose();
    priceController.dispose();
    super.dispose();
  }

  void showAddFlightDialog() {
    flightNumberController.clear();
    departureCityController.clear();
    arrivalCityController.clear();
    departureTimeController.clear();
    arrivalTimeController.clear();
    priceController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Add Flight"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: flightNumberController,
                  decoration: const InputDecoration(labelText: "Flight number"),
                ),
                TextField(
                  controller: departureCityController,
                  decoration: const InputDecoration(labelText: "Departure city"),
                ),
                TextField(
                  controller: arrivalCityController,
                  decoration: const InputDecoration(labelText: "Arrival city"),
                ),
                TextField(
                  controller: departureTimeController,
                  decoration: const InputDecoration(labelText: "Departure time"),
                ),
                TextField(
                  controller: arrivalTimeController,
                  decoration: const InputDecoration(labelText: "Arrival time"),
                ),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Price"),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                final provider = context.read<FlightProvider>();
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(dialogContext);

                final price = double.tryParse(priceController.text.trim());

                if (price == null) {
                  messenger.showSnackBar(
                    const SnackBar(content: Text("Введите корректную цену")),
                  );
                  return;
                }

                final newFlight = Flight(
                  id: DateTime.now().millisecondsSinceEpoch,
                  flightNumber: flightNumberController.text.trim(),
                  departureCity: departureCityController.text.trim(),
                  arrivalCity: arrivalCityController.text.trim(),
                  departureTime: departureTimeController.text.trim(),
                  arrivalTime: arrivalTimeController.text.trim(),
                  price: price,
                );

                await provider.addFlight(newFlight);

                if (!mounted) return;

                navigator.pop();

                messenger.showSnackBar(
                  const SnackBar(content: Text("Рейс добавлен")),
                );
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final flightProvider = context.watch<FlightProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Flights"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              flightProvider.loadFlights();
            },
          ),

          if (!isRoleLoading && role == "admin")
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: showAddFlightDialog,
            ),
        ],
      ),

      body: flightProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : flightProvider.errorMessage != null
          ? Center(child: Text(flightProvider.errorMessage!))
          : ListView.builder(
        itemCount: flightProvider.flights.length,
        itemBuilder: (context, index) {
          final flight = flightProvider.flights[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.flight),
              title: Text(
                "${flight.departureCity} → ${flight.arrivalCity}",
              ),
              subtitle: Text(
                "Flight ${flight.flightNumber}\n"
                    "${flight.departureTime} - ${flight.arrivalTime}",
              ),
              trailing: role == "admin"
                  ? IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () {
                  context.read<FlightProvider>().removeFlight(flight.id);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Рейс удалён"),
                    ),
                  );
                },
              )
                  : Text("\$${flight.price}"),
              onTap: () {
                if (role == "admin") {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Admin can manage flights, booking is disabled"),
                    ),
                  );
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FlightDetailsScreen(flight: flight),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}