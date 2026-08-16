import 'package:flutter/material.dart';
import '../../models/facility_model.dart';

class BookingCalendarScreen extends StatefulWidget {
  const BookingCalendarScreen({Key? key}) : super(key: key);

  @override
  State<BookingCalendarScreen> createState() => _BookingCalendarScreenState();
}

class _BookingCalendarScreenState extends State<BookingCalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;

  final List<String> _timeSlots = const [
    "06:00 - 07:00",
    "07:00 - 08:00",
    "08:00 - 09:00",
    "09:00 - 10:00",
    "10:00 - 11:00",
    "11:00 - 12:00",
    "12:00 - 13:00",
    "13:00 - 14:00",
    "14:00 - 15:00",
    "15:00 - 16:00",
    "16:00 - 17:00",
    "17:00 - 18:00",
    "18:00 - 19:00",
    "19:00 - 20:00",
    "20:00 - 21:00",
  ];

  @override
  Widget build(BuildContext context) {
    final FacilityModel facility =
    ModalRoute.of(context)!.settings.arguments as FacilityModel;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Date & Time"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // -------- DATE PICKER --------
            const Text(
              "Select Date",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _pickDate,
              child: Text(
                "${_selectedDate.year}-${_selectedDate.month}-${_selectedDate.day}",
              ),
            ),

            const SizedBox(height: 24),

            // -------- TIME SLOTS --------
            const Text(
              "Select Time Slot",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: GridView.builder(
                itemCount: _timeSlots.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 3,
                ),
                itemBuilder: (context, index) {
                  final slot = _timeSlots[index];
                  final selected = slot == _selectedTime;

                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedTime = slot);
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: selected
                            ? Colors.blueAccent
                            : Colors.grey.shade200,
                      ),
                      child: Text(
                        slot,
                        style: TextStyle(
                          color: selected ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // -------- CONTINUE BUTTON --------
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _selectedTime == null
                    ? null
                    : () {
                  Navigator.pushNamed(
                    context,
                    "/bookingConfirmation",
                    arguments: {
                      "facility": facility,
                      "date": _selectedDate,
                      "time": _selectedTime,
                    },
                  );
                },
                child: const Text("Continue"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }
}