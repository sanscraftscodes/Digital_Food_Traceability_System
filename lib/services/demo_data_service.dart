import '../models/batch.dart';
import '../models/checkpoint.dart';
import '../models/relationship.dart';
import '../models/safety_alert.dart';
import '../models/recall.dart';
import 'traceability_engine.dart';

class DemoDataService {
  static Future<void> loadDemoScenario(TraceabilityEngine engine) async {
    final now = DateTime.now();
    final harvestDate = now.subtract(const Duration(days: 2));
    final expiryDate = now.add(const Duration(days: 14));

    // Batches
    final b1 = Batch(
      id: 'TC-2026-0001',
      product: 'Tomatoes',
      quantity: 50.0, // Remaining unallocated after split (1000 - 600 - 350)
      unit: 'kg',
      status: 'SPLIT',
      origin: 'Kopargaon Farm',
      createdAt: harvestDate,
      productionDate: harvestDate,
      expiryDate: expiryDate,
      qrId: 'https://tracechain.app/verify?id=TC-2026-0001&product=Tomatoes&qty=1000kg&origin=Kopargaon+Farm&status=SPLIT',
      currentLocation: 'ABC Processing Unit A',
      currentOwnerOrg: 'ABC Processing Unit',
    );

    final b2 = Batch(
      id: 'TC-2026-0002',
      product: 'Tomatoes',
      quantity: 600.0,
      unit: 'kg',
      status: 'PROCESSED',
      origin: 'Kopargaon Farm',
      createdAt: harvestDate.add(const Duration(hours: 3)),
      productionDate: harvestDate,
      expiryDate: expiryDate,
      qrId: 'https://tracechain.app/verify?id=TC-2026-0002&product=Tomatoes&qty=600kg&origin=Kopargaon+Farm&status=PROCESSED',
      currentLocation: 'ABC Processing Unit A',
      currentOwnerOrg: 'ABC Processing Unit',
    );

    final b3 = Batch(
      id: 'TC-2026-0003',
      product: 'Tomatoes',
      quantity: 350.0,
      unit: 'kg',
      status: 'PROCESSED',
      origin: 'Kopargaon Farm',
      createdAt: harvestDate.add(const Duration(hours: 3)),
      productionDate: harvestDate,
      expiryDate: expiryDate,
      qrId: 'https://tracechain.app/verify?id=TC-2026-0003&product=Tomatoes&qty=350kg&origin=Kopargaon+Farm&status=PROCESSED',
      currentLocation: 'ABC Processing Unit A',
      currentOwnerOrg: 'ABC Processing Unit',
    );

    final b4 = Batch(
      id: 'TC-2026-0004',
      product: 'Tomato Puree',
      quantity: 900.0,
      unit: 'kg',
      status: 'ACTIVE',
      origin: 'Kopargaon Farm',
      createdAt: harvestDate.add(const Duration(hours: 6)),
      productionDate: harvestDate,
      expiryDate: expiryDate,
      qrId: 'https://tracechain.app/verify?id=TC-2026-0004&product=Tomato+Puree&qty=900kg&origin=Kopargaon+Farm&status=VERIFIED',
      currentLocation: 'FreshMart Supermarket - Retail Branch A',
      currentOwnerOrg: 'FreshMart Supermarket',
    );

    final batches = [b1, b2, b3, b4];

    // Checkpoints
    final checkpoints = [
      Checkpoint(
        id: 'EVT-001',
        batchId: 'TC-2026-0001',
        type: 'PRODUCTION',
        location: 'Kopargaon Farm',
        quantity: 1000.0,
        temperature: 21.0,
        timestamp: harvestDate,
        notes: 'Initial harvest completed (1000 kg Tomatoes).',
        operatorName: 'Rahul Patil',
        operatorRole: 'Farmer',
        organization: 'Kopargaon Farm',
      ),
      Checkpoint(
        id: 'EVT-002',
        batchId: 'TC-2026-0001',
        type: 'QUALITY_CHECK',
        location: 'ABC Processing Unit A',
        quantity: 998.0,
        temperature: 4.2,
        humidity: 65.0,
        timestamp: harvestDate.add(const Duration(hours: 2)),
        notes: 'Quality inspection passed. Cold chain temperature optimal at 4.2°C.',
        operatorName: 'Anita Sharma',
        operatorRole: 'Processor',
        organization: 'ABC Processing Unit',
      ),
      Checkpoint(
        id: 'EVT-003',
        batchId: 'TC-2026-0001',
        type: 'PROCESSING',
        location: 'ABC Processing Unit A',
        quantity: 1000.0,
        timestamp: harvestDate.add(const Duration(hours: 3)),
        notes: 'Divided batch into TC-2026-0002 (600 kg) & TC-2026-0003 (350 kg). 50 kg remaining.',
        operatorName: 'Anita Sharma',
        operatorRole: 'Processor',
        organization: 'ABC Processing Unit',
      ),
      Checkpoint(
        id: 'EVT-004',
        batchId: 'TC-2026-0004',
        type: 'PROCESSING',
        location: 'ABC Processing Unit A',
        quantity: 900.0,
        temperature: 5.0,
        timestamp: harvestDate.add(const Duration(hours: 6)),
        notes: 'Combined & Processed TC-2026-0002 & TC-2026-0003 into Tomato Puree (Input: 950 kg, Loss: 50 kg, Output: 900 kg).',
        operatorName: 'Anita Sharma',
        operatorRole: 'Processor',
        organization: 'ABC Processing Unit',
      ),
      Checkpoint(
        id: 'EVT-005',
        batchId: 'TC-2026-0004',
        type: 'SHIPMENT',
        location: 'XYZ Logistics Hub',
        quantity: 900.0,
        temperature: 5.1,
        timestamp: harvestDate.add(const Duration(hours: 10)),
        notes: 'Refrigerated transit dispatch to regional hubs.',
        operatorName: 'Vikram Singh',
        operatorRole: 'Distributor',
        organization: 'XYZ Logistics Hub',
      ),
      Checkpoint(
        id: 'EVT-006',
        batchId: 'TC-2026-0004',
        type: 'RECEIVING',
        location: 'XYZ Logistics Hub',
        quantity: 900.0,
        temperature: 12.4, // Excursion!
        humidity: 78.0,
        timestamp: harvestDate.add(const Duration(hours: 14)),
        notes: 'Arrival at logistics hub. Warning: Cold chain breach recorded during unloading.',
        isExcursion: true,
        operatorName: 'Vikram Singh',
        operatorRole: 'Distributor',
        organization: 'XYZ Logistics Hub',
      ),
      Checkpoint(
        id: 'EVT-007',
        batchId: 'TC-2026-0004',
        type: 'RETAIL',
        location: 'FreshMart Supermarket - Retail Branch A',
        quantity: 500.0,
        temperature: 4.8,
        timestamp: harvestDate.add(const Duration(hours: 18)),
        notes: 'Stock delivered and displayed in retail cold case.',
        operatorName: 'Sanjay Mehta',
        operatorRole: 'Retailer',
        organization: 'FreshMart Supermarket',
      ),
      Checkpoint(
        id: 'EVT-008',
        batchId: 'TC-2026-0004',
        type: 'RETAIL',
        location: 'FreshMart Supermarket - Branch B',
        quantity: 400.0,
        temperature: 4.5,
        timestamp: harvestDate.add(const Duration(hours: 19)),
        notes: 'Stock delivered to branch B shelf inventory.',
        operatorName: 'Sanjay Mehta',
        operatorRole: 'Retailer',
        organization: 'FreshMart Supermarket',
      ),
    ];

    // Relationships
    final relationships = [
      BatchRelationship(
        id: 'REL-001',
        parentBatchId: 'TC-2026-0001',
        childBatchId: 'TC-2026-0002',
        type: 'SPLIT',
        quantity: 600.0,
        timestamp: harvestDate.add(const Duration(hours: 3)),
        operatorName: 'Anita Sharma',
        operatorRole: 'Processor',
        organization: 'ABC Processing Unit',
      ),
      BatchRelationship(
        id: 'REL-002',
        parentBatchId: 'TC-2026-0001',
        childBatchId: 'TC-2026-0003',
        type: 'SPLIT',
        quantity: 350.0,
        timestamp: harvestDate.add(const Duration(hours: 3)),
        operatorName: 'Anita Sharma',
        operatorRole: 'Processor',
        organization: 'ABC Processing Unit',
      ),
      BatchRelationship(
        id: 'REL-003',
        parentBatchId: 'TC-2026-0002',
        childBatchId: 'TC-2026-0004',
        type: 'MERGE',
        quantity: 600.0,
        timestamp: harvestDate.add(const Duration(hours: 6)),
        operatorName: 'Anita Sharma',
        operatorRole: 'Processor',
        organization: 'ABC Processing Unit',
      ),
      BatchRelationship(
        id: 'REL-004',
        parentBatchId: 'TC-2026-0003',
        childBatchId: 'TC-2026-0004',
        type: 'MERGE',
        quantity: 350.0,
        timestamp: harvestDate.add(const Duration(hours: 6)),
        operatorName: 'Anita Sharma',
        operatorRole: 'Processor',
        organization: 'ABC Processing Unit',
      ),
    ];

    final alerts = [
      SafetyAlert(
        id: 'ALERT-001',
        batchId: 'TC-2026-0004',
        type: 'TEMPERATURE_EXCURSION',
        severity: 'HIGH',
        status: 'OPEN',
        message: 'Temperature excursion detected: 12.4°C at XYZ Logistics Hub (Allowed range: 2.0°C - 8.0°C).',
        timestamp: harvestDate.add(const Duration(hours: 14)),
      ),
    ];

    final recalls = <RecallEvent>[];

    await engine.replaceState(
      batches: batches,
      checkpoints: checkpoints,
      relationships: relationships,
      alerts: alerts,
      recalls: recalls,
    );
  }
}
