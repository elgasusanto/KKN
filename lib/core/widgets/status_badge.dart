import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum MonitoringStatus {
  empty,
  available,
  warning,
  full,
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.customLabel,
  });

  final MonitoringStatus status;
  final String? customLabel;

  String get _label {
    if (customLabel != null && customLabel!.isNotEmpty) {
      return customLabel!;
    }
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

  Color get _bgColor {
    switch (status) {
      case MonitoringStatus.empty:
        return AppColors.statusEmptyBg;
      case MonitoringStatus.available:
        return AppColors.statusAvailableBg;
      case MonitoringStatus.warning:
        return AppColors.statusWarningBg;
      case MonitoringStatus.full:
        return AppColors.statusFullBg;
    }
  }

  Color get _fgColor {
    switch (status) {
      case MonitoringStatus.empty:
        return AppColors.statusEmptyFg;
      case MonitoringStatus.available:
        return AppColors.statusAvailableFg;
      case MonitoringStatus.warning:
        return AppColors.statusWarningFg;
      case MonitoringStatus.full:
        return AppColors.statusFullFg;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: _fgColor.withValues(alpha: 0.22),
        ),
      ),
      child: Text(
        _label,
        style: AppTextStyles.badge.copyWith(color: _fgColor),
      ),
    );
  }
}
