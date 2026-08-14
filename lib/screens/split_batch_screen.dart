import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/traceability_engine.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class SplitBatchScreen extends StatefulWidget {
  final String parentBatchId;
  final VoidCallback onSplitCompleted;

  const SplitBatchScreen({
    super.key,
    required this.parentBatchId,
    required this.onSplitCompleted,
  });

  @override
  State<SplitBatchScreen> createState() => _SplitBatchScreenState();
}

class _ChildConfigInput {
  TextEditingController qtyCtrl;

  _ChildConfigInput(String defaultQty)
      : qtyCtrl = TextEditingController(text: defaultQty);
}

class _SplitBatchScreenState extends State<SplitBatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();

  late List<_ChildConfigInput> _children;
  bool _isSubmitting = false;
  bool _isReviewMode = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthService>(context, listen: false);
    _locationController.text = auth.currentUser.organization;

    _children = [
      _ChildConfigInput('600'),
      _ChildConfigInput('350'),
    ];
  }

  double _calculateTotalChildQty() {
    double total = 0;
    for (var c in _children) {
      total += double.tryParse(c.qtyCtrl.text.trim()) ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final engine = Provider.of<TraceabilityEngine>(context);
    final auth = Provider.of<AuthService>(context);
    final parent = engine.getBatchById(widget.parentBatchId);

    if (parent == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Divide Batch')),
        body: Center(child: Text('Parent Batch ${widget.parentBatchId} not found.')),
      );
    }

    final totalChildQty = _calculateTotalChildQty();
    final remainingQty = parent.quantity - totalChildQty;
    final isReconciled = remainingQty >= 0 && totalChildQty > 0;

    return Scaffold(
      appBar: AppBar(
        title: Text('Divide Batch ${parent.id}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Parent Info Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'PARENT: ${parent.id}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                        Text(
                          '${parent.quantity} ${parent.unit}',
                          style: const TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Product: ${parent.product} • Origin: ${parent.origin}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Step Indicator
              Row(
                children: [
                  _stepBadge('Step 1: Divide Quantities', active: !_isReviewMode),
                  const SizedBox(width: 8),
                  _stepBadge('Step 2: Confirm', active: _isReviewMode),
                ],
              ),
              const SizedBox(height: 16),

              if (!_isReviewMode) ...[
                // Quantity Reconciliation Status Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isReconciled ? AppColors.primary.withValues(alpha: 0.1) : AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isReconciled ? AppColors.primary.withValues(alpha: 0.4) : AppColors.danger,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            isReconciled ? Icons.check_circle : Icons.warning,
                            color: isReconciled ? AppColors.primary : AppColors.danger,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isReconciled ? '✓ QUANTITY RECONCILED' : '⚠ RECONCILIATION FAILED',
                            style: TextStyle(
                              color: isReconciled ? AppColors.primary : AppColors.danger,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Output Total: $totalChildQty ${parent.unit}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          Text(
                            'Remaining: $remainingQty ${parent.unit}',
                            style: TextStyle(
                              color: isReconciled ? AppColors.textPrimary : AppColors.danger,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Processing Facility / Location',
                    prefixIcon: Icon(Icons.location_on, color: AppColors.secondary),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter location' : null,
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'NEW CHILD BATCHES (${parent.product})',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _children.add(_ChildConfigInput('100'));
                        });
                      },
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Portion'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _children.length,
                  itemBuilder: (context, index) {
                    final c = _children[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Child Batch #${index + 1}',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                  Text(
                                    'Inherits: ${parent.product}',
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 120,
                              child: TextFormField(
                                controller: c.qtyCtrl,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                decoration: InputDecoration(
                                  labelText: 'Qty (${parent.unit})',
                                ),
                                onChanged: (_) => setState(() {}),
                                validator: (v) => v == null || double.tryParse(v) == null ? 'Invalid' : null,
                              ),
                            ),
                            if (_children.length > 1)
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                                onPressed: () {
                                  setState(() {
                                    _children.removeAt(index);
                                  });
                                },
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: !isReconciled ? null : () => setState(() => _isReviewMode = true),
                    icon: const Icon(Icons.rate_review),
                    label: const Text('Review Split Details →'),
                  ),
                ),
              ] else ...[
                // Step 2: Review & Confirm Step
                Card(
                  color: AppColors.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CONFIRMATION SUMMARY',
                          style: TextStyle(color: AppColors.primary, fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Text('Parent Batch: ${parent.id} (${parent.product})', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('Facility: ${_locationController.text}', style: const TextStyle(color: AppColors.textSecondary)),
                        const Divider(height: 20),
                        const Text('Batches to be generated:', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 6),
                        ...List.generate(_children.length, (idx) {
                          final qty = double.parse(_children[idx].qtyCtrl.text.trim());
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              children: [
                                const Icon(Icons.arrow_right, color: AppColors.primary),
                                Text(
                                  'Portion ${idx + 1}: $qty ${parent.unit} (${parent.product})',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 6),
                        Text('Remaining Unallocated: $remainingQty ${parent.unit}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                        const SizedBox(height: 10),
                        Text(
                          'Operator: ${auth.currentUser.name} (${auth.currentUser.role} • ${auth.currentUser.organization})',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => setState(() => _isReviewMode = false),
                        child: const Text('← Edit'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: _isSubmitting ? null : _executeSplit,
                        icon: const Icon(Icons.check_circle),
                        label: Text(_isSubmitting ? 'Dividing Batch...' : 'Confirm & Execute Split'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepBadge(String text, {required bool active}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppColors.primary : AppColors.cardBorder,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: active ? Colors.white : AppColors.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Future<void> _executeSplit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final engine = Provider.of<TraceabilityEngine>(context, listen: false);
      final auth = Provider.of<AuthService>(context, listen: false);

      final childConfigs = _children.map((c) {
        return {
          'quantity': double.parse(c.qtyCtrl.text.trim()),
        };
      }).toList();

      final newChildren = await engine.splitBatch(
        parentBatchId: widget.parentBatchId,
        childConfigs: childConfigs,
        location: _locationController.text.trim(),
        operator: auth.currentUser,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Split completed! ${newChildren.length} child batches generated.'),
            backgroundColor: AppColors.primary,
          ),
        );
        widget.onSplitCompleted();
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
