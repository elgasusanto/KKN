import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CapacityGauge extends StatelessWidget {
  const CapacityGauge({
    super.key,
    required this.percentage,
    this.heightCm,
    this.maxHeightCm,
    this.size = 132,
    this.strokeWidth = 10,
    this.showHeightLabel = true,
  });

  final double percentage;
  final double? heightCm;
  final double? maxHeightCm;
  final double size;
  final double strokeWidth;
  final bool showHeightLabel;

  double get _clampedPercent => percentage.clamp(0, 100) / 100.0;

  int get _roundedPercent => percentage.clamp(0, 100).round();

  Color get _activeColor {
    if (percentage >= 85) {
      return AppColors.statusFullFg;
    }
    if (percentage >= 65) {
      return AppColors.statusWarningFg;
    }
    if (percentage <= 5) {
      return AppColors.statusEmptyFg;
    }
    return AppColors.statusAvailableFg;
  }

  String? get _heightText {
    if (!showHeightLabel || heightCm == null) return null;
    final hStr = _formatNumber(heightCm!);
    if (maxHeightCm != null) {
      final maxStr = _formatNumber(maxHeightCm!);
      return 'Ketinggian $hStr / $maxStr cm';
    }
    return 'Ketinggian $hStr cm';
  }

  String _formatNumber(double value) {
    if (value % 1 == 0) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1).replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    final gaugeHeight = (size * 0.62).clamp(64.0, 140.0);
    final infoText = _heightText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: gaugeHeight,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _clampedPercent),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) {
              return CustomPaint(
                painter: _SemiCircleGaugePainter(
                  progress: animatedValue,
                  activeColor: _activeColor,
                  trackColor: AppColors.surfaceVariant,
                  strokeWidth: strokeWidth,
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: strokeWidth * 0.35),
                    child: Text(
                      '$_roundedPercent%',
                      style: AppTextStyles.metricMedium.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (infoText != null) ...[
          const SizedBox(height: 6),
          Text(
            infoText,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _SemiCircleGaugePainter extends CustomPainter {
  _SemiCircleGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width / 2, size.height) - (strokeWidth / 2);
    final center = Offset(size.width / 2, size.height - (strokeWidth / 4));
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    if (progress > 0) {
      final activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, math.pi, math.pi * progress, false, activePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SemiCircleGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
