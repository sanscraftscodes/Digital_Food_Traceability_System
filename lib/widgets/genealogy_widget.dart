import 'package:flutter/material.dart';
import '../models/batch.dart';
import '../services/traceability_engine.dart';
import '../theme/app_theme.dart';
import 'status_badge.dart';

class GenealogyWidget extends StatelessWidget {
  final Batch currentBatch;
  final TraceabilityEngine engine;
  final Function(String batchId) onSelectBatch;

  const GenealogyWidget({
    super.key,
    required this.currentBatch,
    required this.engine,
    required this.onSelectBatch,
  });

  @override
  Widget build(BuildContext context) {
    final parents = engine.getParents(currentBatch.id);
    final children = engine.getChildren(currentBatch.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Parent Nodes Section
        if (parents.isNotEmpty) ...[
          const Text(
            'PARENT ANCESTORS (Backward Origin)',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: parents.map((p) => _buildNodeCard(p, isCurrent: false)).toList(),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Icon(Icons.arrow_downward, color: AppColors.primary, size: 24),
          ),
        ],

        // Current Focus Batch Node
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.2),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'FOCUS BATCH: ${currentBatch.id}',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'monospace',
                    ),
                  ),
                  StatusBadge(status: currentBatch.status),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    currentBatch.product,
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
                  ),
                  Text(
                    '${currentBatch.quantity} ${currentBatch.unit}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Child Nodes Section
        if (children.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Icon(Icons.arrow_downward, color: AppColors.secondary, size: 24),
          ),
          const Text(
            'CHILD DESCENDANTS (Forward Impact)',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: children.map((c) => _buildNodeCard(c, isCurrent: false)).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildNodeCard(Batch b, {required bool isCurrent}) {
    final isRecalled = b.status == 'RECALLED';
    return InkWell(
      onTap: () => onSelectBatch(b.id),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isRecalled ? AppColors.danger.withValues(alpha: 0.15) : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isRecalled ? AppColors.danger : AppColors.cardBorder,
            width: isRecalled ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isRecalled ? Icons.cancel : Icons.inventory_2,
              color: isRecalled ? AppColors.danger : AppColors.secondary,
              size: 18,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  b.id,
                  style: TextStyle(
                    color: isRecalled ? AppColors.danger : AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'monospace',
                  ),
                ),
                Text(
                  '${b.product} (${b.quantity} ${b.unit})',
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
