import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/capacity_gauge.dart';
import '../../../core/widgets/status_badge.dart';
import 'organik_detail_screen.dart';

class _OrganikPoint {
  final String id;
  final String code;
  final String categoryLabel;
  final String groupType;
  final String title;
  final String locationSubtitle;
  final double capacityPercent;
  final int heightCm;
  final int maxHeightCm;
  final double weightKg;
  final double maxWeightKg;
  final String updatedAtText;
  final MonitoringStatus status;

  const _OrganikPoint({
    required this.id,
    required this.code,
    required this.categoryLabel,
    required this.groupType,
    required this.title,
    required this.locationSubtitle,
    required this.capacityPercent,
    required this.heightCm,
    required this.maxHeightCm,
    required this.weightKg,
    required this.maxWeightKg,
    required this.updatedAtText,
    required this.status,
  });

  _OrganikPoint copyWith({
    double? capacityPercent,
    int? heightCm,
    double? weightKg,
    String? updatedAtText,
    MonitoringStatus? status,
  }) {
    return _OrganikPoint(
      id: id,
      code: code,
      categoryLabel: categoryLabel,
      groupType: groupType,
      title: title,
      locationSubtitle: locationSubtitle,
      capacityPercent: capacityPercent ?? this.capacityPercent,
      heightCm: heightCm ?? this.heightCm,
      maxHeightCm: maxHeightCm,
      weightKg: weightKg ?? this.weightKg,
      maxWeightKg: maxWeightKg,
      updatedAtText: updatedAtText ?? this.updatedAtText,
      status: status ?? this.status,
    );
  }
}

class OrganikScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> pointData)? onOpenDetail;

  const OrganikScreen({
    super.key,
    this.onOpenDetail,
  });

  @override
  State<OrganikScreen> createState() => _OrganikScreenState();
}

class _OrganikScreenState extends State<OrganikScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedGroup = 'Semua';
  String _selectedStatus = 'Semua';
  String _searchQuery = '';
  bool _isLiveIoT = true;
  bool _isRefreshing = false;

  List<_OrganikPoint> _points = [
    const _OrganikPoint(
      id: 'bilik-01',
      code: 'TMP-BILIK-01',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #1 · Blok A',
      locationSubtitle: 'Tempat Penampungan · Blok A · Sekat 1',
      capacityPercent: 45,
      heightCm: 54,
      maxHeightCm: 120,
      weightKg: 38.2,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 5 dtk lalu',
      status: MonitoringStatus.available,
    ),
    const _OrganikPoint(
      id: 'bilik-02',
      code: 'TMP-BILIK-02',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #2 · Blok A',
      locationSubtitle: 'Tempat Penampungan · Blok A · Sekat 2',
      capacityPercent: 78,
      heightCm: 94,
      maxHeightCm: 120,
      weightKg: 61.0,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 5 dtk lalu',
      status: MonitoringStatus.warning,
    ),
    const _OrganikPoint(
      id: 'bilik-03',
      code: 'TMP-BILIK-03',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #3 · Blok A',
      locationSubtitle: 'Tempat Penampungan · Blok A · Sekat 3',
      capacityPercent: 88,
      heightCm: 70,
      maxHeightCm: 80,
      weightKg: 68.4,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 6 dtk lalu',
      status: MonitoringStatus.warning,
    ),
    const _OrganikPoint(
      id: 'bilik-04',
      code: 'TMP-BILIK-04',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #4 · Blok A',
      locationSubtitle: 'Tempat Penampungan · Blok A · Sekat 4',
      capacityPercent: 100,
      heightCm: 80,
      maxHeightCm: 80,
      weightKg: 91.0,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 8 dtk lalu',
      status: MonitoringStatus.full,
    ),
    const _OrganikPoint(
      id: 'bilik-05',
      code: 'TMP-BILIK-05',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #5 · Blok A',
      locationSubtitle: 'Tempat Penampungan · Blok A · Sekat 5',
      capacityPercent: 67,
      heightCm: 53,
      maxHeightCm: 80,
      weightKg: 53.5,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 9 dtk lalu',
      status: MonitoringStatus.warning,
    ),
    const _OrganikPoint(
      id: 'bilik-06',
      code: 'TMP-BILIK-06',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #6 · Blok A',
      locationSubtitle: 'Tempat Penampungan · Blok A · Sekat 6',
      capacityPercent: 5,
      heightCm: 4,
      maxHeightCm: 80,
      weightKg: 2.1,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 9 dtk lalu',
      status: MonitoringStatus.empty,
    ),
    const _OrganikPoint(
      id: 'bilik-07',
      code: 'TMP-BILIK-07',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #7 · Blok B',
      locationSubtitle: 'Tempat Penampungan · Blok B · Sekat 7',
      capacityPercent: 56,
      heightCm: 45,
      maxHeightCm: 80,
      weightKg: 45.0,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 10 dtk lalu',
      status: MonitoringStatus.available,
    ),
    const _OrganikPoint(
      id: 'bilik-08',
      code: 'TMP-BILIK-08',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #8 · Blok B',
      locationSubtitle: 'Tempat Penampungan · Blok B · Sekat 8',
      capacityPercent: 100,
      heightCm: 80,
      maxHeightCm: 80,
      weightKg: 77.4,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 10 dtk lalu',
      status: MonitoringStatus.full,
    ),
    const _OrganikPoint(
      id: 'bilik-09',
      code: 'TMP-BILIK-09',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #9 · Blok B',
      locationSubtitle: 'Tempat Penampungan · Blok B · Sekat 9',
      capacityPercent: 74,
      heightCm: 59,
      maxHeightCm: 80,
      weightKg: 55.1,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 11 dtk lalu',
      status: MonitoringStatus.warning,
    ),
    const _OrganikPoint(
      id: 'bilik-10',
      code: 'TMP-BILIK-10',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #10 · Blok B',
      locationSubtitle: 'Tempat Penampungan · Blok B · Sekat 10',
      capacityPercent: 99,
      heightCm: 79,
      maxHeightCm: 80,
      weightKg: 94.4,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 11 dtk lalu',
      status: MonitoringStatus.full,
    ),
    const _OrganikPoint(
      id: 'bilik-11',
      code: 'TMP-BILIK-11',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #11 · Blok B',
      locationSubtitle: 'Tempat Penampungan · Blok B · Sekat 11',
      capacityPercent: 62,
      heightCm: 50,
      maxHeightCm: 80,
      weightKg: 55.4,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 12 dtk lalu',
      status: MonitoringStatus.available,
    ),
    const _OrganikPoint(
      id: 'bilik-12',
      code: 'TMP-BILIK-12',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      groupType: 'Penampungan',
      title: 'Bilik #12 · Blok B',
      locationSubtitle: 'Tempat Penampungan · Blok B · Sekat 12',
      capacityPercent: 4,
      heightCm: 3,
      maxHeightCm: 80,
      weightKg: 1.5,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 12 dtk lalu',
      status: MonitoringStatus.empty,
    ),
    const _OrganikPoint(
      id: 'warga-01',
      code: 'WRG-TITIK-01',
      categoryLabel: 'LINGKUNGAN WARGA',
      groupType: 'Warga',
      title: 'Titik Warga 01',
      locationSubtitle: 'Lingkungan Warga · Gang Melati RT 01',
      capacityPercent: 92,
      heightCm: 110,
      maxHeightCm: 120,
      weightKg: 74.5,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 12 dtk lalu',
      status: MonitoringStatus.full,
    ),
    const _OrganikPoint(
      id: 'warga-02',
      code: 'WRG-TITIK-02',
      categoryLabel: 'LINGKUNGAN WARGA',
      groupType: 'Warga',
      title: 'Titik Warga 02',
      locationSubtitle: 'Lingkungan Warga · Dekat Pos Ronda RT 02',
      capacityPercent: 82,
      heightCm: 53,
      maxHeightCm: 65,
      weightKg: 33.8,
      maxWeightKg: 45,
      updatedAtText: 'Diperbarui 42 mnt lalu',
      status: MonitoringStatus.warning,
    ),
    const _OrganikPoint(
      id: 'warga-03',
      code: 'WRG-TITIK-03',
      categoryLabel: 'LINGKUNGAN WARGA',
      groupType: 'Warga',
      title: 'Titik Warga 03',
      locationSubtitle: 'Lingkungan Warga · Area Balai Warga RT 03',
      capacityPercent: 100,
      heightCm: 65,
      maxHeightCm: 65,
      weightKg: 44.6,
      maxWeightKg: 45,
      updatedAtText: 'Diperbarui Baru saja',
      status: MonitoringStatus.full,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_OrganikPoint> get _filteredPoints {
    return _points.where((item) {
      final matchesGroup =
          _selectedGroup == 'Semua' || item.groupType == _selectedGroup;

      final matchesStatus = switch (_selectedStatus) {
        'Kosong' => item.status == MonitoringStatus.empty,
        'Tersedia' => item.status == MonitoringStatus.available,
        'Hampir Penuh' => item.status == MonitoringStatus.warning,
        'Penuh' => item.status == MonitoringStatus.full,
        _ => true,
      };

      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.code.toLowerCase().contains(q) ||
          item.locationSubtitle.toLowerCase().contains(q) ||
          item.categoryLabel.toLowerCase().contains(q);

      return matchesGroup && matchesStatus && matchesSearch;
    }).toList();
  }

  String _fmtComma(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  MonitoringStatus _statusFromPercent(double pct) {
    if (pct <= 10) return MonitoringStatus.empty;
    if (pct < 70) return MonitoringStatus.available;
    if (pct < 90) return MonitoringStatus.warning;
    return MonitoringStatus.full;
  }

  Future<void> _refreshData() async {
    setState(() => _isRefreshing = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _isRefreshing = false;
      _points = _points.map((p) {
        final nextPct = p.capacityPercent >= 100
            ? 15.0
            : (p.capacityPercent + 1).clamp(0.0, 100.0);
        final nextWeight = (p.weightKg + 0.4).clamp(0.0, p.maxWeightKg);
        final nextHeight =
            ((nextPct / 100.0) * p.maxHeightCm).round().clamp(0, p.maxHeightCm);
        return p.copyWith(
          capacityPercent: nextPct,
          heightCm: nextHeight,
          weightKg: nextWeight,
          status: _statusFromPercent(nextPct),
          updatedAtText: 'Diperbarui 5 dtk lalu',
        );
      }).toList();
    });
  }

  void _openDetailPage(BuildContext context, _OrganikPoint item) {
    final payload = {
      'id': item.id,
      'code': item.code,
      'title': item.title,
      'categoryLabel': item.categoryLabel,
      'capacityPercent': item.capacityPercent,
      'heightCm': item.heightCm,
      'maxHeightCm': item.maxHeightCm,
      'weightText': '${_fmtComma(item.weightKg)} kg',
      'updatedAtText': item.updatedAtText.replaceAll('dtk', 'detik'),
      'status': item.status,
    };

    if (widget.onOpenDetail != null) {
      widget.onOpenDetail!(payload);
      return;
    }

    try {
      context.pushNamed(
        'organik-detail',
        pathParameters: {'deviceCode': item.code},
        extra: payload,
      );
    } catch (_) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => OrganikDetailScreen(pointData: payload),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filteredPoints;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Monitoring Organik', style: AppTextStyles.pageTitle),
        actions: [
          IconButton(
            onPressed: _isRefreshing ? null : _refreshData,
            icon: _isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  )
                : const Icon(
                    Icons.refresh_rounded,
                    color: AppColors.textPrimary,
                  ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('TOTAL BERAT', style: AppTextStyles.labelCaps),
                      const SizedBox(height: 3),
                      Text('128,4 kg', style: AppTextStyles.metricMedium),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () => setState(() => _isLiveIoT = !_isLiveIoT),
                        borderRadius: BorderRadius.circular(12),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: _isLiveIoT
                                    ? AppColors.statusSafe
                                    : AppColors.textMuted,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _isLiveIoT ? 'Live IoT' : 'Jeda',
                              style: AppTextStyles.caption.copyWith(
                                color: _isLiveIoT
                                    ? AppColors.primaryDark
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'RATA-RATA KAPASITAS',
                        style: AppTextStyles.labelCaps,
                      ),
                      const SizedBox(height: 3),
                      Text('57%', style: AppTextStyles.metricMedium),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'UPDATE TERAKHIR',
                        style: AppTextStyles.labelCaps,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _isLiveIoT ? '5 dtk lalu' : 'Jeda',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _WireframePillChip(
                  label: 'Semua',
                  selected: _selectedGroup == 'Semua',
                  onTap: () => setState(() => _selectedGroup = 'Semua'),
                ),
                const SizedBox(width: 8),
                _WireframePillChip(
                  label: 'Penampungan',
                  selected: _selectedGroup == 'Penampungan',
                  onTap: () => setState(() => _selectedGroup = 'Penampungan'),
                ),
                const SizedBox(width: 8),
                _WireframePillChip(
                  label: 'Warga',
                  selected: _selectedGroup == 'Warga',
                  onTap: () => setState(() => _selectedGroup = 'Warga'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final st in const [
                  'Semua',
                  'Tersedia',
                  'Hampir Penuh',
                  'Penuh',
                  'Kosong',
                ]) ...[
                  _WireframePillChip(
                    label: st,
                    selected: _selectedStatus == st,
                    onTap: () => setState(() => _selectedStatus = st),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Cari bilik, blok, RT...',
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          if (visible.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                children: [
                  Text(
                    'Tidak ada titik yang cocok dengan filter atau pencarian.',
                    style: AppTextStyles.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _selectedGroup = 'Semua';
                        _selectedStatus = 'Semua';
                        _searchQuery = '';
                      });
                    },
                    child: Text('Reset Filter', style: AppTextStyles.button),
                  ),
                ],
              ),
            )
          else
            ...visible.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _WireframeMonitoringCard(
                  item: item,
                  weightFormatted: '${_fmtComma(item.weightKg)} kg',
                  onTap: () => _openDetailPage(context, item),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WireframeMonitoringCard extends StatelessWidget {
  final _OrganikPoint item;
  final String weightFormatted;
  final VoidCallback onTap;

  const _WireframeMonitoringCard({
    required this.item,
    required this.weightFormatted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
            border: Border.all(color: AppColors.outline),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.03),
                blurRadius: 10,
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
                      item.categoryLabel,
                      style: AppTextStyles.labelCaps,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(status: item.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(item.title, style: AppTextStyles.cardTitle),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CapacityGauge(
                    percentage: item.capacityPercent,
                    subtitle: 'Ketinggian ${item.heightCm} cm',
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
                          weightFormatted,
                          style: AppTextStyles.metricLarge,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Sumber: Sensor IoT',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.updatedAtText,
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

class _WireframePillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _WireframePillChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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