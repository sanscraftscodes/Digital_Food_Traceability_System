import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../services/traceability_engine.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';
import '../widgets/timeline_widget.dart';
import '../widgets/genealogy_widget.dart';

class BatchDetailScreen extends StatefulWidget {
  final String batchId;
  final VoidCallback onBack;
  final Function(String batchId) onOpenBatchDetail;
  final Function(String batchId) onNavigateSplit;
  final Function(List<String> batchIds) onNavigateMerge;
  final Function(String batchId) onNavigateCheckpoint;
  final Function(String batchId) onNavigateRecall;

  const BatchDetailScreen({
    super.key,
    required this.batchId,
    required this.onBack,
    required this.onOpenBatchDetail,
    required this.onNavigateSplit,
    required this.onNavigateMerge,
    required this.onNavigateCheckpoint,
    required this.onNavigateRecall,
  });

  @override
  State<BatchDetailScreen> createState() => _BatchDetailScreenState();
}

class _BatchDetailScreenState extends State<BatchDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final engine = Provider.of<TraceabilityEngine>(context);
    final auth = Provider.of<AuthService>(context);
    final batch = engine.getBatchById(widget.batchId);

    if (batch == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Batch Details')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.danger),
              const SizedBox(height: 12),
              Text('Batch ${widget.batchId} not found.'),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: widget.onBack, child: const Text('Back')),
            ],
          ),
        ),
      );
    }

    final dateFormat = DateFormat('dd MMM yyyy');
    final checkpoints = engine.getCheckpointsForBatch(batch.id);
    final publicQrPayload = engine.generatePublicQrPayload(batch);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.onBack,
        ),
        title: Text(batch.id, style: const TextStyle(fontFamily: 'monospace')),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Public Lens Payload: $publicQrPayload')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Batch Overview & QR Header Container
            Container(
              padding: const EdgeInsets.all(16),
              color: AppColors.surface,
              child: Column(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isNarrow = constraints.maxWidth < 450;
                      final qrWidget = Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: QrImageView(
                          data: publicQrPayload,
                          version: QrVersions.auto,
                          size: 110.0,
                        ),
                      );

                      final metaWidget = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              StatusBadge(status: batch.status, isLarge: true),
                              Text(
                                '${batch.quantity} ${batch.unit}',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            batch.product,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.business, size: 14, color: AppColors.secondary),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Custodian: ${batch.currentOwnerOrg}',
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );

                      if (isNarrow) {
                        return Column(
                          children: [
                            qrWidget,
                            const SizedBox(height: 12),
                            metaWidget,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          qrWidget,
                          const SizedBox(width: 14),
                          Expanded(child: metaWidget),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 14),

                  // Dates Grid
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _dateChip('Origin Farm', batch.origin, Icons.agriculture),
                      _dateChip('Production', dateFormat.format(batch.productionDate), Icons.calendar_today),
                      _dateChip('Expiry Date', dateFormat.format(batch.expiryDate), Icons.event_busy),
                    ],
                  ),
                ],
              ),
            ),

            // RBAC Scoped Action Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.background,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _actionChip(
                      icon: Icons.pin_drop,
                      label: 'Checkpoint',
                      color: AppColors.secondary,
                      onTap: () => widget.onNavigateCheckpoint(batch.id),
                    ),
                    if (auth.canSplitBatch()) ...[
                      const SizedBox(width: 8),
                      _actionChip(
                        icon: Icons.call_split,
                        label: 'Divide Batch',
                        color: AppColors.primary,
                        onTap: () => widget.onNavigateSplit(batch.id),
                      ),
                    ],
                    if (auth.canMergeBatch()) ...[
                      const SizedBox(width: 8),
                      _actionChip(
                        icon: Icons.merge_type,
                        label: 'Combine',
                        color: Colors.purple,
                        onTap: () => widget.onNavigateMerge([batch.id]),
                      ),
                    ],
                    if (auth.canInitiateRecall()) ...[
                      const SizedBox(width: 8),
                      _actionChip(
                        icon: Icons.cancel,
                        label: 'Initiate Recall',
                        color: AppColors.danger,
                        onTap: () => widget.onNavigateRecall(batch.id),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Tab Bar Navigation
            TabBar(
              controller: _tabController,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textMuted,
              tabs: const [
                Tab(icon: Icon(Icons.timeline), text: 'Timeline'),
                Tab(icon: Icon(Icons.account_tree), text: 'Genealogy'),
                Tab(icon: Icon(Icons.travel_explore), text: 'Trace Impact'),
              ],
            ),

            // Tab View Contents
            SizedBox(
              height: 460,
              child: TabBarView(
                controller: _tabController,
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(14),
                    child: TimelineWidget(checkpoints: checkpoints),
                  ),

                  SingleChildScrollView(
                    padding: const EdgeInsets.all(14),
                    child: GenealogyWidget(
                      currentBatch: batch,
                      engine: engine,
                      onSelectBatch: (id) => widget.onOpenBatchDetail(id),
                    ),
                  ),

                  SingleChildScrollView(
                    padding: const EdgeInsets.all(14),
                    child: _buildTraceAnalysisTab(engine, batch),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTraceAnalysisTab(TraceabilityEngine engine, batch) {
    final forward = engine.forwardTrace(batch.id);
    final backward = engine.backwardTrace(batch.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.arrow_forward, color: AppColors.secondary),
                    SizedBox(width: 8),
                    Text(
                      'FORWARD TRACE (Downstream Impact)',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Impacted Descendants: ${forward.descendantBatches.length} batches',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
                const SizedBox(height: 2),
                Text(
                  'Locations Reached: ${forward.affectedLocations.join(', ')}',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.arrow_back, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text(
                      'BACKWARD TRACE (Origin & Ancestry)',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Farm of Origin: ${backward.originFarm}',
                  style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  'Ancestral Predecessors: ${backward.ancestorBatches.length} parent batches',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dateChip(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _actionChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
