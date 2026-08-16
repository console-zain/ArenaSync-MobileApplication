import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/matchmaking_provider.dart';

class MatchmakingBoardScreen extends StatelessWidget {
  const MatchmakingBoardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Matchmaking"),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: Provider.of<MatchmakingProvider>(
          context,
          listen: false,
        ).streamOpenMatches(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final matches = snapshot.data ?? [];

          if (matches.isEmpty) {
            return const Center(
              child: Text(
                "No open matches available",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final match = matches[index];
              final joined = (match["playersJoined"] as List?)?.length ?? 0;
              final needed = match["playersNeeded"];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        match["facilityName"] ?? "Facility",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),

                      Text("Sport: ${match["sport"]}"),
                      Text("Date: ${match["date"]}"),
                      Text("Time: ${match["timeSlot"]}"),

                      const SizedBox(height: 10),

                      Text(
                        "Players: $joined / $needed",
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final result =
                            await Provider.of<MatchmakingProvider>(
                              context,
                              listen: false,
                            ).joinMatch(match);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  result == "success"
                                      ? "Joined match successfully"
                                      : result,
                                ),
                              ),
                            );
                          },
                          child: const Text("Join Match"),
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}