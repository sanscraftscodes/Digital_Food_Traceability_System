import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/traceability_engine.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/metric_card.dart';

class RegulatorDashboardScreen extends StatefulWidget {
  final Function(String batchId) onOpenBatchDetail;

  const RegulatorDashboardScreen({
    super.key,
    required this.onOpenBatchDetail,
  });

  @override
  State<RegulatorDashboardScreen> createState() => _RegulatorDashboardScreenState();
}

class _RegulatorDashboardScreenState extends State<RegulatorDashboardScreen> {
  final _reasonController = TextEditingController(text: 'Possible microbial contamination in source farm soil sample');
  String _selectedSeverity = 'HIGH';

  @override
  Widget build(BuildContext context) {
    final engine = Provider.of<TraceabilityEngine>(context);
    final auth = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Food Safety Regulator Console'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Regulator Header Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.danger, AppColors.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.gavel, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REGULATORY OVERSIGHT',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                        Text(
                          'Real-time supply chain monitoring & recall containment',
                          style: TextStyle(color: Colors.white70, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Regulator KPI Cards Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final crossCount = width > 700 ? 4 : (width > 400 ? 2 : 1);
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: crossCount,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: crossCount == 1 ? 2.5 : 1.3,
                  children: [
                    MetricCard(
                      title: 'Monitored Batches',
                      value: '${engine.batches.length}',
                      subtitle: 'In supply chain',
                      icon: Icons.inventory_2,
                      iconColor: AppColors.primary,
                    ),
                    MetricCard(
                      title: 'Logged Events',
                      value: '${engine.checkpoints.length}',
                      subtitle: 'Audit trail entries',
                      icon: Icons.pin_drop,
                      iconColor: AppColors.secondary,
                    ),
                    MetricCard(
                      title: 'Excursion Alerts',
                      value: '${engine.alerts.length}',
                      subtitle: 'Temperature violations',
                      icon: Icons.warning_amber,
                      iconColor: AppColors.warning,
                    ),
                    MetricCard(
                      title: 'Active Recalls',
                      value: '${engine.recalls.length}',
                      subtitle: 'Containment actions',
                      icon: Icons.cancel,
                      iconColor: AppColors.danger,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Action: Initiate Recall Section
            Card(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.shield, color: AppColors.danger),
                        SizedBox(width: 8),
                        Text(
                          'INITIATE FOOD SAFETY RECALL',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Select a source batch to initiate an immediate recall protocol. The engine will traverse all descendant nodes and mark affected supply chain locations.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                        onPressed: () => _showInitiateRecallDialog(context, engine, auth),
                        icon: const Icon(Icons.warning),
                        label: const Text('Initiate Recall Protocol'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Safety Excursions Feed
            const Text(
              'SAFETY EXCURSION ALERTS',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8),
            ),
            const SizedBox(height: 8),
            if (engine.alerts.isEmpty)
              const Padding(
                padding: EdgeInsets.all(14.0),
                child: Text('✓ No safety excursion alerts logged.', style: TextStyle(color: AppColors.primary, fontSize: 13)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: engine.alerts.length,
                itemBuilder: (context, index) {
                  final alert = engine.alerts[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.warning_amber, color: AppColors.warning),
                      title: Text(alert.type.replaceAll('_', ' '), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      subtitle: Text('${alert.message} (Batch ${alert.batchId})', style: const TextStyle(fontSize: 11)),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.warning,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                        onPressed: () => widget.onOpenBatchDetail(alert.batchId),
                        child: const Text('Inspect', style: TextStyle(fontSize: 11)),
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),

            // Active Recalls Feed
            const Text(
              'ACTIVE RECALL CONTAINMENTS',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.8),
            ),
            const SizedBox(height: 8),
            if (engine.recalls.isEmpty)
              const Padding(
                padding: EdgeInsets.all(14.0),
                child: Text('No active recalls in effect.', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: engine.recalls.length,
                itemBuilder: (context, index) {
                  final recall = engine.recalls[index];
                  return Card(
                    color: AppColors.danger.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.danger),
                    ),
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'RECALL: ${recall.id}',
                                style: const TextStyle(
                                  color: AppColors.danger,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.danger,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  recall.severity,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('Reason: ${recall.reason}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text(
                            'Affected Batches (${recall.affectedBatchIds.length}): ${recall.affectedBatchIds.join(', ')}',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Affected Downstream Outlets: ${recall.affectedLocations.join(', ')}',
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showInitiateRecallDialog(BuildContext context, TraceabilityEngine engine, AuthService auth) {
    if (engine.batches.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No batches available to recall.')),
      );
      return;
    }

    String selectedBatchId = engine.batches.first.id;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.cancel, color: AppColors.danger),
                  SizedBox(width: 8),
                  Text('Initiate Recall Protocol', style: TextStyle(fontSize: 16)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedBatchId,
                      decoration: const InputDecoration(labelText: 'Select Root Batch to Recall'),
                      items: engine.batches.map((b) {
                        return DropdownMenuItem(
                          value: b.id,
                          child: Text('${b.id} (${b.product})'),
                        );
                      }).toList(),
                      onChanged: (v) => setDialogState(() => selectedBatchId = v!),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _reasonController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Recall Reason / Contamination Cause'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedSeverity,
                      decoration: const InputDecoration(labelText: 'Severity Level'),
                      items: ['MEDIUM', 'HIGH', 'CRITICAL'].map((s) {
                        return DropdownMenuItem(value: s, child: Text(s));
                      }).toList(),
                      onChanged: (v) => setDialogState(() => _selectedSeverity = v!),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                  onPressed: () async {
                    final recall = await engine.createRecall(
                      sourceBatchId: selectedBatchId,
                      reason: _reasonController.text.trim(),
                      severity: _selectedSeverity,
                    );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('🔴 Recall ${recall.id} initiated! ${recall.affectedBatchIds.length} descendant batches contained.'),
                          backgroundColor: AppColors.danger,
                        ),
                      );
                      setState(() {});
                    }
                  },
                  child: const Text('Confirm & Trigger Recall'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
