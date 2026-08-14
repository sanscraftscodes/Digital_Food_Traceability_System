import 'dart:collection';
import 'package:flutter/foundation.dart';
import '../models/batch.dart';
import '../models/checkpoint.dart';
import '../models/relationship.dart';
import '../models/safety_alert.dart';
import '../models/recall.dart';
import 'local_storage.dart';
import 'auth_service.dart';

class ForwardTraceResult {
  final Batch startBatch;
  final List<Batch> descendantBatches;
  final List<Checkpoint> descendantCheckpoints;
  final List<String> affectedLocations;

  ForwardTraceResult({
    required this.startBatch,
    required this.descendantBatches,
    required this.descendantCheckpoints,
    required this.affectedLocations,
  });
}

class BackwardTraceResult {
  final Batch targetBatch;
  final List<Batch> ancestorBatches;
  final String originFarm;
  final List<Checkpoint> originCheckpoints;

  BackwardTraceResult({
    required this.targetBatch,
    required this.ancestorBatches,
    required this.originFarm,
    required this.originCheckpoints,
  });
}

class QRVerificationResult {
  final String status; // VERIFIED, RECALLED, NOT_FOUND
  final Batch? batch;
  final List<Checkpoint> checkpoints;
  final int totalTransformations;
  final RecallEvent? recallInfo;
  final String message;

  QRVerificationResult({
    required this.status,
    this.batch,
    this.checkpoints = const [],
    this.totalTransformations = 0,
    this.recallInfo,
    required this.message,
  });
}

class TraceabilityEngine extends ChangeNotifier {
  final List<Batch> _batches = [];
  final List<Checkpoint> _checkpoints = [];
  final List<BatchRelationship> _relationships = [];
  final List<SafetyAlert> _alerts = [];
  final List<RecallEvent> _recalls = [];

  List<Batch> get batches => List.unmodifiable(_batches);
  List<Checkpoint> get checkpoints => List.unmodifiable(_checkpoints);
  List<BatchRelationship> get relationships => List.unmodifiable(_relationships);
  List<SafetyAlert> get alerts => List.unmodifiable(_alerts);
  List<RecallEvent> get recalls => List.unmodifiable(_recalls);

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    final state = await LocalStorageService.loadState();
    if (state != null) {
      _batches.clear();
      _batches.addAll(state['batches'] as List<Batch>);
      _checkpoints.clear();
      _checkpoints.addAll(state['checkpoints'] as List<Checkpoint>);
      _relationships.clear();
      _relationships.addAll(state['relationships'] as List<BatchRelationship>);
      _alerts.clear();
      _alerts.addAll(state['alerts'] as List<SafetyAlert>);
      _recalls.clear();
      _recalls.addAll(state['recalls'] as List<RecallEvent>);
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await LocalStorageService.saveState(
      batches: _batches,
      checkpoints: _checkpoints,
      relationships: _relationships,
      safetyAlerts: _alerts,
      recalls: _recalls,
    );
    notifyListeners();
  }

  String _generateBatchId() {
    final nextNum = _batches.length + 1;
    final formatted = nextNum.toString().padLeft(4, '0');
    return 'TC-2026-$formatted';
  }

  String generatePublicQrPayload(Batch b) {
    // Encodes public verification info readable by Google Lens and standard cameras
    final uri = Uri.encodeComponent(b.origin);
    return 'https://tracechain.app/verify?id=${b.id}&product=${Uri.encodeComponent(b.product)}&qty=${b.quantity}${b.unit}&origin=$uri&status=${b.status}';
  }

  Batch? getBatchById(String id) {
    try {
      final clean = _extractBatchId(id);
      return _batches.firstWhere((b) => b.id.trim().toUpperCase() == clean.trim().toUpperCase());
    } catch (_) {
      return null;
    }
  }

  String _extractBatchId(String rawInput) {
    String clean = rawInput.trim();
    if (clean.contains('id=')) {
      final uri = Uri.parse(clean);
      final idParam = uri.queryParameters['id'];
      if (idParam != null) return idParam;
    }
    if (clean.startsWith('tracechain://batch/')) {
      return clean.replaceFirst('tracechain://batch/', '');
    }
    if (clean.contains('TC-2026-')) {
      final match = RegExp(r'TC-\d{4}-\d{4}').firstMatch(clean);
      if (match != null) return match.group(0)!;
    }
    return clean;
  }

  List<Checkpoint> getCheckpointsForBatch(String batchId) {
    final cleanId = _extractBatchId(batchId);
    return _checkpoints.where((c) => c.batchId.toUpperCase() == cleanId.toUpperCase()).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  // 1. Create Batch (Mandatory Product Name)
  Future<Batch> createBatch({
    String? customId,
    required String product,
    required double quantity,
    required String unit,
    required String origin,
    required DateTime productionDate,
    required DateTime expiryDate,
    UserAccount? operator,
  }) async {
    final trimmedProduct = product.trim();
    if (trimmedProduct.isEmpty) {
      throw ArgumentError('Please enter the product name.');
    }

    final id = customId ?? _generateBatchId();
    final user = operator ?? AuthService.demoUsers.first;

    final batch = Batch(
      id: id,
      product: trimmedProduct,
      quantity: quantity,
      unit: unit,
      status: 'ACTIVE',
      origin: origin,
      createdAt: DateTime.now(),
      productionDate: productionDate,
      expiryDate: expiryDate,
      qrId: id,
      currentLocation: origin,
      currentOwnerOrg: user.organization,
    );

    _batches.add(batch);

    // Initial production checkpoint with audit trail
    final initialCheckpoint = Checkpoint(
      id: 'EVT-${DateTime.now().millisecondsSinceEpoch}',
      batchId: id,
      type: 'PRODUCTION',
      location: origin,
      quantity: quantity,
      timestamp: DateTime.now(),
      notes: 'Initial harvest/production registered for $trimmedProduct.',
      operatorName: user.name,
      operatorRole: user.role,
      organization: user.organization,
    );
    _checkpoints.add(initialCheckpoint);

    await _persist();
    return batch;
  }

  // 2. Record Checkpoint
  Future<Checkpoint> recordCheckpoint({
    required String batchId,
    required String type,
    required String location,
    required double quantity,
    double? temperature,
    double? humidity,
    required String notes,
    UserAccount? operator,
  }) async {
    final cleanId = _extractBatchId(batchId);
    final batchIndex = _batches.indexWhere((b) => b.id == cleanId);
    if (batchIndex == -1) {
      throw Exception('Batch $cleanId not found.');
    }

    final user = operator ?? AuthService.demoUsers.first;

    bool isExcursion = false;
    // Food safety check (Produce range 2.0°C - 8.0°C)
    if (temperature != null && (temperature < 2.0 || temperature > 8.0)) {
      isExcursion = true;
    }

    final checkpoint = Checkpoint(
      id: 'EVT-${DateTime.now().millisecondsSinceEpoch}',
      batchId: cleanId,
      type: type,
      location: location,
      quantity: quantity,
      temperature: temperature,
      humidity: humidity,
      timestamp: DateTime.now(),
      notes: notes,
      isExcursion: isExcursion,
      operatorName: user.name,
      operatorRole: user.role,
      organization: user.organization,
    );

    _checkpoints.add(checkpoint);

    // Update batch current location & current custodian organization
    _batches[batchIndex] = _batches[batchIndex].copyWith(
      currentLocation: location,
      currentOwnerOrg: user.organization,
    );

    if (isExcursion) {
      final alert = SafetyAlert(
        id: 'ALERT-${DateTime.now().millisecondsSinceEpoch}',
        batchId: cleanId,
        type: 'TEMPERATURE_EXCURSION',
        severity: 'HIGH',
        status: 'OPEN',
        message: 'Temperature excursion detected: $temperature°C at $location (Safe range: 2.0°C - 8.0°C).',
        timestamp: DateTime.now(),
      );
      _alerts.add(alert);
    }

    await _persist();
    return checkpoint;
  }

  // 3. Divide Batch (Split)
  Future<List<Batch>> splitBatch({
    required String parentBatchId,
    required List<Map<String, dynamic>> childConfigs, // [{ 'quantity': double }]
    required String location,
    UserAccount? operator,
  }) async {
    final cleanParentId = _extractBatchId(parentBatchId);
    final parent = getBatchById(cleanParentId);
    if (parent == null) throw Exception('Parent batch $cleanParentId not found.');

    final user = operator ?? AuthService.demoUsers.first;

    double totalChildQty = 0;
    for (var cfg in childConfigs) {
      totalChildQty += (cfg['quantity'] as num).toDouble();
    }

    if (totalChildQty > parent.quantity) {
      throw ArgumentError(
        'Reconciliation Failed: Total divided child quantity ($totalChildQty ${parent.unit}) exceeds current available parent quantity (${parent.quantity} ${parent.unit}).',
      );
    }

    final remainingQty = parent.quantity - totalChildQty;
    final parentIndex = _batches.indexWhere((b) => b.id == cleanParentId);

    // Update parent batch status & remaining available quantity
    _batches[parentIndex] = parent.copyWith(
      quantity: remainingQty,
      status: remainingQty == 0 ? 'SPLIT' : 'ACTIVE',
      currentLocation: location,
    );

    List<Batch> newChildren = [];
    final isParentRecalled = parent.status == 'RECALLED';

    for (var cfg in childConfigs) {
      final childId = _generateBatchId();
      // Child automatically inherits parent's product name & unit!
      final childBatch = Batch(
        id: childId,
        product: parent.product,
        quantity: (cfg['quantity'] as num).toDouble(),
        unit: parent.unit,
        status: isParentRecalled ? 'RECALLED' : 'ACTIVE',
        origin: parent.origin,
        createdAt: DateTime.now(),
        productionDate: parent.productionDate,
        expiryDate: parent.expiryDate,
        qrId: childId,
        currentLocation: location,
        currentOwnerOrg: user.organization,
      );

      _batches.add(childBatch);
      newChildren.add(childBatch);

      // Create relationship link with audit operator info
      final rel = BatchRelationship(
        id: 'REL-${DateTime.now().millisecondsSinceEpoch}-${newChildren.length}',
        parentBatchId: cleanParentId,
        childBatchId: childId,
        type: 'SPLIT',
        quantity: childBatch.quantity,
        timestamp: DateTime.now(),
        operatorName: user.name,
        operatorRole: user.role,
        organization: user.organization,
      );
      _relationships.add(rel);

      // Checkpoint for child
      _checkpoints.add(Checkpoint(
        id: 'EVT-${DateTime.now().millisecondsSinceEpoch}-${newChildren.length}',
        batchId: childId,
        type: 'PROCESSING',
        location: location,
        quantity: childBatch.quantity,
        timestamp: DateTime.now(),
        notes: 'Divided from parent batch $cleanParentId (${childBatch.quantity} ${childBatch.unit} ${parent.product}).',
        operatorName: user.name,
        operatorRole: user.role,
        organization: user.organization,
      ));
    }

    // Checkpoint for parent split event
    _checkpoints.add(Checkpoint(
      id: 'EVT-SPLIT-${DateTime.now().millisecondsSinceEpoch}',
      batchId: cleanParentId,
      type: 'PROCESSING',
      location: location,
      quantity: parent.quantity,
      timestamp: DateTime.now(),
      notes: 'Divided operation into ${newChildren.length} child batches (Allocated: $totalChildQty ${parent.unit}, Remaining: $remainingQty ${parent.unit}).',
      operatorName: user.name,
      operatorRole: user.role,
      organization: user.organization,
    ));

    await _persist();
    return newChildren;
  }

  // 4. Combine Batches (Merge)
  Future<Batch> mergeBatches({
    required List<String> parentBatchIds,
    required String newProductName,
    required double processingLoss,
    required double outputQuantity,
    required String location,
    required String unit,
    UserAccount? operator,
  }) async {
    if (parentBatchIds.isEmpty) throw Exception('Must specify at least one parent batch.');

    final user = operator ?? AuthService.demoUsers.first;

    double totalInputQty = 0;
    bool isAnyParentRecalled = false;

    List<Batch> parentBatches = [];
    Set<String> inputProducts = {};

    for (var pId in parentBatchIds) {
      final cleanId = _extractBatchId(pId);
      final p = getBatchById(cleanId);
      if (p == null) throw Exception('Parent batch $cleanId not found.');
      totalInputQty += p.quantity; // Uses current available quantity
      inputProducts.add(p.product);
      if (p.status == 'RECALLED') isAnyParentRecalled = true;
      parentBatches.add(p);
    }

    final trimmedProductName = newProductName.trim();
    if (trimmedProductName.isEmpty) {
      throw ArgumentError('Please enter output product name.');
    }

    if (outputQuantity > (totalInputQty - processingLoss + 0.001)) {
      throw ArgumentError(
        'Reconciliation Failed: Output quantity ($outputQuantity $unit) exceeds net input after processing loss (${totalInputQty - processingLoss} $unit).',
      );
    }

    final newBatchId = _generateBatchId();
    final firstParent = parentBatches.first;

    final mergedBatch = Batch(
      id: newBatchId,
      product: trimmedProductName,
      quantity: outputQuantity,
      unit: unit,
      status: isAnyParentRecalled ? 'RECALLED' : 'ACTIVE',
      origin: parentBatches.map((p) => p.origin).toSet().join(', '),
      createdAt: DateTime.now(),
      productionDate: firstParent.productionDate,
      expiryDate: firstParent.expiryDate,
      qrId: newBatchId,
      currentLocation: location,
      currentOwnerOrg: user.organization,
    );

    _batches.add(mergedBatch);

    // Mark parents as PROCESSED & link relationships
    for (var p in parentBatches) {
      final pIdx = _batches.indexWhere((b) => b.id == p.id);
      _batches[pIdx] = _batches[pIdx].copyWith(
        quantity: 0.0,
        status: 'PROCESSED',
        currentLocation: location,
        currentOwnerOrg: user.organization,
      );

      _relationships.add(BatchRelationship(
        id: 'REL-MERGE-${DateTime.now().millisecondsSinceEpoch}-${p.id}',
        parentBatchId: p.id,
        childBatchId: newBatchId,
        type: 'MERGE',
        quantity: p.quantity,
        timestamp: DateTime.now(),
        operatorName: user.name,
        operatorRole: user.role,
        organization: user.organization,
      ));
    }

    // Checkpoint for merged batch
    _checkpoints.add(Checkpoint(
      id: 'EVT-MERGE-${DateTime.now().millisecondsSinceEpoch}',
      batchId: newBatchId,
      type: 'PROCESSING',
      location: location,
      quantity: outputQuantity,
      timestamp: DateTime.now(),
      notes: 'Combined/Transformed from ${parentBatchIds.join(', ')} into $trimmedProductName (Input: $totalInputQty $unit, Loss: $processingLoss $unit, Output: $outputQuantity $unit).',
      operatorName: user.name,
      operatorRole: user.role,
      organization: user.organization,
    ));

    await _persist();
    return mergedBatch;
  }

  // 5. Lookups & Graph Traversal
  List<Batch> getParents(String batchId) {
    final cleanId = _extractBatchId(batchId);
    final parentIds = _relationships
        .where((r) => r.childBatchId.toUpperCase() == cleanId.toUpperCase())
        .map((r) => r.parentBatchId)
        .toList();
    return _batches.where((b) => parentIds.contains(b.id)).toList();
  }

  List<Batch> getChildren(String batchId) {
    final cleanId = _extractBatchId(batchId);
    final childIds = _relationships
        .where((r) => r.parentBatchId.toUpperCase() == cleanId.toUpperCase())
        .map((r) => r.childBatchId)
        .toList();
    return _batches.where((b) => childIds.contains(b.id)).toList();
  }

  ForwardTraceResult forwardTrace(String batchId) {
    final cleanId = _extractBatchId(batchId);
    final start = getBatchById(cleanId);
    if (start == null) throw Exception('Batch $cleanId not found');

    Set<String> visitedBatchIds = {};
    Queue<String> queue = Queue();
    queue.add(cleanId);

    List<Batch> descendantBatches = [];
    Set<String> locations = {};

    while (queue.isNotEmpty) {
      final currentId = queue.removeFirst();
      if (visitedBatchIds.contains(currentId)) continue;
      visitedBatchIds.add(currentId);

      final currentBatch = getBatchById(currentId);
      if (currentBatch != null) {
        if (currentId != cleanId) descendantBatches.add(currentBatch);
        locations.add(currentBatch.currentLocation);
      }

      final children = _relationships
          .where((r) => r.parentBatchId.toUpperCase() == currentId.toUpperCase())
          .map((r) => r.childBatchId);

      for (var cId in children) {
        if (!visitedBatchIds.contains(cId)) {
          queue.add(cId);
        }
      }
    }

    final descendantCheckpoints = _checkpoints
        .where((c) => visitedBatchIds.contains(c.batchId))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    for (var chk in descendantCheckpoints) {
      locations.add(chk.location);
    }

    return ForwardTraceResult(
      startBatch: start,
      descendantBatches: descendantBatches,
      descendantCheckpoints: descendantCheckpoints,
      affectedLocations: locations.toList(),
    );
  }

  BackwardTraceResult backwardTrace(String batchId) {
    final cleanId = _extractBatchId(batchId);
    final target = getBatchById(cleanId);
    if (target == null) throw Exception('Batch $cleanId not found');

    Set<String> visitedBatchIds = {};
    Queue<String> queue = Queue();
    queue.add(cleanId);

    List<Batch> ancestorBatches = [];

    while (queue.isNotEmpty) {
      final currentId = queue.removeFirst();
      if (visitedBatchIds.contains(currentId)) continue;
      visitedBatchIds.add(currentId);

      final currentBatch = getBatchById(currentId);
      if (currentBatch != null && currentId != cleanId) {
        ancestorBatches.add(currentBatch);
      }

      final parents = _relationships
          .where((r) => r.childBatchId.toUpperCase() == currentId.toUpperCase())
          .map((r) => r.parentBatchId);

      for (var pId in parents) {
        if (!visitedBatchIds.contains(pId)) {
          queue.add(pId);
        }
      }
    }

    final origin = target.origin;
    final originCheckpoints = _checkpoints
        .where((c) => visitedBatchIds.contains(c.batchId) && c.type == 'PRODUCTION')
        .toList();

    return BackwardTraceResult(
      targetBatch: target,
      ancestorBatches: ancestorBatches,
      originFarm: origin,
      originCheckpoints: originCheckpoints,
    );
  }

  // 6. Recall Engine
  Future<RecallEvent> createRecall({
    required String sourceBatchId,
    required String reason,
    required String severity,
  }) async {
    final cleanId = _extractBatchId(sourceBatchId);
    final sourceBatch = getBatchById(cleanId);
    if (sourceBatch == null) throw Exception('Source batch $cleanId not found.');

    final trace = forwardTrace(cleanId);
    final affectedBatches = [sourceBatch, ...trace.descendantBatches];
    final affectedBatchIds = affectedBatches.map((b) => b.id).toList();

    for (var b in affectedBatches) {
      final idx = _batches.indexWhere((item) => item.id == b.id);
      if (idx != -1) {
        _batches[idx] = _batches[idx].copyWith(status: 'RECALLED');
      }
    }

    final recall = RecallEvent(
      id: 'RECALL-${DateTime.now().millisecondsSinceEpoch}',
      sourceBatchId: cleanId,
      reason: reason,
      severity: severity,
      status: 'ACTIVE',
      timestamp: DateTime.now(),
      affectedBatchIds: affectedBatchIds,
      affectedLocations: trace.affectedLocations,
    );

    _recalls.add(recall);

    _alerts.add(SafetyAlert(
      id: 'ALERT-RECALL-${DateTime.now().millisecondsSinceEpoch}',
      batchId: cleanId,
      type: 'RECALL_INITIATED',
      severity: 'CRITICAL',
      status: 'OPEN',
      message: 'Active Recall on $cleanId ($reason). Affected downstream: ${affectedBatchIds.length} batches across ${trace.affectedLocations.length} locations.',
      timestamp: DateTime.now(),
    ));

    await _persist();
    return recall;
  }

  // 7. QR Verification
  QRVerificationResult verifyQR(String qrData) {
    final cleanId = _extractBatchId(qrData);
    final batch = getBatchById(cleanId);

    if (batch == null) {
      return QRVerificationResult(
        status: 'NOT_FOUND',
        message: 'No matching food batch found for "$qrData".',
      );
    }

    final chks = getCheckpointsForBatch(batch.id);
    bool isRecalled = batch.status == 'RECALLED';

    if (isRecalled) {
      RecallEvent? matchingRecall;
      try {
        matchingRecall = _recalls.firstWhere((r) => r.affectedBatchIds.contains(batch.id));
      } catch (_) {
        matchingRecall = RecallEvent(
          id: 'RECALL-DEFAULT',
          sourceBatchId: batch.id,
          reason: 'Food safety alert initiated by regulator.',
          severity: 'HIGH',
          status: 'ACTIVE',
          timestamp: DateTime.now(),
          affectedBatchIds: [batch.id],
          affectedLocations: [batch.currentLocation],
        );
      }

      return QRVerificationResult(
        status: 'RECALLED',
        batch: batch,
        checkpoints: chks,
        totalTransformations: getParents(batch.id).length,
        recallInfo: matchingRecall,
        message: '🔴 RECALLED — DO NOT CONSUME! Reason: ${matchingRecall.reason}',
      );
    }

    return QRVerificationResult(
      status: 'VERIFIED',
      batch: batch,
      checkpoints: chks,
      totalTransformations: getParents(batch.id).length,
      message: '✓ VERIFIED SAFE — Supply chain history verified across ${chks.length} checkpoints.',
    );
  }

  Future<void> replaceState({
    required List<Batch> batches,
    required List<Checkpoint> checkpoints,
    required List<BatchRelationship> relationships,
    required List<SafetyAlert> alerts,
    required List<RecallEvent> recalls,
  }) async {
    _batches.clear();
    _batches.addAll(batches);
    _checkpoints.clear();
    _checkpoints.addAll(checkpoints);
    _relationships.clear();
    _relationships.addAll(relationships);
    _alerts.clear();
    _alerts.addAll(alerts);
    _recalls.clear();
    _recalls.addAll(recalls);
    await _persist();
  }
}
