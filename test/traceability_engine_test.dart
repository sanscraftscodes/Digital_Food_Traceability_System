import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tracechain/services/traceability_engine.dart';
import 'package:tracechain/services/demo_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Traceability Engine Tests', () {
    test('Demo dataset loads correctly with graph relationships', () async {
      final engine = TraceabilityEngine();
      await DemoDataService.loadDemoScenario(engine);

      expect(engine.batches.length, equals(4));
      expect(engine.checkpoints.length, equals(8));
      expect(engine.relationships.length, equals(4));
      expect(engine.alerts.length, equals(1));
      expect(engine.recalls.isEmpty, isTrue);

      final b1 = engine.getBatchById('TC-2026-0001');
      expect(b1, isNotNull);
      expect(b1!.origin, equals('Kopargaon Farm'));

      final b4 = engine.getBatchById('TC-2026-0004');
      expect(b4, isNotNull);
      expect(b4!.product, equals('Tomato Puree'));
    });

    test('Batch creation requires non-empty product name', () async {
      final engine = TraceabilityEngine();

      expect(
        () => engine.createBatch(
          product: '   ', // Empty
          quantity: 100.0,
          unit: 'kg',
          origin: 'Farm A',
          productionDate: DateTime.now(),
          expiryDate: DateTime.now().add(const Duration(days: 10)),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Split automatically inherits parent product and unit', () async {
      final engine = TraceabilityEngine();
      final parent = await engine.createBatch(
        customId: 'TC-TEST-APPLES',
        product: 'Organic Apples',
        quantity: 500.0,
        unit: 'kg',
        origin: 'Valley Orchard',
        productionDate: DateTime.now(),
        expiryDate: DateTime.now().add(const Duration(days: 14)),
      );

      final children = await engine.splitBatch(
        parentBatchId: parent.id,
        childConfigs: [
          {'quantity': 200.0},
          {'quantity': 250.0},
        ],
        location: 'Packing Unit',
      );

      expect(children.length, equals(2));
      expect(children[0].product, equals('Organic Apples'));
      expect(children[0].unit, equals('kg'));
      expect(children[1].product, equals('Organic Apples'));
      expect(children[1].unit, equals('kg'));
    });

    test('Forward trace traverses complete downstream chain', () async {
      final engine = TraceabilityEngine();
      await DemoDataService.loadDemoScenario(engine);

      final trace = engine.forwardTrace('TC-2026-0001');
      expect(trace.startBatch.id, equals('TC-2026-0001'));
      expect(trace.descendantBatches.length, equals(3)); // TC-0002, TC-0003, TC-0004

      final descendantIds = trace.descendantBatches.map((b) => b.id).toList();
      expect(descendantIds, containsAll(['TC-2026-0002', 'TC-2026-0003', 'TC-2026-0004']));
    });

    test('Backward trace identifies farm of origin', () async {
      final engine = TraceabilityEngine();
      await DemoDataService.loadDemoScenario(engine);

      final trace = engine.backwardTrace('TC-2026-0004');
      expect(trace.targetBatch.id, equals('TC-2026-0004'));
      expect(trace.originFarm, contains('Kopargaon Farm'));
      expect(trace.ancestorBatches.length, equals(3));
    });

    test('Split reconciliation blocks over-allocation', () async {
      final engine = TraceabilityEngine();
      await engine.createBatch(
        customId: 'TC-TEST-001',
        product: 'Apples',
        quantity: 100.0,
        unit: 'kg',
        origin: 'Valley Orchard',
        productionDate: DateTime.now(),
        expiryDate: DateTime.now().add(const Duration(days: 10)),
      );

      expect(
        () => engine.splitBatch(
          parentBatchId: 'TC-TEST-001',
          childConfigs: [
            {'quantity': 70.0},
            {'quantity': 40.0}, // Total 110kg > 100kg!
          ],
          location: 'Packing Shed',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Recall propagation marks all descendant batches and affects QR verification', () async {
      final engine = TraceabilityEngine();
      await DemoDataService.loadDemoScenario(engine);

      final verifyBefore = engine.verifyQR('TC-2026-0004');
      expect(verifyBefore.status, equals('VERIFIED'));

      final recall = await engine.createRecall(
        sourceBatchId: 'TC-2026-0001',
        reason: 'Pesticide residue detected in farm soil sample',
        severity: 'HIGH',
      );

      expect(recall.affectedBatchIds, containsAll(['TC-2026-0001', 'TC-2026-0002', 'TC-2026-0003', 'TC-2026-0004']));

      final b4After = engine.getBatchById('TC-2026-0004');
      expect(b4After!.status, equals('RECALLED'));

      final verifyAfter = engine.verifyQR('TC-2026-0004');
      expect(verifyAfter.status, equals('RECALLED'));
      expect(verifyAfter.message, contains('RECALLED'));
    });
  });
}
