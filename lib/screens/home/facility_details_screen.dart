import 'package:flutter/material.dart';
import '../../models/facility_model.dart';

class FacilityDetailsScreen extends StatelessWidget {
  const FacilityDetailsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final FacilityModel facility =
    ModalRoute.of(context)!.settings.arguments as FacilityModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Facility Details"),
      ),
      body: ListView(
        children: [
          // ----- IMAGE -----
          if (facility.images.isNotEmpty)
            Image.network(
              facility.images.first,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ----- NAME -----
                Text(
                  facility.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // ----- LOCATION -----
                Text(
                  facility.location,
                  style: const TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 16),

                // ----- SPORTS -----
                const Text(
                  "Sports Available",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: facility.sports
                      .map(
                        (sport) => Chip(label: Text(sport)),
                  )
                      .toList(),
                ),

                const SizedBox(height: 16),

                // ----- PRICE -----
                Text(
                  "Price per hour: LKR ${facility.pricePerHour.toStringAsFixed(0)}",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 24),

                // ----- BOOK BUTTON -----
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        "/bookingCalendar",
                        arguments: facility,
                      );
                    },
                    child: const Text("Book Now"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}