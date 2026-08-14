import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/batch.dart';
import '../models/checkpoint.dart';
import '../models/relationship.dart';
import '../models/safety_alert.dart';
import '../models/recall.dart';

class LocalStorageService {
  static const String _batchesKey = 'tracechain_batches';
  static const String _checkpointsKey = 'tracechain_checkpoints';
  static const String _relationshipsKey = 'tracechain_relationships';
  static const String _alertsKey = 'tracechain_alerts';
  static const String _recallsKey = 'tracechain_recalls';

  static Future<void> saveState({
    required List<Batch> batches,
    required List<Checkpoint> checkpoints,
    required List<BatchRelationship> relationships,
    required List<SafetyAlert> safetyAlerts,
    required List<RecallEvent> recalls,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    await prefs.setString(_batchesKey, jsonEncode(batches.map((b) => b.toJson()).toList()));
    await prefs.setString(_checkpointsKey, jsonEncode(checkpoints.map((c) => c.toJson()).toList()));
    await prefs.setString(_relationshipsKey, jsonEncode(relationships.map((r) => r.toJson()).toList()));
    await prefs.setString(_alertsKey, jsonEncode(safetyAlerts.map((a) => a.toJson()).toList()));
    await prefs.setString(_recallsKey, jsonEncode(recalls.map((rc) => rc.toJson()).toList()));
  }

  static Future<Map<String, dynamic>?> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(_batchesKey)) return null;

    try {
      final batchesRaw = prefs.getString(_batchesKey);
      final checkpointsRaw = prefs.getString(_checkpointsKey);
      final relationshipsRaw = prefs.getString(_relationshipsKey);
      final alertsRaw = prefs.getString(_alertsKey);
      final recallsRaw = prefs.getString(_recallsKey);

      final batches = batchesRaw != null
          ? (jsonDecode(batchesRaw) as List).map((e) => Batch.fromJson(e)).toList()
          : <Batch>[];

      final checkpoints = checkpointsRaw != null
          ? (jsonDecode(checkpointsRaw) as List).map((e) => Checkpoint.fromJson(e)).toList()
          : <Checkpoint>[];

      final relationships = relationshipsRaw != null
          ? (jsonDecode(relationshipsRaw) as List).map((e) => BatchRelationship.fromJson(e)).toList()
          : <BatchRelationship>[];

      final alerts = alertsRaw != null
          ? (jsonDecode(alertsRaw) as List).map((e) => SafetyAlert.fromJson(e)).toList()
          : <SafetyAlert>[];

      final recalls = recallsRaw != null
          ? (jsonDecode(recallsRaw) as List).map((e) => RecallEvent.fromJson(e)).toList()
          : <RecallEvent>[];

      return {
        'batches': batches,
        'checkpoints': checkpoints,
        'relationships': relationships,
        'alerts': alerts,
        'recalls': recalls,
      };
    } catch (e) {
      return null;
    }
  }

  static Future<void> clearState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_batchesKey);
    await prefs.remove(_checkpointsKey);
    await prefs.remove(_relationshipsKey);
    await prefs.remove(_alertsKey);
    await prefs.remove(_recallsKey);
  }
}
