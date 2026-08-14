import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/traceability_engine.dart';
import '../services/auth_service.dart';
import '../services/demo_data_service.dart';
import '../theme/app_theme.dart';
import '../widgets/metric_card.dart';
import '../widgets/batch_card.dart';
import '../widgets/user_role_switcher.dart';

class DashboardScreen extends StatelessWidget {
  final Function(int tabIndex) onNavigateTab;
  final Function(String batchId) onOpenBatchDetail;

  const DashboardScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenBatchDetail,
  });

  @override
  Widget build(BuildContext context) {
    final engine = Provider.of<TraceabilityEngine>(context);
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;

    final activeBatchesCount = engine.batches.where((b) => b.status == 'ACTIVE').length;
    final totalCheckpointsCount = engine.checkpoints.length;
    final alertsCount = engine.alerts.length;
    final recallsCount = engine.recalls.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TraceChain'),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 8.0),
            child: UserRoleSwitcher(),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (val) async {
              if (val == 'demo') {
                await DemoDataService.loadDemoScenario(engine);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('⚡ Kopargaon Farm Demo Scenario loaded successfully!'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'demo',
                child: Row(
                  children: [
                    Icon(Icons.bolt, color: AppColors.accent),
                    SizedBox(width: 8),
                    Text('Load Demo Scenario'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Clean Compact Dashboard Header Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDark],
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
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.hub, color: AppColors.accent, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TRACECHAIN PROTOCOL',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Active Actor: ${user.name} (${user.role} • ${user.organization})',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // KPI Cards Grid (Responsive layout for mobile screens)
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final crossCount = width > 700 ? 4 : (width > 400 ? 2 : 1);
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: crossCount,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: crossCount == 1 ? 2.5 : 1.4,
                  children: [
                    MetricCard(
                      title: 'Active Batches',
                      value: '$activeBatchesCount',
                      subtitle: '${engine.batches.length} total registered',
                      icon: Icons.inventory_2,
                      iconColor: AppColors.primary,
                      onTap: () => onNavigateTab(1),
                    ),
                    MetricCard(
                      title: 'Checkpoints',
                      value: '$totalCheckpointsCount',
                      subtitle: 'Supply chain events',
                      icon: Icons.pin_drop,
                      iconColor: AppColors.secondary,
                      onTap: () => onNavigateTab(2),
                    ),
                    MetricCard(
                      title: 'Safety Alerts',
                      value: '$alertsCount',
                      subtitle: 'Excursions logged',
                      icon: Icons.warning_amber,
                      iconColor: AppColors.warning,
                      onTap: () => onNavigateTab(4),
                    ),
                    MetricCard(
                      title: 'Active Recalls',
                      value: '$recallsCount',
                      subtitle: 'Trace recalls',
                      icon: Icons.cancel,
                      iconColor: AppColors.danger,
                      onTap: () => onNavigateTab(4),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Quick Actions Bar
            const Text(
              'QUICK ACTIONS',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _quickActionButton(
                    icon: Icons.qr_code_scanner,
                    label: 'Scan QR Code',
                    color: AppColors.accent, // Prominent Mustard/Gold QR button
                    onTap: () => onNavigateTab(3),
                  ),
                  const SizedBox(width: 8),
                  if (auth.canCreateBatch()) ...[
                    _quickActionButton(
                      icon: Icons.add_circle,
                      label: '+ Create Batch',
                      color: AppColors.primary,
                      onTap: () => onNavigateTab(1),
                    ),
                    const SizedBox(width: 8),
                  ],
                  _quickActionButton(
                    icon: Icons.pin_drop,
                    label: 'Record Checkpoint',
                    color: AppColors.secondary,
                    onTap: () => onNavigateTab(2),
                  ),
                  const SizedBox(width: 8),
                  _quickActionButton(
                    icon: Icons.gavel,
                    label: 'Regulator Console',
                    color: AppColors.danger,
                    onTap: () => onNavigateTab(4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Recent Supply Batches
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'RECENT SUPPLY BATCHES',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => onNavigateTab(1),
                  child: const Text('View All', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (engine.batches.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 48, color: AppColors.textMuted),
                      const SizedBox(height: 12),
                      const Text(
                        'No supply batches registered yet.',
                        style: TextStyle(color: AppColors.textMuted, fontSize: 15),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => DemoDataService.loadDemoScenario(engine),
                        child: const Text('⚡ Load Demo Scenario'),
                      ),
                    ],
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: engine.batches.length > 5 ? 5 : engine.batches.length,
                itemBuilder: (context, index) {
                  final batch = engine.batches[index];
                  return BatchCard(
                    batch: batch,
                    onTap: () => onOpenBatchDetail(batch.id),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _quickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
