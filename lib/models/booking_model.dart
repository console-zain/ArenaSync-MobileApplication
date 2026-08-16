
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String bookingId;
  final String facilityId;
  final String userId;
  final String date;        // formatted as YYYY-MM-DD
  final String startTime;
  final String endTime;
  final String status;      // confirmed | cancelled
  final bool equipmentRented;
  final bool matchOpen;
  final String? paymentIntentId;
  final DateTime? timestamp;

  BookingModel({
    required this.bookingId,
    required this.facilityId,
    required this.userId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.equipmentRented,
    required this.matchOpen,
    required this.paymentIntentId,
    required this.timestamp,
  });

  // FROM FIRESTORE → MODEL

  factory BookingModel.fromMap(Map<String, dynamic> data) {
    return BookingModel(
      bookingId: data["bookingId"] ?? "",
      facilityId: data["facilityId"] ?? "",
      userId: data["userId"] ?? "",
      date: data["date"] ?? "",
      startTime: data["startTime"] ?? "",
      endTime: data["endTime"] ?? "",
      status: data["status"] ?? "confirmed",
      equipmentRented: data["equipmentRented"] ?? false,
      matchOpen: data["matchOpen"] ?? false,
      paymentIntentId: data["paymentIntentId"],
      timestamp: data["timestamp"] != null
          ? (data["timestamp"] as Timestamp).toDate()
          : null,
    );
  }

  // MODEL → FIRESTORE

  Map<String, dynamic> toMap() {
    return {
      "bookingId": bookingId,
      "facilityId": facilityId,
      "userId": userId,
      "date": date,
      "startTime": startTime,
      "endTime": endTime,
      "status": status,
      "equipmentRented": equipmentRented,
      "matchOpen": matchOpen,
      "paymentIntentId": paymentIntentId,
      "timestamp": timestamp,
    };
  }
}