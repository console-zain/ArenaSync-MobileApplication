import 'package:cloud_firestore/cloud_firestore.dart';

class MatchmakingModel {
  final String matchId;
  final String bookingId;
  final String sport;
  final int playersNeeded;
  final List<String> joinedPlayers;
  final DateTime? timestamp;

  MatchmakingModel({
    required this.matchId,
    required this.bookingId,
    required this.sport,
    required this.playersNeeded,
    required this.joinedPlayers,
    required this.timestamp,
  });


  // FROM FIRESTORE → MODEL

  factory MatchmakingModel.fromMap(Map<String, dynamic> data) {
    return MatchmakingModel(
      matchId: data["matchId"] ?? "",
      bookingId: data["bookingId"] ?? "",
      sport: data["sport"] ?? "",
      playersNeeded: data["playersNeeded"] ?? 0,
      joinedPlayers: List<String>.from(data["joinedPlayers"] ?? []),
      timestamp: data["timestamp"] != null
          ? (data["timestamp"] as Timestamp).toDate()
          : null,
    );
  }


  // MODEL → FIRESTORE

  Map<String, dynamic> toMap() {
    return {
      "matchId": matchId,
      "bookingId": bookingId,
      "sport": sport,
      "playersNeeded": playersNeeded,
      "joinedPlayers": joinedPlayers,
      "timestamp": timestamp,
    };
  }
}