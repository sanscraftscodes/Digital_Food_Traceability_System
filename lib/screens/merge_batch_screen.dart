import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/traceability_engine.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class MergeBatchScreen extends StatefulWidget {
  final List<String>? initialParentIds;
  final VoidCallback onMergeCompleted;

  const MergeBatchScreen({
    super.key,
    this.initialParentIds,
    required this.onMergeCompleted,
  });

  @override
  State<MergeBatchScreen> createState() => _MergeBatchScreenState();
}

class _MergeBatchScreenState extends State<MergeBatchScreen> {
  final _formKey = GlobalKey<FormState>();

  final Set<String> _selectedParentIds = {};
  final _productNameController = TextEditingController(); // Blank by default!
  final _lossController = TextEditingController(text: '50');
  final _outputQtyController = TextEditingController(text: '900');
  final _locationController = TextEditingController();

  bool _isSubmitting = false;
  bool _isReviewMode = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthService>(context, listen: false);
    _locationController.text = auth.currentUser.organization;

    if (widget.initialParentIds != null) {
      _selectedParentIds.addAll(widget.initialParentIds!);
    }
  }

  double _calculateTotalInput(TraceabilityEngine engine) {
    double total = 0;
    for (var pId in _selectedParentIds) {
      final p = engine.getBatchById(pId);
      if (p != null) total += p.quantity; // Uses current available quantity
    }
    return total;
  }

  Set<String> _getSelectedProducts(TraceabilityEngine engine) {
    Set<String> products = {};
    for (var pId in _selectedParentIds) {
      final p = engine.getBatchById(pId);
      if (p != null) products.add(p.product);
    }
    return products;
  }

  void _autoUpdateOutputProduct(TraceabilityEngine engine) {
    final products = _getSelectedProducts(engine);
    if (products.length == 1 && _productNameController.text.isEmpty) {
      _productNameController.text = products.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final engine = Provider.of<TraceabilityEngine>(context);
    final auth = Provider.of<AuthService>(context);

    final totalInput = _calculateTotalInput(engine);
    final selectedProducts = _getSelectedProducts(engine);
    final isProductMismatch = selectedProducts.length > 1;

    final loss = double.tryParse(_lossController.text.trim()) ?? 0;
    final outputQty = double.tryParse(_outputQtyController.text.trim()) ?? 0;

    final expectedMaxOutput = totalInput - loss;
    final isReconciled = _selectedParentIds.isNotEmpty && outputQty <= (expectedMaxOutput + 0.001) && outputQty > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Combine Batches'),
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
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.merge_type, color: AppColors.primary),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Combine compatible parent batches into a transformed output product. Complete ancestral history is preserved.',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Step Indicator
              Row(
                children: [
                  _stepBadge('Step 1: Select & Configure', active: !_isReviewMode),
                  const SizedBox(width: 8),
                  _stepBadge('Step 2: Confirm', active: _isReviewMode),
                ],
              ),
              const SizedBox(height: 16),

              if (!_isReviewMode) ...[
                // Product Mismatch Warning Banner
                if (isProductMismatch)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.warning),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber, color: AppColors.warning),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Warning: Selected batches contain different products (${selectedProducts.join(', ')}). Specify a valid transformed product name below.',
                            style: const TextStyle(color: AppColors.warning, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Parent Batch Selection Checklist
                const Text(
                  'SELECT PARENT BATCHES TO COMBINE',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (engine.batches.isEmpty)
                  const Text('No batches available.')
                else
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: engine.batches.length,
                      itemBuilder: (context, index) {
                        final b = engine.batches[index];
                        final isSelected = _selectedParentIds.contains(b.id);
                        return CheckboxListTile(
                          value: isSelected,
                          dense: true,
                          title: Text('${b.id} — ${b.product}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text('Available Qty: ${b.quantity} ${b.unit} | Location: ${b.currentLocation}'),
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            setState(() {
                              if (val == true) {
                                _selectedParentIds.add(b.id);
                              } else {
                                _selectedParentIds.remove(b.id);
                              }
                              _autoUpdateOutputProduct(engine);
                            });
                          },
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),

                // Quantity Status Card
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
                            isReconciled ? '✓ COMBINATION RECONCILED' : '⚠ RECONCILIATION FAILED',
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
                          Text('Input Total: $totalInput kg', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                          Text('Net Output: $outputQty kg (Loss: $loss kg)', style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _productNameController,
                  decoration: const InputDecoration(
                    labelText: 'Transformed Output Product Name *',
                    hintText: 'e.g. Tomato Puree, Apple Juice',
                    prefixIcon: Icon(Icons.shopping_bag, color: AppColors.primary),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Please enter output product name.' : null,
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _lossController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Processing Loss (kg)',
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _outputQtyController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Final Output Qty (kg) *',
                        ),
                        onChanged: (_) => setState(() {}),
                        validator: (v) => v == null || double.tryParse(v) == null ? 'Invalid' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Processing Facility / Location *',
                    prefixIcon: Icon(Icons.location_on, color: AppColors.secondary),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Enter location' : null,
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: (!isReconciled || _productNameController.text.trim().isEmpty)
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              setState(() => _isReviewMode = true);
                            }
                          },
                    icon: const Icon(Icons.rate_review),
                    label: const Text('Review Combination Details →'),
                  ),
                ),
              ] else ...[
                // Step 2: Confirmation Summary Card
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
                        Text('Transformed Output: ${_productNameController.text.trim()}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        Text('Facility: ${_locationController.text.trim()}', style: const TextStyle(color: AppColors.textSecondary)),
                        const Divider(height: 20),
                        const Text('Input Batches Being Combined:', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        const SizedBox(height: 6),
                        ..._selectedParentIds.map((pId) {
                          final p = engine.getBatchById(pId);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Row(
                              children: [
                                const Icon(Icons.add_link, color: AppColors.secondary, size: 16),
                                const SizedBox(width: 6),
                                Text('${p?.id} — ${p?.product} (${p?.quantity} ${p?.unit})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Input Total: $totalInput kg', style: const TextStyle(color: AppColors.textSecondary)),
                            Text('Net Output: $outputQty kg (Loss: $loss kg)', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                          ],
                        ),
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
                        onPressed: _isSubmitting ? null : _executeMerge,
                        icon: const Icon(Icons.check_circle),
                        label: Text(_isSubmitting ? 'Combining Batches...' : 'Confirm & Execute Combination'),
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

  Future<void> _executeMerge() async {
    if (!_formKey.currentState!.validate() || _selectedParentIds.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      final engine = Provider.of<TraceabilityEngine>(context, listen: false);
      final auth = Provider.of<AuthService>(context, listen: false);

      final mergedBatch = await engine.mergeBatches(
        parentBatchIds: _selectedParentIds.toList(),
        newProductName: _productNameController.text.trim(),
        processingLoss: double.tryParse(_lossController.text.trim()) ?? 0,
        outputQuantity: double.parse(_outputQtyController.text.trim()),
        location: _locationController.text.trim(),
        unit: 'kg',
        operator: auth.currentUser,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Combination complete! Transformed batch ${mergedBatch.id} (${mergedBatch.product}) created.'),
            backgroundColor: AppColors.primary,
          ),
        );
        widget.onMergeCompleted();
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
