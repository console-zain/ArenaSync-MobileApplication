import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BookingProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ---------------------------------------------------------------------------
  // CREATE BOOKING
  // ---------------------------------------------------------------------------
  Future<String> createBooking({
    required String facilityId,
    required String facilityName,
    required DateTime date,
    required String timeSlot,
    required double price,
  }) async {
    try {
      final user = _auth.currentUser!;

      await _db.collection("bookings").add({
        "userId": user.uid,
        "facilityId": facilityId,
        "facilityName": facilityName,
        "date": "${date.year}-${date.month}-${date.day}",
        "timeSlot": timeSlot,
        "price": price,
        "status": "confirmed",
        "createdAt": FieldValue.serverTimestamp(),
      });

      return "success";
    } catch (e) {
      return e.toString();
    }
  }

  // ---------------------------------------------------------------------------
  // STREAM USER BOOKINGS
  // ---------------------------------------------------------------------------
  Stream<List<Map<String, dynamic>>> streamUserBookings(String userId) {
    return _db
        .collection("bookings")
        .where("userId", isEqualTo: userId)
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data["bookingId"] = doc.id;
        return data;
      }).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // CANCEL BOOKING
  // ---------------------------------------------------------------------------
  Future<String> cancelBooking(String bookingId) async {
    try {
      await _db
          .collection("bookings")
          .doc(bookingId)
          .update({"status": "cancelled"});
      return "success";
    } catch (e) {
      return e.toString();
    }
  }
}