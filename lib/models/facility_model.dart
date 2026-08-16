import 'package:cloud_firestore/cloud_firestore.dart';

class FacilityModel {
  final String id;
  final String name;
  final String location;
  final List<String> sports;
  final List<String> images;
  final double pricePerHour;

  FacilityModel({
    required this.id,
    required this.name,
    required this.location,
    required this.sports,
    required this.images,
    required this.pricePerHour,
  });

  factory FacilityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return FacilityModel(
      id: doc.id, // ✅ ALWAYS SAFE
      name: data["name"] ?? "",
      location: data["location"] ?? "",
      sports: List<String>.from(data["sports"] ?? []),
      images: List<String>.from(data["images"] ?? []),
      pricePerHour: (data["pricePerHour"] ?? 0).toDouble(),
    );
  }

}