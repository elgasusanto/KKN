import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'capacity_gauge.dart';
import 'pressable_button.dart';
import 'status_badge.dart';

class MonitoringCard extends StatelessWidget {
  const MonitoringCard({
    super.key,
    required this.title,
    required this.capacityPercent,
    required this.weightKg,
    required this.updatedAtText,
    this.categoryLabel,
    this.status,
    this.heightCm,
    this.maxHeightCm,
    this.sourceLabel = 'Sumber: Sensor IoT',
    this.weightTitle = 'BERAT ORGANIK',
    this.onTap,
  });

  final String title;
  final double capacityPercent;
  final double weightKg;
  final String updatedAtText;
  final String? categoryLabel;
  final MonitoringStatus? status;
  final double? heightCm;
  final double? maxHeightCm;
  final String sourceLabel;
  final String weightTitle;
  final VoidCallback? onTap;

  MonitoringStatus get _resolvedStatus {
    if (status != null) return status!;
    if (capacityPercent >= 85) return MonitoringStatus.full;
    if (capacityPercent >= 65) return MonitoringStatus.warning;
    if (capacityPercent <= 5) return MonitoringStatus.empty;
    return MonitoringStatus.available;
  }

  String _formatDecimal(double value) {
    if (value % 1 == 0) {
      return '${value.toInt()},0';
    }
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    final cardBody = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (categoryLabel != null && categoryLabel!.isNotEmpty) ...[
                      Text(
                        categoryLabel!.toUpperCase(),
                        style: AppTextStyles.label,
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      title,
                      style: AppTextStyles.cardTitle,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: _resolvedStatus),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textMuted,
                  size: 20,
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.surfaceVariant),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CapacityGauge(
                percentage: capacityPercent,
                heightCm: heightCm,
                maxHeightCm: maxHeightCm,
                size: 118,
                strokeWidth: 9,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      weightTitle,
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          _formatDecimal(weightKg),
                          style: AppTextStyles.metricLarge,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'kg',
                          style: AppTextStyles.bodySecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      sourceLabel,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      updatedAtText,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (onTap == null) return cardBody;

    return PressableButton(
      onPressed: onTap,
      borderRadius: 16,
      child: cardBody,
    );
  }
}
