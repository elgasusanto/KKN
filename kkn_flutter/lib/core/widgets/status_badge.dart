import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum MonitoringStatus {
  empty,
  available,
  warning,
  full,
}

typedef CapacityStatus = MonitoringStatus;

class StatusBadge extends StatelessWidget {
  final MonitoringStatus status;
  final String? customLabel;

  const StatusBadge({
    super.key,
    required this.status,
    this.customLabel,
  });

  factory StatusBadge.fromPercentage(double percentage) {
    if (percentage <= 10) {
      return const StatusBadge(status: MonitoringStatus.empty);
    } else if (percentage < 70) {
      return const StatusBadge(status: MonitoringStatus.available);
    } else if (percentage < 90) {
      return const StatusBadge(status: MonitoringStatus.warning);
    } else {
      return const StatusBadge(status: MonitoringStatus.full);
    }
  }

  String get _defaultLabel {
    switch (status) {
      case MonitoringStatus.empty:
        return 'Kosong';
      case MonitoringStatus.available:
        return 'Tersedia';
      case MonitoringStatus.warning:
        return 'Hampir Penuh';
      case MonitoringStatus.full:
        return 'Penuh';
    }
  }

  Color get _foregroundColor {
    switch (status) {
      case MonitoringStatus.empty:
      case MonitoringStatus.available:
        return AppColors.statusSafe;
      case MonitoringStatus.warning:
        return AppColors.statusWarning;
      case MonitoringStatus.full:
        return AppColors.statusDanger;
    }
  }

  Color get _backgroundColor {
    switch (status) {
      case MonitoringStatus.empty:
      case MonitoringStatus.available:
        return AppColors.statusSafeBg;
      case MonitoringStatus.warning:
        return AppColors.statusWarningBg;
      case MonitoringStatus.full:
        return AppColors.statusDangerBg;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _foregroundColor.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: _foregroundColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            customLabel ?? _defaultLabel,
            style: AppTextStyles.badge.copyWith(color: _foregroundColor),
          ),
        ],
      ),
    );
  }
}