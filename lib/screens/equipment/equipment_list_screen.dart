import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/facility_model.dart';

class EquipmentListScreen extends StatefulWidget {
  @override
  State<EquipmentListScreen> createState() => _EquipmentListScreenState();
}

class _EquipmentListScreenState extends State<EquipmentListScreen> {
  late FacilityModel facility;

  Map<String, bool> selectedItems = {};
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    facility = ModalRoute.of(context)!.settings.arguments as FacilityModel;

    return Scaffold(
      appBar: AppBar(
        title: Text("Equipment Rental"),
        elevation: 1,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("equipment")
            .where("facilityId", isEqualTo: facility.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(
              child: Text(
                "No equipment available",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final id = data["itemId"];
              final name = data["name"];
              final totalQty = data["totalQty"];
              final availableQty = data["availableQty"];

              selectedItems.putIfAbsent(id, () => false);

              return _buildEquipmentTile(
                id: id,
                name: name,
                availableQty: availableQty,
                totalQty: totalQty,
              );
            },
          );
        },
      ),

      bottomNavigationBar: _buildProceedButton(),
    );
  }


  // SINGLE EQUIPMENT TILE

  Widget _buildEquipmentTile({
    required String id,
    required String name,
    required int availableQty,
    required int totalQty,
  }) {
    final isSelected = selectedItems[id] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(Icons.sports_tennis, size: 32, color: Colors.blueAccent),
        title: Text(
          name,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          "Available: $availableQty / $totalQty",
          style: TextStyle(
            color: availableQty > 0 ? Colors.green : Colors.red,
          ),
        ),
        trailing: Checkbox(
          value: isSelected,
          onChanged: availableQty > 0
              ? (bool? value) {
            setState(() {
              selectedItems[id] = value ?? false;
            });
          }
              : null,
        ),
      ),
    );
  }


  // PROCEED BUTTON

  Widget _buildProceedButton() {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 70,
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: _loading
              ? null
              : () {
            final selected = selectedItems.entries
                .where((e) => e.value == true)
                .map((e) => e.key)
                .toList();

            Navigator.pop(context, selected);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
          ),
          child: Text(
            _loading ? "Processing..." : "Done",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}