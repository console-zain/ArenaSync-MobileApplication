import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/facility_provider.dart';
import '../../widgets/facility_card.dart';
import '../matchmaking/matchmaking_board_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    Provider.of<FacilityProvider>(context, listen: false).loadFacilities();
  }

  @override
  Widget build(BuildContext context) {
    // Bottom navigation routing
    if (_navIndex == 1) return MatchmakingBoardScreen();
    if (_navIndex == 2) return ProfileScreen();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "ArenaSync",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 1,
      ),

      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(child: _buildFacilityList()),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        selectedItemColor: Colors.blueAccent,
        onTap: (i) => setState(() => _navIndex = i),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: "Matchmaking",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }

  // ---------------- SEARCH BAR ----------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          hintText: "Search facilities or sports",
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onChanged: (value) {
          setState(() => _searchQuery = value.trim());
        },
      ),
    );
  }

  // ---------------- FACILITY LIST ----------------
  Widget _buildFacilityList() {
    return Consumer<FacilityProvider>(
      builder: (context, provider, _) {
        // Loading state
        if (provider.loading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Search filtering
        final facilities = provider.facilities.where((facility) {
          final query = _searchQuery.toLowerCase();
          return facility.name.toLowerCase().contains(query) ||
              facility.location.toLowerCase().contains(query) ||
              facility.sports.join(" ").toLowerCase().contains(query);
        }).toList();

        // Empty state
        if (facilities.isEmpty) {
          return const Center(
            child: Text(
              "No facilities listed",
              style: TextStyle(fontSize: 16),
            ),
          );
        }

        // Facility cards
        return ListView.builder(
          itemCount: facilities.length,
          itemBuilder: (context, index) {
            final facility = facilities[index];

            return FacilityCard(
              facility: facility,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  "/facilityDetails",
                  arguments: facility,
                );
              },
            );
          },
        );
      },
    );
  }
}