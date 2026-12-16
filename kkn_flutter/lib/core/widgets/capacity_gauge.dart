import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class CapacityGauge extends StatelessWidget {
  final double percentage;
  final String? subtitle;
  final double size;
  final double strokeWidth;

  const CapacityGauge({
    super.key,
    required this.percentage,
    this.subtitle,
    this.size = 148,
    this.strokeWidth = 12,
  });

  double get _clampedPercentage => percentage.clamp(0, 100);

  Color get _activeColor {
    if (_clampedPercentage >= 90) {
      return AppColors.statusDanger;
    } else if (_clampedPercentage >= 70) {
      return AppColors.statusWarning;
    } else {
      return AppColors.statusSafe;
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _clampedPercentage / 100.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size * 0.62,
          child: CustomPaint(
            painter: _SemiCircleGaugePainter(
              progress: progress,
              activeColor: _activeColor,
              trackColor: AppColors.surfaceSoft,
              strokeWidth: strokeWidth,
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: strokeWidth * 0.2),
                child: Text(
                  '${_clampedPercentage.toStringAsFixed(0)}%',
                  style: AppTextStyles.metricLarge.copyWith(
                    color: _activeColor,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _SemiCircleGaugePainter extends CustomPainter {
  final double progress;
  final Color activeColor;
  final Color trackColor;
  final double strokeWidth;

  _SemiCircleGaugePainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final radius = math.min(size.width / 2, size.height) - (strokeWidth / 2);
    final center = Offset(size.width / 2, size.height - (strokeWidth / 2));
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    if (progress > 0) {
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