class Checkpoint {
  final String id;
  final String batchId;
  final String type; // PRODUCTION, PROCESSING, QUALITY_CHECK, SHIPMENT, RECEIVING, RETAIL
  final String location;
  final double quantity;
  final double? temperature;
  final double? humidity;
  final DateTime timestamp;
  final String notes;
  final bool isExcursion;
  final String operatorName;
  final String operatorRole;
  final String organization;

  Checkpoint({
    required this.id,
    required this.batchId,
    required this.type,
    required this.location,
    required this.quantity,
    this.temperature,
    this.humidity,
    required this.timestamp,
    required this.notes,
    this.isExcursion = false,
    this.operatorName = 'System Operator',
    this.operatorRole = 'Operator',
    this.organization = 'TraceChain',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'batchId': batchId,
      'type': type,
      'location': location,
      'quantity': quantity,
      'temperature': temperature,
      'humidity': humidity,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
      'isExcursion': isExcursion,
      'operatorName': operatorName,
      'operatorRole': operatorRole,
      'organization': organization,
    };
  }

  factory Checkpoint.fromJson(Map<String, dynamic> json) {
    return Checkpoint(
      id: json['id'] as String,
      batchId: json['batchId'] as String,
      type: json['type'] as String,
      location: json['location'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      temperature: json['temperature'] != null ? (json['temperature'] as num).toDouble() : null,
      humidity: json['humidity'] != null ? (json['humidity'] as num).toDouble() : null,
      timestamp: DateTime.parse(json['timestamp'] as String),
      notes: json['notes'] as String? ?? '',
      isExcursion: json['isExcursion'] as bool? ?? false,
      operatorName: json['operatorName'] as String? ?? 'System Operator',
      operatorRole: json['operatorRole'] as String? ?? 'Operator',
      organization: json['organization'] as String? ?? 'TraceChain',
    );
  }
}
