class Batch {
  final String id;
  final String product;
  final double quantity;
  final String unit;
  final String status; // ACTIVE, RECALLED, SPLIT, PROCESSED, EXPIRED
  final String origin;
  final DateTime createdAt;
  final DateTime productionDate;
  final DateTime expiryDate;
  final String qrId;
  final String currentLocation;
  final String currentOwnerOrg;

  Batch({
    required this.id,
    required this.product,
    required this.quantity,
    required this.unit,
    required this.status,
    required this.origin,
    required this.createdAt,
    required this.productionDate,
    required this.expiryDate,
    required this.qrId,
    required this.currentLocation,
    required this.currentOwnerOrg,
  });

  Batch copyWith({
    String? id,
    String? product,
    double? quantity,
    String? unit,
    String? status,
    String? origin,
    DateTime? createdAt,
    DateTime? productionDate,
    DateTime? expiryDate,
    String? qrId,
    String? currentLocation,
    String? currentOwnerOrg,
  }) {
    return Batch(
      id: id ?? this.id,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      origin: origin ?? this.origin,
      createdAt: createdAt ?? this.createdAt,
      productionDate: productionDate ?? this.productionDate,
      expiryDate: expiryDate ?? this.expiryDate,
      qrId: qrId ?? this.qrId,
      currentLocation: currentLocation ?? this.currentLocation,
      currentOwnerOrg: currentOwnerOrg ?? this.currentOwnerOrg,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product': product,
      'quantity': quantity,
      'unit': unit,
      'status': status,
      'origin': origin,
      'createdAt': createdAt.toIso8601String(),
      'productionDate': productionDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'qrId': qrId,
      'currentLocation': currentLocation,
      'currentOwnerOrg': currentOwnerOrg,
    };
  }

  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      id: json['id'] as String,
      product: json['product'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      unit: json['unit'] as String,
      status: json['status'] as String,
      origin: json['origin'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      productionDate: DateTime.parse(json['productionDate'] as String),
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      qrId: json['qrId'] as String,
      currentLocation: json['currentLocation'] as String,
      currentOwnerOrg: json['currentOwnerOrg'] as String? ?? json['origin'] as String,
    );
  }
}
