class BatchRelationship {
  final String id;
  final String parentBatchId;
  final String childBatchId;
  final String type; // SPLIT, MERGE, TRANSFORMATION
  final double quantity;
  final DateTime timestamp;
  final String operatorName;
  final String operatorRole;
  final String organization;

  BatchRelationship({
    required this.id,
    required this.parentBatchId,
    required this.childBatchId,
    required this.type,
    required this.quantity,
    required this.timestamp,
    this.operatorName = 'System Operator',
    this.operatorRole = 'Operator',
    this.organization = 'TraceChain',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parentBatchId': parentBatchId,
      'childBatchId': childBatchId,
      'type': type,
      'quantity': quantity,
      'timestamp': timestamp.toIso8601String(),
      'operatorName': operatorName,
      'operatorRole': operatorRole,
      'organization': organization,
    };
  }

  factory BatchRelationship.fromJson(Map<String, dynamic> json) {
    return BatchRelationship(
      id: json['id'] as String,
      parentBatchId: json['parentBatchId'] as String,
      childBatchId: json['childBatchId'] as String,
      type: json['type'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      operatorName: json['operatorName'] as String? ?? 'System Operator',
      operatorRole: json['operatorRole'] as String? ?? 'Operator',
      organization: json['organization'] as String? ?? 'TraceChain',
    );
  }
}
