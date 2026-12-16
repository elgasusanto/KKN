import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class _AnorganikLog {
  final String timestamp;
  final String month;
  final String location;
  final String officer;
  final String category;
  final double weightKg;

  const _AnorganikLog({
    required this.timestamp,
    required this.month,
    required this.location,
    required this.officer,
    required this.category,
    required this.weightKg,
  });
}

class AnorganikScreen extends StatefulWidget {
  const AnorganikScreen({super.key});

  @override
  State<AnorganikScreen> createState() => _AnorganikScreenState();
}

class _AnorganikScreenState extends State<AnorganikScreen> {
  final List<String> _months = const ['Okt 2026', 'Nov 2026', 'Des 2026'];
  final List<String> _filters = const [
    'Semua',
    'Bank Sampah KKN',
    'Tempat Penampungan',
    'Plastik & Botol',
    'Kardus & Kertas',
    'Kaleng & Logam',
  ];

  String _selectedMonth = 'Des 2026';
  String _selectedFilter = 'Semua';
  int? _selectedBarIndex;

  final Map<
      String,
      ({
        String today,
        String dailyAvg,
        String monthTotal,
        String monthlyAvg,
        List<double> bars,
        List<String> labels,
      })> _metricsByMonth = const {
    'Okt 2026': (
      today: '10,2',
      dailyAvg: '8,4',
      monthTotal: '168',
      monthlyAvg: '185',
      bars: [34, 52, 40, 29, 64, 48, 38, 27, 35, 58],
      labels: [
        '02 Okt',
        '05 Okt',
        '08 Okt',
        '11 Okt',
        '14 Okt',
        '17 Okt',
        '20 Okt',
        '23 Okt',
        '26 Okt',
        '29 Okt',
      ],
    ),
    'Nov 2026': (
      today: '11,8',
      dailyAvg: '9,1',
      monthTotal: '182',
      monthlyAvg: '198',
      bars: [30, 58, 45, 33, 70, 54, 42, 31, 39, 62],
      labels: [
        '03 Nov',
        '06 Nov',
        '09 Nov',
        '12 Nov',
        '15 Nov',
        '18 Nov',
        '21 Nov',
        '24 Nov',
        '27 Nov',
        '30 Nov',
      ],
    ),
    'Des 2026': (
      today: '12,5',
      dailyAvg: '9,8',
      monthTotal: '196',
      monthlyAvg: '210',
      bars: [26, 62, 46, 34, 74, 57, 45, 33, 41, 66],
      labels: [
        '02 Des',
        '04 Des',
        '06 Des',
        '08 Des',
        '10 Des',
        '12 Des',
        '14 Des',
        '16 Des',
        '18 Des',
        '20 Des',
      ],
    ),
  };

  final List<_AnorganikLog> _logs = const [
    _AnorganikLog(
      timestamp: '14 Des 2026 · 08:30',
      month: 'Des 2026',
      location: 'Bank Sampah KKN',
      officer: 'Petugas A',
      category: 'Plastik & Botol',
      weightKg: 12.5,
    ),
    _AnorganikLog(
      timestamp: '14 Des 2026 · 08:30',
      month: 'Des 2026',
      location: 'Bank Sampah KKN',
      officer: 'Petugas A',
      category: 'Kardus & Kertas',
      weightKg: 12.5,
    ),
    _AnorganikLog(
      timestamp: '14 Des 2026 · 08:30',
      month: 'Des 2026',
      location: 'Bank Sampah KKN',
      officer: 'Petugas A',
      category: 'Kaleng & Logam',
      weightKg: 12.5,
    ),
    _AnorganikLog(
      timestamp: '11 Des 2026 · 09:15',
      month: 'Des 2026',
      location: 'Tempat Penampungan',
      officer: 'Petugas B',
      category: 'Plastik & Botol',
      weightKg: 9.4,
    ),
    _AnorganikLog(
      timestamp: '22 Nov 2026 · 08:45',
      month: 'Nov 2026',
      location: 'Bank Sampah KKN',
      officer: 'Petugas A',
      category: 'Kardus & Kertas',
      weightKg: 14.2,
    ),
    _AnorganikLog(
      timestamp: '15 Okt 2026 · 09:00',
      month: 'Okt 2026',
      location: 'Tempat Penampungan',
      officer: 'Petugas B',
      category: 'Kaleng & Logam',
      weightKg: 10.8,
    ),
  ];

  String _fmtComma(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  List<_AnorganikLog> get _filteredLogs {
    return _logs.where((item) {
      if (_selectedFilter == 'Semua') return true;
      return item.location == _selectedFilter || item.category == _selectedFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final data = _metricsByMonth[_selectedMonth] ?? _metricsByMonth['Des 2026']!;
    final bars = data.bars;
    final labels = data.labels;
    final activeIdx = _selectedBarIndex ?? (bars.length - 1);
    final maxVal = bars.reduce((a, b) => a > b ? a : b);
    final activeKg = _fmtComma(bars[activeIdx] / 5);
    final items = _filteredLogs;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Monitoring Anorganik', style: AppTextStyles.pageTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tempat Penampungan / Bank Sampah KKN',
                  style: AppTextStyles.labelCaps.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final m in _months) ...[
                      _UiPill(
                        label: m,
                        selected: _selectedMonth == m,
                        onTap: () {
                          setState(() {
                            _selectedMonth = m;
                            _selectedBarIndex = null;
                          });
                        },
                      ),
                      if (m != _months.last) const SizedBox(width: 8),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _UiMetricBox(
                        label: 'BERAT HARI INI',
                        value: data.today,
                        unit: 'kg',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _UiMetricBox(
                        label: 'RATA-RATA / HARI',
                        value: data.dailyAvg,
                        unit: 'kg/hari',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _UiMetricBox(
                        label: 'TOTAL BULAN INI',
                        value: data.monthTotal,
                        unit: 'kg',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _UiMetricBox(
                        label: 'RATA-RATA / BULAN',
                        value: data.monthlyAvg,
                        unit: 'kg/bln',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text('Berat Harian (kg)', style: AppTextStyles.sectionTitle),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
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
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(bars.length, (i) {
                      final ratio =
                          maxVal <= 0 ? 0.0 : (bars[i] / maxVal).clamp(0.12, 1.0);
                      final selected = i == activeIdx;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedBarIndex = i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 140),
                                height: ratio * 110,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.primaryLight,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primaryDark
                                        : AppColors.primary.withValues(alpha: 0.35),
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
                const SizedBox(height: 8),
                Text(
                  'label sumbu-X · ${labels[activeIdx]} ($activeKg kg)',
                  style: AppTextStyles.caption,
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
                  'Riwayat Penimbangan $_selectedMonth',
                  style: AppTextStyles.sectionTitle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text('Filter: lokasi / kategori', style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final f in _filters) ...[
                  _UiPill(
                    label: f,
                    selected: _selectedFilter == f,
                    onTap: () => setState(() => _selectedFilter = f),
                  ),
                  if (f != _filters.last) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...items.map(
            (log) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            log.timestamp,
                            style: AppTextStyles.labelCaps.copyWith(
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${log.location} oleh ${log.officer}',
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(log.category, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_fmtComma(log.weightKg)} kg',
                        style: AppTextStyles.badge.copyWith(
                          color: AppColors.primaryDark,
                        ),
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
  }
}

class _UiMetricBox extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _UiMetricBox({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.labelCaps),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: AppTextStyles.metricMedium),
              const SizedBox(width: 4),
              Text(unit, style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}

class _UiPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _UiPill({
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
