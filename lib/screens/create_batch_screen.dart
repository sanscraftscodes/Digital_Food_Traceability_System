import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/traceability_engine.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class CreateBatchScreen extends StatefulWidget {
  final Function(String batchId) onBatchCreated;

  const CreateBatchScreen({
    super.key,
    required this.onBatchCreated,
  });

  @override
  State<CreateBatchScreen> createState() => _CreateBatchScreenState();
}

class _CreateBatchScreenState extends State<CreateBatchScreen> {
  final _formKey = GlobalKey<FormState>();

  final _productController = TextEditingController(); // Blank by default! No hardcoded "Tomatoes"
  final _quantityController = TextEditingController(text: '1000');
  final _unitController = TextEditingController(text: 'kg');
  final _originController = TextEditingController();

  DateTime _productionDate = DateTime.now();
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 14));

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthService>(context, listen: false);
    _originController.text = auth.currentUser.organization;
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Origin Batch'),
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
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Registering as ${user.name} (${user.role} • ${user.organization}). Enter item details to generate a unique batch ID & QR payload.',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _productController,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Product / Item Name *',
                  hintText: 'e.g. Tomatoes, Milk, Wheat, Apples, Rice',
                  prefixIcon: Icon(Icons.shopping_bag, color: AppColors.primary),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter the product name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Initial Quantity *',
                        hintText: '1000',
                        prefixIcon: Icon(Icons.scale, color: AppColors.primary),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Enter quantity';
                        if (double.tryParse(val) == null || double.parse(val) <= 0) return 'Invalid number';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _unitController,
                      decoration: const InputDecoration(
                        labelText: 'Unit *',
                        hintText: 'kg',
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Enter unit' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _originController,
                decoration: const InputDecoration(
                  labelText: 'Origin Location / Farm *',
                  hintText: 'e.g. Kopargaon Farm, Sector 4',
                  prefixIcon: Icon(Icons.location_on, color: AppColors.primary),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Please enter origin' : null,
              ),
              const SizedBox(height: 16),

              // Responsive Date Pickers
              LayoutBuilder(
                builder: (context, constraints) {
                  final isSmall = constraints.maxWidth < 450;
                  final prodPicker = InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _productionDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) setState(() => _productionDate = picked);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Production Date',
                        prefixIcon: Icon(Icons.calendar_today, color: AppColors.primary),
                      ),
                      child: Text(
                        dateFormat.format(_productionDate),
                        style: const TextStyle(color: AppColors.textPrimary),
                      ),
                    ),
                  );

                  final expPicker = InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _expiryDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) setState(() => _expiryDate = picked);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Expiry Date',
                        prefixIcon: Icon(Icons.event_busy, color: AppColors.warning),
                      ),
                      child: Text(
                        dateFormat.format(_expiryDate),
                        style: const TextStyle(color: AppColors.textPrimary),
                      ),
                    ),
                  );

                  if (isSmall) {
                    return Column(
                      children: [
                        prodPicker,
                        const SizedBox(height: 14),
                        expPicker,
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(child: prodPicker),
                      const SizedBox(width: 10),
                      Expanded(child: expPicker),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isSubmitting ? null : _submitForm,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.qr_code),
                  label: Text(_isSubmitting ? 'Generating Batch & QR...' : 'Register Batch & Generate QR'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final engine = Provider.of<TraceabilityEngine>(context, listen: false);
      final auth = Provider.of<AuthService>(context, listen: false);

      final batch = await engine.createBatch(
        product: _productController.text.trim(),
        quantity: double.parse(_quantityController.text.trim()),
        unit: _unitController.text.trim(),
        origin: _originController.text.trim(),
        productionDate: _productionDate,
        expiryDate: _expiryDate,
        operator: auth.currentUser,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✓ Batch ${batch.id} (${batch.product}) registered!'),
            backgroundColor: AppColors.primary,
          ),
        );
        widget.onBatchCreated(batch.id);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
