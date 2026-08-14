import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/traceability_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/batch_card.dart';
import 'dashboard_screen.dart';
import 'create_batch_screen.dart';
import 'batch_detail_screen.dart';
import 'record_checkpoint_screen.dart';
import 'split_batch_screen.dart';
import 'merge_batch_screen.dart';
import 'qr_scanner_screen.dart';
import 'regulator_dashboard_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentTab = 0;

  // Stack navigation state for sub-views
  String? _selectedDetailBatchId;
  String? _selectedSplitParentId;
  List<String>? _selectedMergeParentIds;
  String? _selectedCheckpointBatchId;
  bool _isCreatingBatch = false;

  void _resetSubViews() {
    setState(() {
      _selectedDetailBatchId = null;
      _selectedSplitParentId = null;
      _selectedMergeParentIds = null;
      _selectedCheckpointBatchId = null;
      _isCreatingBatch = false;
    });
  }

  void _navigateToTab(int index) {
    _resetSubViews();
    setState(() {
      _currentTab = index;
    });
  }

  void _openBatchDetail(String batchId) {
    setState(() {
      _selectedDetailBatchId = batchId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final engine = Provider.of<TraceabilityEngine>(context);

    // Render active body view based on navigation stack or tab index
    Widget bodyContent;

    if (_selectedSplitParentId != null) {
      bodyContent = SplitBatchScreen(
        parentBatchId: _selectedSplitParentId!,
        onSplitCompleted: () {
          final pId = _selectedSplitParentId!;
          _resetSubViews();
          _openBatchDetail(pId);
        },
      );
    } else if (_selectedMergeParentIds != null) {
      bodyContent = MergeBatchScreen(
        initialParentIds: _selectedMergeParentIds,
        onMergeCompleted: () {
          _resetSubViews();
          _navigateToTab(1);
        },
      );
    } else if (_selectedCheckpointBatchId != null) {
      bodyContent = RecordCheckpointScreen(
        initialBatchId: _selectedCheckpointBatchId,
        onCheckpointRecorded: () {
          final bId = _selectedCheckpointBatchId!;
          _resetSubViews();
          _openBatchDetail(bId);
        },
      );
    } else if (_selectedDetailBatchId != null) {
      bodyContent = BatchDetailScreen(
        batchId: _selectedDetailBatchId!,
        onBack: _resetSubViews,
        onOpenBatchDetail: (id) => setState(() => _selectedDetailBatchId = id),
        onNavigateSplit: (id) => setState(() => _selectedSplitParentId = id),
        onNavigateMerge: (ids) => setState(() => _selectedMergeParentIds = ids),
        onNavigateCheckpoint: (id) => setState(() => _selectedCheckpointBatchId = id),
        onNavigateRecall: (id) {
          _resetSubViews();
          _navigateToTab(4);
        },
      );
    } else if (_isCreatingBatch) {
      bodyContent = CreateBatchScreen(
        onBatchCreated: (id) {
          _resetSubViews();
          _openBatchDetail(id);
        },
      );
    } else {
      switch (_currentTab) {
        case 0:
          bodyContent = DashboardScreen(
            onNavigateTab: _navigateToTab,
            onOpenBatchDetail: _openBatchDetail,
          );
          break;
        case 1:
          bodyContent = _buildBatchesTabContent(engine);
          break;
        case 2:
          bodyContent = RecordCheckpointScreen(
            onCheckpointRecorded: () => _navigateToTab(0),
          );
          break;
        case 3:
          bodyContent = QrScannerScreen(
            onOpenBatchDetail: _openBatchDetail,
          );
          break;
        case 4:
          bodyContent = RegulatorDashboardScreen(
            onOpenBatchDetail: _openBatchDetail,
          );
          break;
        default:
          bodyContent = DashboardScreen(
            onNavigateTab: _navigateToTab,
            onOpenBatchDetail: _openBatchDetail,
          );
      }
    }

    final isWide = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: _currentTab,
              onDestinationSelected: _navigateToTab,
              backgroundColor: AppColors.primary, // Deep Forest Green solid top bar / rail
              indicatorColor: AppColors.accent,  // Mustard / Harvest Gold distinct indicator
              selectedIconTheme: const IconThemeData(color: AppColors.textPrimary),
              selectedLabelTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              unselectedIconTheme: const IconThemeData(color: Colors.white70),
              unselectedLabelTextStyle: const TextStyle(color: Colors.white70),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.dashboard), label: Text('Dashboard')),
                NavigationRailDestination(icon: Icon(Icons.inventory_2), label: Text('Batches')),
                NavigationRailDestination(icon: Icon(Icons.pin_drop), label: Text('Checkpoint')),
                NavigationRailDestination(icon: Icon(Icons.qr_code_scanner), label: Text('Scan QR')),
                NavigationRailDestination(icon: Icon(Icons.gavel), label: Text('Regulator')),
              ],
            ),
          Expanded(child: bodyContent),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : BottomNavigationBar(
              currentIndex: _currentTab,
              onTap: _navigateToTab,
              backgroundColor: AppColors.primary,
              selectedItemColor: AppColors.accent, // Distinct Harvest Gold for QR/Nav
              unselectedItemColor: Colors.white70,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                BottomNavigationBarItem(icon: Icon(Icons.inventory_2), label: 'Batches'),
                BottomNavigationBarItem(icon: Icon(Icons.pin_drop), label: 'Checkpoint'),
                BottomNavigationBarItem(icon: Icon(Icons.qr_code_scanner), label: 'Scan QR'),
                BottomNavigationBarItem(icon: Icon(Icons.gavel), label: 'Regulator'),
              ],
            ),
    );
  }

  Widget _buildBatchesTabContent(TraceabilityEngine engine) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registered Supply Batches'),
        actions: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: AppColors.textPrimary,
            ),
            onPressed: () => setState(() => _isCreatingBatch = true),
            icon: const Icon(Icons.add),
            label: const Text('New Batch', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: engine.batches.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textMuted),
                  const SizedBox(height: 16),
                  const Text('No batches registered yet.', style: TextStyle(color: AppColors.textMuted, fontSize: 16)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() => _isCreatingBatch = true),
                    child: const Text('+ Create First Batch'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: engine.batches.length,
              itemBuilder: (context, index) {
                final batch = engine.batches[index];
                return BatchCard(
                  batch: batch,
                  onTap: () => _openBatchDetail(batch.id),
                );
              },
            ),
    );
  }
}
