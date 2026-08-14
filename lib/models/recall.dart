class RecallEvent {
  final String id;
  final String sourceBatchId;
  final String reason;
  final String severity; // MEDIUM, HIGH, CRITICAL
  final String status; // ACTIVE, CONTAINED, CLOSED
  final DateTime timestamp;
  final List<String> affectedBatchIds;
  final List<String> affectedLocations;

  RecallEvent({
    required this.id,
    required this.sourceBatchId,
    required this.reason,
    required this.severity,
    required this.status,
    required this.timestamp,
    required this.affectedBatchIds,
    required this.affectedLocations,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sourceBatchId': sourceBatchId,
      'reason': reason,
      'severity': severity,
      'status': status,
      'timestamp': timestamp.toIso8601String(),
      'affectedBatchIds': affectedBatchIds,
      'affectedLocations': affectedLocations,
    };
  }

  factory RecallEvent.fromJson(Map<String, dynamic> json) {
    return RecallEvent(
      id: json['id'] as String,
      sourceBatchId: json['sourceBatchId'] as String,
      reason: json['reason'] as String,
      severity: json['severity'] as String,
      status: json['status'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      affectedBatchIds: List<String>.from(json['affectedBatchIds'] as List? ?? []),
      affectedLocations: List<String>.from(json['affectedLocations'] as List? ?? []),
    );
  }
}
