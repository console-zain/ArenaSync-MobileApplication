import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EquipmentProvider extends ChangeNotifier {
  final _db = FirebaseFirestore.instance;

  bool loading = false;
  List<Map<String, dynamic>> equipment = [];


  // LOAD EQUIPMENT FOR A FACILITY

  Future<void> loadEquipment(String facilityId) async {
    loading = true;
    notifyListeners();

    final snapshot = await _db
        .collection("equipment")
        .where("facilityId", isEqualTo: facilityId)
        .get();

    equipment = snapshot.docs.map((d) => d.data()).toList();

    loading = false;
    notifyListeners();
  }


  // STREAM EQUIPMENT CHANGES IN REAL TIME

  Stream<List<Map<String, dynamic>>> streamEquipment(String facilityId) {
    return _db
        .collection("equipment")
        .where("facilityId", isEqualTo: facilityId)
        .snapshots()
        .map((snapshot) =>
        snapshot.docs.map((d) => d.data()).toList());
  }


  // UPDATE EQUIPMENT STOCK AFTER RENTAL

  Future<String> reduceEquipmentStock(
      String itemId,
      int qty,
      ) async {
    try {
      final doc = _db.collection("equipment").doc(itemId);
      final snap = await doc.get();

      if (!snap.exists) {
        return "Item not found";
      }

      final data = snap.data() as Map<String, dynamic>;
      final available = data["availableQty"];

      if (available < qty) {
        return "Not enough stock available";
      }

      await doc.update({
        "availableQty": available - qty,
      });

      return "success";
    } catch (e) {
      return e.toString();
    }
  }


  // RESTORE STOCK (optional — when booking is cancelled)

  Future<void> restoreEquipmentStock(
      String itemId,
      int qty,
      ) async {
    final doc = _db.collection("equipment").doc(itemId);
    final snap = await doc.get();

    if (!snap.exists) return;

    final data = snap.data() as Map<String, dynamic>;
    final available = data["availableQty"];

    await doc.update({
      "availableQty": available + qty,
    });
  }
}