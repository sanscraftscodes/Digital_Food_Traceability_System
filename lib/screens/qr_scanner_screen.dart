import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/traceability_engine.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

class QrScannerScreen extends StatefulWidget {
  final Function(String batchId) onOpenBatchDetail;

  const QrScannerScreen({
    super.key,
    required this.onOpenBatchDetail,
  });

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final _inputController = TextEditingController(text: 'TC-2026-0004');
  MobileScannerController? _scannerController;

  PermissionStatus _cameraPermissionStatus = PermissionStatus.denied;
  bool _isCheckingPermission = true;
  bool _hasScanned = false;
  QRVerificationResult? _lastResult;

  @override
  void initState() {
    super.initState();
    _checkAndRequestPermission();
  }

  Future<void> _checkAndRequestPermission() async {
    setState(() => _isCheckingPermission = true);
    final status = await Permission.camera.status;

    if (status.isGranted) {
      _initScanner();
      setState(() {
        _cameraPermissionStatus = PermissionStatus.granted;
        _isCheckingPermission = false;
      });
    } else {
      final requested = await Permission.camera.request();
      if (requested.isGranted) {
        _initScanner();
      }
      setState(() {
        _cameraPermissionStatus = requested;
        _isCheckingPermission = false;
      });
    }
  }

  void _initScanner() {
    _scannerController ??= MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      torchEnabled: false,
    );
  }

  @override
  void dispose() {
    _scannerController?.dispose();
    _inputController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;

    final List<Barcode> barcodes = capture.barcodes;
    for (final barcode in barcodes) {
      final rawValue = barcode.rawValue;
      if (rawValue != null && rawValue.isNotEmpty) {
        setState(() {
          _hasScanned = true;
          _inputController.text = rawValue;
        });

        final engine = Provider.of<TraceabilityEngine>(context, listen: false);
        final result = engine.verifyQR(rawValue);

        setState(() {
          _lastResult = result;
        });

        _scannerController?.stop();
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final engine = Provider.of<TraceabilityEngine>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Scanner & Verification'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _hasScanned = false;
                _lastResult = null;
              });
              _scannerController?.start();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Camera Scanner View Container
            Container(
              height: 240,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary, width: 2),
              ),
              child: _buildCameraContent(),
            ),
            const SizedBox(height: 16),

            // Quick Code Simulator Bar
            const Text(
              'QUICK SELECT BATCH CODE',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: engine.batches.map((b) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6.0),
                    child: ActionChip(
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.cardBorder),
                      label: Text(b.id, style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: AppColors.textPrimary)),
                      onPressed: () {
                        setState(() {
                          _inputController.text = b.id;
                          _lastResult = engine.verifyQR(b.id);
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            // Text Search Field Fallback
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    decoration: const InputDecoration(
                      hintText: 'Enter Batch ID (e.g. TC-2026-0001)',
                      prefixIcon: Icon(Icons.qr_code),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _lastResult = engine.verifyQR(_inputController.text.trim());
                    });
                  },
                  child: const Text('Lookup'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Verification Result Display Card
            if (_lastResult != null) _buildResultCard(_lastResult!),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraContent() {
    if (_isCheckingPermission) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 10),
            Text('Accessing Camera...', style: TextStyle(color: Colors.white, fontSize: 13)),
          ],
        ),
      );
    }

    if (_cameraPermissionStatus.isPermanentlyDenied) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.videocam_off, color: AppColors.danger, size: 40),
              const SizedBox(height: 8),
              const Text(
                'Camera access is disabled.',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 4),
              const Text(
                'Please enable camera permission in Android Settings.',
                style: TextStyle(color: Colors.white70, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => openAppSettings(),
                icon: const Icon(Icons.settings, size: 16),
                label: const Text('Open Settings'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_cameraPermissionStatus.isGranted) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.camera_alt, color: AppColors.accent, size: 40),
              const SizedBox(height: 8),
              const Text(
                'Camera permission is required to scan TraceChain batch QR codes.',
                style: TextStyle(color: Colors.white, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: AppColors.textPrimary),
                onPressed: _checkAndRequestPermission,
                icon: const Icon(Icons.security, size: 16),
                label: const Text('Grant Camera Permission'),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        MobileScanner(
          controller: _scannerController,
          onDetect: _onDetect,
        ),
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.accent, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        Positioned(
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Align TraceChain QR in Frame',
              style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard(QRVerificationResult res) {
    if (res.status == 'NOT_FOUND') {
      return Card(
        color: AppColors.surface,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: AppColors.warning, size: 40),
              const SizedBox(height: 8),
              Text(
                res.message,
                style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final isRecalled = res.status == 'RECALLED';
    final batch = res.batch!;

    return Card(
      color: isRecalled ? AppColors.danger.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isRecalled ? AppColors.danger : AppColors.primary,
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isRecalled ? Icons.cancel : Icons.check_circle,
                  color: isRecalled ? AppColors.danger : AppColors.primary,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isRecalled ? '🔴 RECALLED — DO NOT CONSUME' : '✓ VERIFIED SAFE PRODUCT',
                        style: TextStyle(
                          color: isRecalled ? AppColors.danger : AppColors.primary,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        isRecalled ? 'Active safety hazard notice' : 'Supply chain history verified',
                        style: TextStyle(
                          color: isRecalled ? AppColors.danger : AppColors.primary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      batch.product,
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Batch ID: ${batch.id}',
                      style: const TextStyle(color: AppColors.textSecondary, fontFamily: 'monospace', fontSize: 13),
                    ),
                  ],
                ),
                StatusBadge(status: batch.status),
              ],
            ),
            const SizedBox(height: 12),

            _detailRow(Icons.scale, 'Current Available Quantity', '${batch.quantity} ${batch.unit}'),
            const SizedBox(height: 6),
            _detailRow(Icons.agriculture, 'Origin Farm', batch.origin),
            const SizedBox(height: 6),
            _detailRow(Icons.business, 'Current Custodian', batch.currentOwnerOrg),
            const SizedBox(height: 6),
            _detailRow(Icons.history, 'Verified Checkpoints', '${res.checkpoints.length} recorded events'),

            if (isRecalled && res.recallInfo != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.danger),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RECALL NOTICE DETAILS:',
                      style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold, fontSize: 11),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Reason: ${res.recallInfo!.reason}',
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => widget.onOpenBatchDetail(batch.id),
                icon: const Icon(Icons.timeline),
                label: const Text('View Full Journey & Record Checkpoint'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String val) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.secondary),
        const SizedBox(width: 6),
        Text('$label: ', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        Expanded(
          child: Text(
            val,
            style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 12),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
