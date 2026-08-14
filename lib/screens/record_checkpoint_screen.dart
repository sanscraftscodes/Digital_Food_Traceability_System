import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/traceability_engine.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class RecordCheckpointScreen extends StatefulWidget {
  final String? initialBatchId;
  final VoidCallback onCheckpointRecorded;

  const RecordCheckpointScreen({
    super.key,
    this.initialBatchId,
    required this.onCheckpointRecorded,
  });

  @override
  State<RecordCheckpointScreen> createState() => _RecordCheckpointScreenState();
}

class _RecordCheckpointScreenState extends State<RecordCheckpointScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedBatchId;
  String _selectedType = 'PROCESSING';
  final _locationController = TextEditingController();
  final _quantityController = TextEditingController();
  final _temperatureController = TextEditingController(text: '4.2');
  final _humidityController = TextEditingController(text: '65');
  final _notesController = TextEditingController(text: 'Cold chain verified.');

  bool _isSubmitting = false;

  final List<String> _types = [
    'PRODUCTION',
    'PROCESSING',
    'QUALITY_CHECK',
    'SHIPMENT',
    'RECEIVING',
    'RETAIL',
  ];

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthService>(context, listen: false);
    _locationController.text = auth.currentUser.organization;
    _selectedBatchId = widget.initialBatchId;
  }

  void _syncBatchDetails(TraceabilityEngine engine) {
    if (_selectedBatchId == null && engine.batches.isNotEmpty) {
      _selectedBatchId = engine.batches.first.id;
    }
    if (_selectedBatchId != null) {
      final batch = engine.getBatchById(_selectedBatchId!);
      if (batch != null && _quantityController.text.isEmpty) {
        _quantityController.text = batch.quantity.toString();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final engine = Provider.of<TraceabilityEngine>(context);
    final auth = Provider.of<AuthService>(context);

    _syncBatchDetails(engine);

    final currentBatch = _selectedBatchId != null ? engine.getBatchById(_selectedBatchId!) : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Record Checkpoint Event'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.pin_drop, color: AppColors.secondary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Logging as ${auth.currentUser.name} (${auth.currentUser.role} • ${auth.currentUser.organization}). Product details are automatically loaded.',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Select Target Batch Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedBatchId,
                decoration: const InputDecoration(
                  labelText: 'Select Target Batch *',
                  prefixIcon: Icon(Icons.qr_code, color: AppColors.primary),
                ),
                items: engine.batches.map((b) {
                  return DropdownMenuItem<String>(
                    value: b.id,
                    child: Text('${b.id} — ${b.product} (${b.quantity} ${b.unit})'),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedBatchId = val;
                    if (val != null) {
                      final b = engine.getBatchById(val);
                      if (b != null) {
                        _quantityController.text = b.quantity.toString();
                      }
                    }
                  });
                },
                validator: (val) => val == null ? 'Please select a batch' : null,
              ),
              const SizedBox(height: 14),

              // Read-only Product Name & Available Quantity Display
              if (currentBatch != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Auto-Fetched Item', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                          Text(currentBatch.product, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Current Available', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                          Text('${currentBatch.quantity} ${currentBatch.unit}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 14)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Checkpoint Event Type Dropdown
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Checkpoint Event Type *',
                  prefixIcon: Icon(Icons.category, color: AppColors.secondary),
                ),
                items: _types.map((t) {
                  return DropdownMenuItem<String>(
                    value: t,
                    child: Text(t.replaceAll('_', ' ')),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedType = val!),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location / Facility Name *',
                  hintText: 'e.g. ABC Processing Unit, XYZ Logistics',
                  prefixIcon: Icon(Icons.location_on, color: AppColors.secondary),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Enter location' : null,
              ),
              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'Quantity (${currentBatch?.unit ?? "kg"}) *',
                        prefixIcon: const Icon(Icons.scale, color: AppColors.primary),
                      ),
                      validator: (val) {
                        if (val == null || double.tryParse(val) == null) return 'Enter quantity';
                        final numVal = double.parse(val);
                        if (currentBatch != null && numVal > currentBatch.quantity) {
                          return 'Exceeds available ${currentBatch.quantity}';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _temperatureController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Temperature (°C)',
                        prefixIcon: Icon(Icons.thermostat, color: AppColors.warning),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _humidityController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Humidity (%)',
                  prefixIcon: Icon(Icons.water_drop, color: Colors.blue),
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Observations / Audit Notes',
                ),
              ),
              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitCheckpoint,
                  icon: _isSubmitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(Icons.check_circle),
                  label: Text(_isSubmitting ? 'Recording Event...' : 'Record Checkpoint Event'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitCheckpoint() async {
    if (!_formKey.currentState!.validate() || _selectedBatchId == null) return;

    setState(() => _isSubmitting = true);

    try {
      final engine = Provider.of<TraceabilityEngine>(context, listen: false);
      final auth = Provider.of<AuthService>(context, listen: false);

      final tempVal = _temperatureController.text.trim().isNotEmpty
          ? double.tryParse(_temperatureController.text.trim())
          : null;

      final humVal = _humidityController.text.trim().isNotEmpty
          ? double.tryParse(_humidityController.text.trim())
          : null;

      final chk = await engine.recordCheckpoint(
        batchId: _selectedBatchId!,
        type: _selectedType,
        location: _locationController.text.trim(),
        quantity: double.parse(_quantityController.text.trim()),
        temperature: tempVal,
        humidity: humVal,
        notes: _notesController.text.trim(),
        operator: auth.currentUser,
      );

      if (mounted) {
        if (chk.isExcursion) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: AppColors.surface,
              title: const Row(
                children: [
                  Icon(Icons.warning, color: AppColors.danger),
                  SizedBox(width: 8),
                  Text('⚠ FOOD SAFETY ALERT', style: TextStyle(color: AppColors.danger, fontSize: 16)),
                ],
              ),
              content: Text(
                'Temperature Excursion Recorded: ${chk.temperature}°C at ${chk.location}.\n'
                'Allowed storage range for produce: 2.0°C – 8.0°C.\n'
                'Safety alert has been logged automatically by ${auth.currentUser.name}.',
                style: const TextStyle(color: AppColors.textPrimary),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    widget.onCheckpointRecorded();
                  },
                  child: const Text('Acknowledge'),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Checkpoint recorded successfully!'),
              backgroundColor: AppColors.primary,
            ),
          );
          widget.onCheckpointRecorded();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
