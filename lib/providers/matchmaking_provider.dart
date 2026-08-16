import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MatchmakingProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ---------------------------------------------------------------------------
  // STREAM OPEN MATCHES
  // ---------------------------------------------------------------------------
  Stream<List<Map<String, dynamic>>> streamOpenMatches() {
    return _db
        .collection("matchmaking")
        .where("status", isEqualTo: "open")
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data["matchId"] = doc.id;
        return data;
      }).toList();
    });
  }

  // ---------------------------------------------------------------------------
  // JOIN MATCH
  // ---------------------------------------------------------------------------
  Future<String> joinMatch(Map<String, dynamic> match) async {
    try {
      final user = _auth.currentUser!;
      final matchRef =
      _db.collection("matchmaking").doc(match["matchId"]);

      final List joined =
      List.from(match["playersJoined"] ?? []);
      final int needed = match["playersNeeded"];

      // Prevent duplicates
      if (joined.contains(user.uid)) {
        return "You have already joined this match";
      }

      joined.add(user.uid);

      // Check if match is full
      final bool isFull = joined.length >= needed;

      await matchRef.update({
        "playersJoined": joined,
        "status": isFull ? "full" : "open",
      });

      return "success";
    } catch (e) {
      return e.toString();
    }
  }
  Future<void> createMatch({
    required String facilityId,
    required String facilityName,
    required String sport,
    required String date,
    required String timeSlot,
    required int playersNeeded,
  }) async {
    final user = _auth.currentUser!;

    await _db.collection("matchmaking").add({
      "facilityId": facilityId,
      "facilityName": facilityName,
      "sport": sport,
      "date": date,
      "timeSlot": timeSlot,
      "createdBy": user.uid,
      "playersNeeded": playersNeeded,
      "playersJoined": [user.uid],
      "status": "open",
      "createdAt": FieldValue.serverTimestamp(),
    });
  }
  }