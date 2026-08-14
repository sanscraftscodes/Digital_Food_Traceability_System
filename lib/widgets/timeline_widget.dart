import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/checkpoint.dart';
import '../theme/app_theme.dart';

class TimelineWidget extends StatelessWidget {
  final List<Checkpoint> checkpoints;

  const TimelineWidget({
    super.key,
    required this.checkpoints,
  });

  @override
  Widget build(BuildContext context) {
    if (checkpoints.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Text(
            'No checkpoints recorded yet.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    final timeFormat = DateFormat('dd MMM, HH:mm');

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: checkpoints.length,
      itemBuilder: (context, index) {
        final item = checkpoints[index];
        final isLast = index == checkpoints.length - 1;
        final isActive = isLast;

        IconData nodeIcon;
        Color nodeColor;

        if (item.isExcursion) {
          nodeIcon = Icons.warning;
          nodeColor = AppColors.danger;
        } else if (isActive) {
          nodeColor = AppColors.primary;
          nodeIcon = _iconForType(item.type);
        } else {
          nodeColor = AppColors.secondary;
          nodeIcon = _iconForType(item.type);
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Node indicator & line
              Column(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: nodeColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: nodeColor, width: 2),
                    ),
                    child: Icon(nodeIcon, color: nodeColor, size: 18),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        color: AppColors.cardBorder,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),

              // Expandable Event Card
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: item.isExcursion ? AppColors.danger.withValues(alpha: 0.08) : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: item.isExcursion ? AppColors.danger.withValues(alpha: 0.5) : AppColors.cardBorder,
                      ),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        initiallyExpanded: true,
                        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        childrenPadding: const EdgeInsets.only(left: 14, right: 14, bottom: 12),
                        leading: Icon(nodeIcon, color: nodeColor, size: 20),
                        title: Row(
                          children: [
                            Text(
                              item.type.replaceAll('_', ' '),
                              style: TextStyle(
                                color: item.isExcursion ? AppColors.danger : AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (isActive && !item.isExcursion) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'ACTIVE',
                                  style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Text(
                          '${item.location} • ${timeFormat.format(item.timestamp)}',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                        children: [
                          const Divider(height: 12, color: AppColors.cardBorder),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Recorded Qty: ${item.quantity} kg',
                                style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              if (item.temperature != null)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: item.isExcursion ? AppColors.danger.withValues(alpha: 0.15) : AppColors.secondary.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Temp: ${item.temperature}°C ${item.isExcursion ? "(Excursion Alert!)" : "(Safe)"}',
                                    style: TextStyle(
                                      color: item.isExcursion ? AppColors.danger : AppColors.secondary,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          if (item.notes.isNotEmpty) ...[
                            Text(
                              item.notes,
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontStyle: FontStyle.italic),
                            ),
                            const SizedBox(height: 6),
                          ],
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 13, color: AppColors.textMuted),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Recorded by: ${item.operatorName} (${item.operatorRole} • ${item.organization})',
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11, fontWeight: FontWeight.w500),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'PRODUCTION':
        return Icons.agriculture;
      case 'PROCESSING':
        return Icons.precision_manufacturing;
      case 'QUALITY_CHECK':
        return Icons.verified_user;
      case 'SHIPMENT':
        return Icons.local_shipping;
      case 'RECEIVING':
        return Icons.move_to_inbox;
      case 'RETAIL':
        return Icons.storefront;
      default:
        return Icons.location_on;
    }
  }
}
