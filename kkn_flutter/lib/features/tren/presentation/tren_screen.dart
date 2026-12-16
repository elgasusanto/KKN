import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class TrenScreen extends StatefulWidget {
  const TrenScreen({super.key});

  @override
  State<TrenScreen> createState() => _TrenScreenState();
}

class _TrenScreenState extends State<TrenScreen> {
  final List<String> _tabs = const ['Organik', 'Anorganik', 'RT/RW'];
  final List<String> _sources = const ['Semua', 'Penampungan', 'Warga'];
  final List<String> _points = const [
    'Semua Titik',
    'Bilik #2 · Blok A',
    'Bilik #4 · Blok A',
    'Titik Warga 01',
  ];

  String _activeTab = 'Organik';
  String _selectedSource = 'Semua';
  String _selectedPoint = 'Semua Titik';

  List<double> get _lineSeries {
    if (_activeTab == 'Anorganik') {
      return const [32, 46, 40, 58, 53, 69, 64, 76];
    }
    if (_activeTab == 'RT/RW') {
      return const [40, 52, 49, 66, 61, 78, 73, 85];
    }
    return const [28, 45, 37, 62, 54, 73, 66, 84];
  }

  List<double> get _barSeries {
    if (_activeTab == 'Anorganik') {
      return const [24, 52, 38, 30, 62, 48, 36, 28, 35, 58];
    }
    if (_activeTab == 'RT/RW') {
      return const [30, 64, 48, 36, 70, 56, 44, 32, 40, 65];
    }
    return const [22, 56, 42, 30, 65, 50, 39, 27, 34, 61];
  }

  ({String avgCap, String peak, String totalWeight, String insight}) get _summary {
    if (_activeTab == 'Anorganik') {
      return (
        avgCap: '64%',
        peak: '84%',
        totalWeight: '196 kg',
        insight:
            'Penimbangan anorganik tertinggi terjadi pada pertengahan bulan di Bank Sampah KKN.',
      );
    }
    if (_activeTab == 'RT/RW') {
      return (
        avgCap: '71%',
        peak: '96%',
        totalWeight: '153 kg',
        insight:
            'Titik lingkungan warga RT 01 dan RT 03 mencapai kapasitas tinggi lebih cepat pada akhir pekan.',
      );
    }
    return (
      avgCap: '57%',
      peak: '92%',
      totalWeight: '128 kg',
      insight:
          'Kapasitas organik meningkat bertahap pada jam puncak; beberapa bilik sudah mendekati penuh.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final lineVals = _lineSeries;
    final barVals = _barSeries;
    final maxBar = barVals.reduce((a, b) => a > b ? a : b);
    final sum = _summary;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Tren', style: AppTextStyles.pageTitle),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            child: Column(
              children: [
                Row(
                  children: _tabs.map((tab) {
                    final active = _activeTab == tab;
                    return Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _activeTab = tab),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: active
                                    ? AppColors.primary
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            tab,
                            style: AppTextStyles.body.copyWith(
                              color: active
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              fontWeight:
                                  active ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const Divider(height: 1, color: AppColors.outline),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final src in _sources) ...[
                        _TrenChip(
                          label: src,
                          selected: _selectedSource == src,
                          onTap: () => setState(() => _selectedSource = src),
                        ),
                        if (src != _sources.last) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: _selectedPoint,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(
                      Icons.tune_rounded,
                      color: AppColors.textSecondary,
                      size: 20,
                    ),
                  ),
                  items: _points
                      .map(
                        (p) => DropdownMenuItem<String>(
                          value: p,
                          child: Text(p, style: AppTextStyles.body),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedPoint = val);
                  },
                ),
                const SizedBox(height: 18),
                Text(
                  'Tren Kapasitas Titik Komposter',
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 132,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _TrenLinePainter(values: lineVals),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'label sumbu-X · $_selectedPoint ($_activeTab)',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text('Berat Organik (kg)', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 118,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: List.generate(barVals.length, (i) {
                            final ratio = maxBar <= 0
                                ? 0.0
                                : (barVals[i] / maxBar).clamp(0.12, 1.0);
                            return Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 3),
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    height: ratio * 98,
                                    decoration: BoxDecoration(
                                      color: i == barVals.length - 1
                                          ? AppColors.primary
                                          : AppColors.primaryLight,
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(6),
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
                        'label sumbu-X · $_selectedSource',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text('Ringkasan', style: AppTextStyles.sectionTitle),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _TrenStatTile(
                        label: 'RATA2 KAP.',
                        value: sum.avgCap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TrenStatTile(
                        label: 'PUNCAK',
                        value: sum.peak,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _TrenStatTile(
                        label: 'TOTAL BERAT',
                        value: sum.totalWeight,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TEMUAN',
                        style: AppTextStyles.labelCaps.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(sum.insight, style: AppTextStyles.body),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrenChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TrenChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.outline,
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

class _TrenStatTile extends StatelessWidget {
  final String label;
  final String value;

  const _TrenStatTile({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.labelCaps),
          const SizedBox(height: 6),
          Text(value, style: AppTextStyles.metricMedium),
        ],
      ),
    );
  }
}

class _TrenLinePainter extends CustomPainter {
  final List<double> values;

  const _TrenLinePainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    for (var i = 0; i < 3; i++) {
      final y = 8 + ((size.height - 16) / 2) * i;
      canvas.drawLine(Offset(8, y), Offset(size.width - 8, y), gridPaint);
    }

    final w = (size.width - 16).clamp(1.0, double.infinity);
    final h = (size.height - 16).clamp(1.0, double.infinity);
    final step = values.length > 1 ? w / (values.length - 1) : 0.0;

    final pts = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final norm = (values[i] / 100.0).clamp(0.0, 1.0);
      pts.add(Offset(8 + step * i, 8 + h * (1.0 - norm)));
    }

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      path.lineTo(pts[i].dx, pts[i].dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.primary
        ..strokeWidth = 2.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    for (final p in pts) {
      canvas.drawCircle(p, 4, Paint()..color = AppColors.primaryDark);
    }
  }

  @override
  bool shouldRepaint(covariant _TrenLinePainter oldDelegate) =>
      oldDelegate.values != values;
}
