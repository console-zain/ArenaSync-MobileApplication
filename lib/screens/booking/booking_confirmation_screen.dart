import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/facility_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/matchmaking_provider.dart';

class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({Key? key}) : super(key: key);

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState
    extends State<BookingConfirmationScreen> {
  // STEP 6.6.1 STATE
  bool _openForMatchmaking = false;
  int _playersNeeded = 4;

  @override
  Widget build(BuildContext context) {
    final args =
    ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    final FacilityModel facility = args["facility"];
    final DateTime date = args["date"];
    final String timeSlot = args["time"];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Confirm Booking"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row("Facility", facility.name),
            _row("Location", facility.location),
            _row("Date", "${date.year}-${date.month}-${date.day}"),
            _row("Time", timeSlot),
            _row(
              "Price",
              "LKR ${facility.pricePerHour.toStringAsFixed(0)}",
            ),

            const SizedBox(height: 20),

            // ✅ STEP 6.6.1 — OPEN MATCH TOGGLE
            SwitchListTile(
              title: const Text("Open match for other players"),
              value: _openForMatchmaking,
              onChanged: (v) {
                setState(() => _openForMatchmaking = v);
              },
            ),

            // ✅ Players needed input (only when open)
            if (_openForMatchmaking)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Total players needed",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (v) {
                    final parsed = int.tryParse(v);
                    if (parsed != null && parsed > 1) {
                      _playersNeeded = parsed;
                    }
                  },
                ),
              ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  final bookingProvider =
                  Provider.of<BookingProvider>(context, listen: false);

                  final result = await bookingProvider.createBooking(
                    facilityId: facility.id,
                    facilityName: facility.name,
                    date: date,
                    timeSlot: timeSlot,
                    price: facility.pricePerHour,
                  );

                  if (result == "success") {
                    // ✅ STEP 6.6.3 — CREATE MATCH IF OPEN
                    if (_openForMatchmaking) {
                      await Provider.of<MatchmakingProvider>(
                        context,
                        listen: false,
                      ).createMatch(
                        facilityId: facility.id,
                        facilityName: facility.name,
                        sport: facility.sports.first,
                        date:
                        "${date.year}-${date.month}-${date.day}",
                        timeSlot: timeSlot,
                        playersNeeded: _playersNeeded,
                      );
                    }

                    _showSuccess(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(result)),
                    );
                  }
                },
                child: const Text("Confirm Booking"),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label)),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          )
        ],
      ),
    );
  }

  void _showSuccess(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Booking Successful"),
        content: const Text("Your booking has been confirmed."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.popUntil(
                context,
                ModalRoute.withName("/home"),
              );
            },
            child: const Text("OK"),
          )
        ],
      ),
    );
  }
}