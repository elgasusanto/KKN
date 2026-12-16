import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/capacity_gauge.dart';
import '../../../core/widgets/status_badge.dart';

class OrganikDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? pointData;
  final VoidCallback? onBack;

  const OrganikDetailScreen({
    super.key,
    this.pointData,
    this.onBack,
  });

  @override
  State<OrganikDetailScreen> createState() => _OrganikDetailScreenState();
}

class _OrganikDetailScreenState extends State<OrganikDetailScreen> {
  String _selectedRange = '24 j';
  int? _selectedLineIndex;
  int? _selectedBarIndex;
  bool _pinFocused = false;

  String get _title {
    final raw = widget.pointData?['title']?.toString().trim();
    if (raw != null && raw.isNotEmpty) {
      return raw.replaceAll('Bilik Komposter ', 'Bilik ');
    }
    return 'Bilik #2 · Blok A';
  }

  String get _categoryLabel {
    final raw = widget.pointData?['categoryLabel']?.toString().trim();
    if (raw != null && raw.isNotEmpty) {
      return raw.split('·').first.trim().toUpperCase();
    }
    return 'TEMPAT PENAMPUNGAN';
  }

  double get _capacityPercent {
    final raw = widget.pointData?['capacityPercent'];
    if (raw is num) return raw.toDouble().clamp(0, 100);
    return 78;
  }

  int get _heightCm {
    final raw = widget.pointData?['heightCm'];
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    return 94;
  }

  int get _maxHeightCm {
    final raw = widget.pointData?['maxHeightCm'];
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    return 120;
  }

  String get _weightText {
    final raw = widget.pointData?['weightText']?.toString().trim();
    if (raw != null && raw.isNotEmpty) {
      return raw.replaceAll('.', ',');
    }
    return '61,0 kg';
  }

  String get _updatedText {
    final raw = widget.pointData?['updatedAtText']?.toString().trim();
    if (raw != null && raw.isNotEmpty) {
      final first = raw.split('·').first.trim();
      return first.replaceAll('dtk', 'detik');
    }
    return 'Diperbarui 5 detik lalu';
  }

  MonitoringStatus get _status {
    final raw = widget.pointData?['status'];
    if (raw is MonitoringStatus) return raw;
    if (_capacityPercent <= 10) return MonitoringStatus.empty;
    if (_capacityPercent < 70) return MonitoringStatus.available;
    if (_capacityPercent < 90) return MonitoringStatus.warning;
    return MonitoringStatus.full;
  }

  List<double> get _lineSeries {
    switch (_selectedRange) {
      case '7 hr':
        return const [36, 48, 42, 64, 58, 74, 69, 82];
      case '30 hr':
        return const [24, 38, 33, 52, 49, 66, 61, 78];
      default:
        return const [28, 45, 37, 62, 54, 73, 66, 84];
    }
  }

  List<String> get _lineLabels {
    switch (_selectedRange) {
      case '7 hr':
        return const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min', 'Kini'];
      case '30 hr':
        return const ['H1', 'H5', 'H10', 'H15', 'H20', 'H25', 'H28', 'Kini'];
      default:
        return const ['00:00', '03:00', '06:00', '09:00', '12:00', '15:00', '18:00', '21:00'];
    }
  }

  List<double> get _barSeries {
    switch (_selectedRange) {
      case '7 hr':
        return const [26, 60, 44, 34, 68, 52, 41, 30, 36, 64];
      case '30 hr':
        return const [18, 48, 39, 28, 59, 47, 36, 25, 33, 55];
      default:
        return const [22, 56, 42, 30, 65, 50, 39, 27, 34, 61];
    }
  }

  List<String> get _barLabels {
    switch (_selectedRange) {
      case '7 hr':
        return const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min', 'K1', 'K2', 'Kini'];
      case '30 hr':
        return const ['T1', 'T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'T8', 'T9', 'T10'];
      default:
        return const ['02j', '04j', '06j', '08j', '10j', '12j', '14j', '16j', '18j', '20j'];
    }
  }

  void _handleBack(BuildContext context) {
    if (widget.onBack != null) {
      widget.onBack!();
    } else if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  void _openFullLogSheet(BuildContext context) {
    final logs = [
      ('Baru saja', 'Kapasitas ${_capacityPercent.toStringAsFixed(0)}% · Berat $_weightText'),
      ('15 mnt lalu', 'Ketinggian $_heightCm / $_maxHeightCm cm · Sensor IoT aktif'),
      ('1 jam lalu', 'Pemantauan rutin pengomposan berjalan normal'),
      ('3 jam lalu', 'Penambahan sampah organik tercatat oleh sensor'),
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Log Lengkap · $_title',
                      style: AppTextStyles.sectionTitle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...logs.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.$1, style: AppTextStyles.labelCaps),
                        const SizedBox(height: 3),
                        Text(
                          entry.$2,
                          style: AppTextStyles.bodyMuted.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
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

  @override
  Widget build(BuildContext context) {
    final lineValues = _lineSeries;
    final lineLabels = _lineLabels;
    final barValues = _barSeries;
    final barLabels = _barLabels;

    final activeLineIdx = _selectedLineIndex ?? (lineValues.length - 1);
    final activeBarIdx = _selectedBarIndex ?? (barValues.length - 1);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => _handleBack(context),
        ),
        title: Text(_title),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outline),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryDark.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _categoryLabel,
                        style: AppTextStyles.labelCaps,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(status: _status),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CapacityGauge(
                      percentage: _capacityPercent,
                      subtitle: 'Ketinggian $_heightCm / $_maxHeightCm cm',
                      size: 124,
                      strokeWidth: 11,
                    ),
                    const SizedBox(width: 18),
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
                            _weightText,
                            style: AppTextStyles.metricLarge,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Sumber: Sensor IoT',
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _updatedText,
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
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Riwayat Kapasitas',
                  style: AppTextStyles.sectionTitle,
                ),
              ),
              Row(
                children: [
                  for (final range in const ['24 j', '7 hr', '30 hr']) ...[
                    _RangePill(
                      label: range,
                      selected: _selectedRange == range,
                      onTap: () {
                        setState(() {
                          _selectedRange = range;
                          _selectedLineIndex = null;
                          _selectedBarIndex = null;
                        });
                      },
                    ),
                    if (range != '30 hr') const SizedBox(width: 6),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 146,
                  width: double.infinity,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return GestureDetector(
                        onTapDown: (details) {
                          if (lineValues.length <= 1) return;
                          final usableW = constraints.maxWidth - 20;
                          final dx = (details.localPosition.dx - 10)
                              .clamp(0.0, usableW);
                          final step = usableW / (lineValues.length - 1);
                          final idx = (dx / step)
                              .round()
                              .clamp(0, lineValues.length - 1);
                          setState(() => _selectedLineIndex = idx);
                        },
                        child: CustomPaint(
                          painter: _CapacityLineChartPainter(
                            values: lineValues,
                            selectedIndex: activeLineIdx,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'label sumbu-X · ${lineLabels[activeLineIdx]} (${lineValues[activeLineIdx].toStringAsFixed(0)}%)',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Berat (kg) per waktu',
            style: AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 132,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(barValues.length, (i) {
                      final maxVal = barValues.reduce(
                        (a, b) => a > b ? a : b,
                      );
                      final ratio = maxVal <= 0
                          ? 0.0
                          : (barValues[i] / maxVal).clamp(0.08, 1.0);
                      final isSelected = i == activeBarIdx;

                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedBarIndex = i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                height: ratio * 108,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.textMuted.withValues(alpha: 0.75),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'label sumbu-X · ${barLabels[activeBarIdx]} (${barValues[activeBarIdx].toStringAsFixed(1).replaceAll('.', ',')} kg)',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Lokasi Titik',
            style: AppTextStyles.sectionTitle,
          ),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => setState(() => _pinFocused = !_pinFocused),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _pinFocused ? AppColors.primaryLight : AppColors.surfaceSoft,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _pinFocused ? AppColors.primary : AppColors.outline,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _MiniMapGridPainter(),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: _pinFocused ? 30 : 24,
                        height: _pinFocused ? 30 : 24,
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _pinFocused
                            ? '[ Mini map + pin · $_title ]'
                            : '[ Mini map + pin ]',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () => _openFullLogSheet(context),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.outline),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Lihat log lengkap',
                    style: AppTextStyles.button.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textPrimary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RangePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RangePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDark : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.outline,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _CapacityLineChartPainter extends CustomPainter {
  final List<double> values;
  final int selectedIndex;

  const _CapacityLineChartPainter({
    required this.values,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const leftPad = 10.0;
    const rightPad = 10.0;
    const topPad = 10.0;
    const bottomPad = 12.0;

    final chartW =
        (size.width - leftPad - rightPad).clamp(1.0, double.infinity);
    final chartH =
        (size.height - topPad - bottomPad).clamp(1.0, double.infinity);

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    for (var i = 0; i < 3; i++) {
      final y = topPad + (chartH / 2) * i;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
    }

    final axisPaint = Paint()
      ..color = AppColors.outline
      ..strokeWidth = 1.2;

    canvas.drawLine(
      Offset(leftPad, topPad),
      Offset(leftPad, topPad + chartH),
      axisPaint,
    );
    canvas.drawLine(
      Offset(leftPad, topPad + chartH),
      Offset(leftPad + chartW, topPad + chartH),
      axisPaint,
    );

    final points = <Offset>[];
    final stepX = values.length > 1 ? chartW / (values.length - 1) : 0.0;

    for (var i = 0; i < values.length; i++) {
      final norm = (values[i] / 100.0).clamp(0.0, 1.0);
      final x = leftPad + stepX * i;
      final y = topPad + chartH * (1.0 - norm);
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }

    final linePaint = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    for (var i = 0; i < points.length; i++) {
      final isSelected = i == selectedIndex;
      final dotPaint = Paint()
        ..color = isSelected ? AppColors.primary : AppColors.primaryDark
        ..style = PaintingStyle.fill;

      canvas.drawCircle(points[i], isSelected ? 5.5 : 4.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CapacityLineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}

class _MiniMapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1.1;

    canvas.drawLine(Offset.zero, Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}