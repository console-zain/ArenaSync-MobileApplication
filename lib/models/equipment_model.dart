class EquipmentModel {
  final String itemId;
  final String facilityId;
  final String name;
  final int totalQty;
  final int availableQty;

  EquipmentModel({
    required this.itemId,
    required this.facilityId,
    required this.name,
    required this.totalQty,
    required this.availableQty,
  });

  // Convert Firestore map → EquipmentModel
  factory EquipmentModel.fromMap(Map<String, dynamic> data) {
    return EquipmentModel(
      itemId: data["itemId"] ?? "",
      facilityId: data["facilityId"] ?? "",
      name: data["name"] ?? "",
      totalQty: data["totalQty"] ?? 0,
      availableQty: data["availableQty"] ?? 0,
    );
  }

  // Convert model → Firestore map
  Map<String, dynamic> toMap() {
    return {
      "itemId": itemId,
      "facilityId": facilityId,
      "name": name,
      "totalQty": totalQty,
      "availableQty": availableQty,
    };
  }
}