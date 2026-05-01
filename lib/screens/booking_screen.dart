import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/booking_provider.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookingProvider>().loadBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = context.watch<BookingProvider>();
    final bookings = bookingProvider.bookings;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Bookings"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              bookingProvider.loadBookings();
            },
          ),
        ],
      ),

      body: bookings.isEmpty
          ? const Center(
        child: Text("No bookings yet"),
      )
          : ListView.builder(
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          final booking = bookings[index];

          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.flight),
              title: Text(
                "${booking.flight.departureCity} → ${booking.flight.arrivalCity}",
              ),
              subtitle: Text(
                "Flight ${booking.flight.flightNumber}\n"
                    "Seat: ${booking.seatNumber}\n"
                    "Status: ${booking.status}",
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.cancel),
                    onPressed: () async {
                      await bookingProvider.cancelBooking(booking.id);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () async {
                      await bookingProvider.removeBooking(booking.id);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}