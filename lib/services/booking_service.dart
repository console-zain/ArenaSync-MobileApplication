import 'package:cloud_firestore/cloud_firestore.dart';

class BookingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;


  // CREATE BOOKING DOCUMENT

  Future<String> createBooking({
    required String facilityId,
    required String userId,
    required DateTime date,
    required String startTime,
    required String endTime,
    bool equipmentRented = false,
    bool matchOpen = false,
    String? paymentIntentId,
  }) async {
    try {
      // Check for conflicts
      final conflict = await checkConflict(
        facilityId: facilityId,
        date: date,
        startTime: startTime,
      );

      if (conflict) {
        return "The selected slot is already booked.";
      }

      final bookingId = _db.collection("bookings").doc().id;

      await _db.collection("bookings").doc(bookingId).set({
        "bookingId": bookingId,
        "facilityId": facilityId,
        "userId": userId,
        "date": dateKey(date),
        "startTime": startTime,
        "endTime": endTime,
        "status": "confirmed",
        "equipmentRented": equipmentRented,
        "matchOpen": matchOpen,
        "paymentIntentId": paymentIntentId,
        "timestamp": FieldValue.serverTimestamp(),
      });

      return "success";
    } catch (e) {
      return e.toString();
    }
  }


  // CHECK BOOKING CONFLICT

  Future<bool> checkConflict({
    required String facilityId,
    required DateTime date,
    required String startTime,
  }) async {
    final snapshot = await _db
        .collection("bookings")
        .where("facilityId", isEqualTo: facilityId)
        .where("date", isEqualTo: dateKey(date))
        .where("startTime", isEqualTo: startTime)
        .get();

    return snapshot.docs.isNotEmpty;
  }


  // LOAD ALL BOOKINGS FOR A USER

  Future<List<Map<String, dynamic>>> loadUserBookings(String userId) async {
    final snapshot = await _db
        .collection("bookings")
        .where("userId", isEqualTo: userId)
        .orderBy("timestamp", descending: true)
        .get();

    return snapshot.docs.map((d) => d.data()).toList();
  }


  // REALTIME STREAM OF BOOKINGS FOR USER

  Stream<List<Map<String, dynamic>>> streamUserBookings(String userId) {
    return _db
        .collection("bookings")
        .where("userId", isEqualTo: userId)
        .orderBy("timestamp", descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }


  // CANCEL BOOKING

  Future<String> cancelBooking(String bookingId) async {
    try {
      await _db.collection("bookings").doc(bookingId).update({
        "status": "cancelled",
      });
      return "success";
    } catch (e) {
      return e.toString();
    }
  }


  // UTILITY: DATE KEY FORMAT

  String dateKey(DateTime d) {
    return "${d.year}-${d.month}-${d.day}";
  }
}