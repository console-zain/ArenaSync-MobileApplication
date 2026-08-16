import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/facility_model.dart';

class FacilityProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  List<FacilityModel> facilities = [];
  bool loading = false;

  Future<void> loadFacilities() async {
    loading = true;
    notifyListeners();

    try {
      final snapshot = await _db.collection("facilities").get();

      facilities = snapshot.docs
          .map((doc) {
        try {
          return FacilityModel.fromFirestore(doc);
        } catch (e) {
          debugPrint("Facility parse error: $e");
          debugPrint("Data: ${doc.data()}");
          return null;
        }
      })
          .whereType<FacilityModel>()
          .toList();
    } catch (e) {
      debugPrint("Firestore error: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}