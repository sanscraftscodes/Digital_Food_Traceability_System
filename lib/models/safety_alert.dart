class SafetyAlert {
  final String id;
  final String batchId;
  final String type; // TEMPERATURE_EXCURSION, QUANTITY_MISMATCH, EXPIRATION_WARNING
  final String severity; // LOW, MEDIUM, HIGH, CRITICAL
  final String status; // OPEN, RESOLVED, INVESTIGATING
  final String message;
  final DateTime timestamp;

  SafetyAlert({
    required this.id,
    required this.batchId,
    required this.type,
    required this.severity,
    required this.status,
    required this.message,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'batchId': batchId,
      'type': type,
      'severity': severity,
      'status': status,
      'message': message,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory SafetyAlert.fromJson(Map<String, dynamic> json) {
    return SafetyAlert(
      id: json['id'] as String,
      batchId: json['batchId'] as String,
      type: json['type'] as String,
      severity: json['severity'] as String,
      status: json['status'] as String,
      message: json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
