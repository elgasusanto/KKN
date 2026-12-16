import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'capacity_gauge.dart';
import 'monitoring_card.dart';
import 'pressable_button.dart';
import 'status_badge.dart';

class _SamplePoint {
  final String category;
  final String title;
  final double percentage;
  final String weight;
  final String height;
  final String updated;

  const _SamplePoint({
    required this.category,
    required this.title,
    required this.percentage,
    required this.weight,
    required this.height,
    required this.updated,
  });
}

class DesignSystemPreviewScreen extends StatefulWidget {
  const DesignSystemPreviewScreen({super.key});

  @override
  State<DesignSystemPreviewScreen> createState() =>
      _DesignSystemPreviewScreenState();
}

class _DesignSystemPreviewScreenState extends State<DesignSystemPreviewScreen> {
  int _selectedFilter = 0;
  bool _isRefreshing = false;

  final List<String> _filters = const [
    'Semua',
    'Tersedia',
    'Hampir Penuh',
    'Penuh',
  ];

  List<_SamplePoint> _points = const [
    _SamplePoint(
      category: 'Tempat Penampungan',
      title: 'Bilik #1 Blok A',
      percentage: 45,
      weight: '38,2 kg',
      height: 'Ketinggian 54 cm',
      updated: 'Diperbarui 5 dtk lalu',
    ),
    _SamplePoint(
      category: 'Tempat Penampungan',
      title: 'Bilik #2 Blok A',
      percentage: 78,
      weight: '61,0 kg',
      height: 'Ketinggian 94 / 120 cm',
      updated: 'Diperbarui 5 dtk lalu',
    ),
    _SamplePoint(
      category: 'Lingkungan Warga',
      title: 'Titik Warga 01',
      percentage: 92,
      weight: '74,5 kg',
      height: 'Ketinggian 110 cm',
      updated: 'Diperbarui 12 dtk lalu',
    ),
  ];

  List<_SamplePoint> get _filteredPoints {
    if (_selectedFilter == 1) {
      return _points.where((p) => p.percentage < 70).toList();
    } else if (_selectedFilter == 2) {
      return _points
          .where((p) => p.percentage >= 70 && p.percentage < 90)
          .toList();
    } else if (_selectedFilter == 3) {
      return _points.where((p) => p.percentage >= 90).toList();
    }
    return _points;
  }

  Future<void> _simulateRefresh() async {
    setState(() => _isRefreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;
    setState(() {
      _isRefreshing = false;
      _points = [
        const _SamplePoint(
          category: 'Tempat Penampungan',
          title: 'Bilik #1 Blok A',
          percentage: 52,
          weight: '42,6 kg',
          height: 'Ketinggian 62 cm',
          updated: 'Diperbarui baru saja',
        ),
        const _SamplePoint(
          category: 'Tempat Penampungan',
          title: 'Bilik #2 Blok A',
          percentage: 81,
          weight: '63,4 kg',
          height: 'Ketinggian 97 / 120 cm',
          updated: 'Diperbarui baru saja',
        ),
        const _SamplePoint(
          category: 'Lingkungan Warga',
          title: 'Titik Warga 01',
          percentage: 92,
          weight: '74,5 kg',
          height: 'Ketinggian 110 cm',
          updated: 'Diperbarui baru saja',
        ),
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredPoints;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Preview UI Komposter'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RINGKASAN KAPASITAS',
                  style: AppTextStyles.labelCaps,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const CapacityGauge(
                      percentage: 72,
                      subtitle: 'Rata-rata titik',
                      size: 120,
                      strokeWidth: 10,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TOTAL BERAT',
                            style: AppTextStyles.labelCaps,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '173,7 kg',
                            style: AppTextStyles.metricLarge,
                          ),
                          const SizedBox(height: 12),
                          const Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              StatusBadge(status: MonitoringStatus.available),
                              StatusBadge(status: MonitoringStatus.warning),
                              StatusBadge(status: MonitoringStatus.full),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = _selectedFilter == index;
                return ChoiceChip(
                  label: Text(_filters[index]),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedFilter = index),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Daftar Titik Monitoring',
                style: AppTextStyles.sectionTitle,
              ),
              Text(
                '${items.length} titik',
                style: AppTextStyles.caption,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MonitoringCard(
                categoryLabel: item.category,
                title: item.title,
                percentage: item.percentage,
                weightText: item.weight,
                heightText: item.height,
                updatedText: item.updated,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Memilih ${item.title} (${item.percentage.toStringAsFixed(0)}%)'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: PressableButton(
                  label: 'Refresh Data',
                  icon: Icons.refresh_rounded,
                  isLoading: _isRefreshing,
                  expand: true,
                  onPressed: _simulateRefresh,
                ),
              ),
              const SizedBox(width: 10),
              PressableButton(
                label: 'Reset',
                variant: PressableButtonVariant.secondary,
                onPressed: () {
                  setState(() {
                    _selectedFilter = 0;
                    _points = const [
                      _SamplePoint(
                        category: 'Tempat Penampungan',
                        title: 'Bilik #1 Blok A',
                        percentage: 45,
                        weight: '38,2 kg',
                        height: 'Ketinggian 54 cm',
                        updated: 'Diperbarui 5 dtk lalu',
                      ),
                      _SamplePoint(
                        category: 'Tempat Penampungan',
                        title: 'Bilik #2 Blok A',
                        percentage: 78,
                        weight: '61,0 kg',
                        height: 'Ketinggian 94 / 120 cm',
                        updated: 'Diperbarui 5 dtk lalu',
                      ),
                      _SamplePoint(
                        category: 'Lingkungan Warga',
                        title: 'Titik Warga 01',
                        percentage: 92,
                        weight: '74,5 kg',
                        height: 'Ketinggian 110 cm',
                        updated: 'Diperbarui 12 dtk lalu',
                      ),
                    ];
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}