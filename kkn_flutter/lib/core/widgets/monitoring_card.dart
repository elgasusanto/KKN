import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'capacity_gauge.dart';
import 'status_badge.dart';

class MonitoringCard extends StatelessWidget {
  final String categoryLabel;
  final String title;
  final String? subtitle;
  final double? percentage;
  final double? capacityPercent;
  final String? weightText;
  final double? weightKg;
  final String? heightText;
  final dynamic heightCm;
  final num? maxHeightCm;
  final String sourceText;
  final String? updatedText;
  final String? updatedAtText;
  final String? updatedAt;
  final MonitoringStatus? status;
  final String? statusLabel;
  final VoidCallback? onTap;

  const MonitoringCard({
    super.key,
    this.categoryLabel = 'Tempat Penampungan',
    required this.title,
    this.subtitle,
    this.percentage,
    this.capacityPercent,
    this.weightText,
    this.weightKg,
    this.heightText,
    this.heightCm,
    this.maxHeightCm,
    this.sourceText = 'Sumber: Sensor IoT',
    this.updatedText,
    this.updatedAtText,
    this.updatedAt,
    this.status,
    this.statusLabel,
    this.onTap,
  });

  double get _resolvedPercentage => capacityPercent ?? percentage ?? 0;

  MonitoringStatus get _resolvedStatus {
    if (status != null) return status!;
    final p = _resolvedPercentage;
    if (p <= 10) return MonitoringStatus.empty;
    if (p < 70) return MonitoringStatus.available;
    if (p < 90) return MonitoringStatus.warning;
    return MonitoringStatus.full;
  }

  String get _resolvedWeight {
    if (weightText != null) return weightText!;
    if (weightKg != null) return '${weightKg!.toStringAsFixed(1)} kg';
    return '0,0 kg';
  }

  String get _resolvedHeight {
    if (heightText != null) return heightText!;
    if (heightCm != null) {
      if (maxHeightCm != null) {
        return 'Ketinggian $heightCm / $maxHeightCm cm';
      }
      if (heightCm is num) {
        return 'Ketinggian $heightCm cm';
      }
      return 'Ketinggian $heightCm';
    }
    return '';
  }

  String get _resolvedUpdated {
    return updatedText ?? updatedAtText ?? updatedAt ?? 'Baru saja';
  }

  @override
  Widget build(BuildContext context) {
    final badge = StatusBadge(
      status: _resolvedStatus,
      customLabel: statusLabel,
    );
    final heightSub = _resolvedHeight;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      categoryLabel.toUpperCase(),
                      style: AppTextStyles.labelCaps,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  badge,
                ],
              ),
              const SizedBox(height: 6),
              Text(
                title,
                style: AppTextStyles.cardTitle,
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppTextStyles.caption,
                ),
              ],
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CapacityGauge(
                    percentage: _resolvedPercentage,
                    subtitle: heightSub.isEmpty ? null : heightSub,
                    size: 112,
                    strokeWidth: 10,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'BERAT ORGANIK',
                          style: AppTextStyles.labelCaps,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _resolvedWeight,
                          style: AppTextStyles.metricMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          sourceText,
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _resolvedUpdated,
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}