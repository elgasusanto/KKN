import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
<<<<<<< HEAD
import 'package:latlong2/latlong.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/status_badge.dart';
import '../../organik/presentation/organik_detail_screen.dart';

class _MapPointData {
  final String id;
  final String code;
  final String pinLabel;
  final String title;
  final String categoryLabel;
  final String filterType;
  final LatLng position;
  final double capacityPercent;
  final int heightCm;
  final int maxHeightCm;
  final double weightKg;
  final double maxWeightKg;
  final String updatedAtText;
  final MonitoringStatus status;
  final bool canOpenOrganikDetail;

  const _MapPointData({
    required this.id,
    required this.code,
    required this.pinLabel,
    required this.title,
    required this.categoryLabel,
    required this.filterType,
    required this.position,
    required this.capacityPercent,
    required this.heightCm,
    required this.maxHeightCm,
    required this.weightKg,
    required this.maxWeightKg,
    required this.updatedAtText,
    required this.status,
    required this.canOpenOrganikDetail,
  });
=======

import '../../../core/router/routes.dart';
import '../../../core/utils/breakpoints.dart';
import '../data/device_location.dart';
import '../data/device_reading.dart';
import '../data/device_reading_simulator.dart';

/// Wireframe: 05 - Peta Lokasi.
///
/// Peta titik lokasi perangkat (12 bilik komposter + 3 titik warga + bank sampah),
/// search, filter chip (Semua / Penampungan / Warga / Bank Sampah), bottom sheet
/// detail dengan tombol "Lihat Detail" yang menuju halaman detail organik.
///
/// Sumber data koordinat: [DeviceLocationRegistry] (dummy) — akan diganti
/// setelah backend menambahkan lat/lng dan integrasi REST API siap.
class PetaScreen extends StatefulWidget {
  const PetaScreen({super.key});
>>>>>>> farrel/flutter-arsitektur-farrel

  _MapPointData copyWith({
    double? capacityPercent,
    int? heightCm,
    double? weightKg,
    String? updatedAtText,
    MonitoringStatus? status,
  }) {
    return _MapPointData(
      id: id,
      code: code,
      pinLabel: pinLabel,
      title: title,
      categoryLabel: categoryLabel,
      filterType: filterType,
      position: position,
      capacityPercent: capacityPercent ?? this.capacityPercent,
      heightCm: heightCm ?? this.heightCm,
      maxHeightCm: maxHeightCm,
      weightKg: weightKg ?? this.weightKg,
      maxWeightKg: maxWeightKg,
      updatedAtText: updatedAtText ?? this.updatedAtText,
      status: status ?? this.status,
      canOpenOrganikDetail: canOpenOrganikDetail,
    );
  }
}

class PetaScreen extends StatefulWidget {
  final void Function(Map<String, dynamic> pointData)? onOpenDetail;

  const PetaScreen({
    super.key,
    this.onOpenDetail,
  });

  @override
  State<PetaScreen> createState() => _PetaScreenState();
}

class _PetaScreenState extends State<PetaScreen> {
<<<<<<< HEAD
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'Semua';
  String _searchQuery = '';
  String _selectedPointId = 'bilik-02';
  double _currentZoom = 16.8;
  bool _isLiveStream = true;
  int _tickCount = 0;
  Timer? _realtimeTimer;

  static const LatLng _initialCenter = LatLng(-6.8935, 107.6368);

  List<_MapPointData> _points = [
    const _MapPointData(
      id: 'bilik-01',
      code: 'TMP-BILIK-01',
      pinLabel: '#1',
      title: 'Bilik #1 · Blok A',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8926, 107.6354),
      capacityPercent: 45,
      heightCm: 54,
      maxHeightCm: 120,
      weightKg: 38.2,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 5 detik lalu',
      status: MonitoringStatus.available,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-02',
      code: 'TMP-BILIK-02',
      pinLabel: '#2',
      title: 'Bilik #2 · Blok A',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8934, 107.6366),
      capacityPercent: 78,
      heightCm: 94,
      maxHeightCm: 120,
      weightKg: 61.0,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 5 detik lalu',
      status: MonitoringStatus.warning,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-03',
      code: 'TMP-BILIK-03',
      pinLabel: '#3',
      title: 'Bilik #3 · Blok A',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8931, 107.6361),
      capacityPercent: 88,
      heightCm: 70,
      maxHeightCm: 80,
      weightKg: 68.4,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 6 detik lalu',
      status: MonitoringStatus.warning,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-04',
      code: 'TMP-BILIK-04',
      pinLabel: '#4',
      title: 'Bilik #4 · Blok A',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8937, 107.6362),
      capacityPercent: 100,
      heightCm: 80,
      maxHeightCm: 80,
      weightKg: 91.0,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 7 detik lalu',
      status: MonitoringStatus.full,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-05',
      code: 'TMP-BILIK-05',
      pinLabel: '#5',
      title: 'Bilik #5 · Blok A',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8929, 107.6368),
      capacityPercent: 67,
      heightCm: 53,
      maxHeightCm: 80,
      weightKg: 53.5,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 8 detik lalu',
      status: MonitoringStatus.warning,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-06',
      code: 'TMP-BILIK-06',
      pinLabel: '#6',
      title: 'Bilik #6 · Blok A',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8938, 107.6371),
      capacityPercent: 5,
      heightCm: 4,
      maxHeightCm: 80,
      weightKg: 2.1,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 9 detik lalu',
      status: MonitoringStatus.empty,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-07',
      code: 'TMP-BILIK-07',
      pinLabel: '#7',
      title: 'Bilik #7 · Blok B',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8927, 107.6380),
      capacityPercent: 56,
      heightCm: 45,
      maxHeightCm: 80,
      weightKg: 45.0,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 6 detik lalu',
      status: MonitoringStatus.available,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-08',
      code: 'TMP-BILIK-08',
      pinLabel: '#8',
      title: 'Bilik #8 · Blok B',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8931, 107.6376),
      capacityPercent: 100,
      heightCm: 80,
      maxHeightCm: 80,
      weightKg: 77.4,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 7 detik lalu',
      status: MonitoringStatus.full,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-09',
      code: 'TMP-BILIK-09',
      pinLabel: '#9',
      title: 'Bilik #9 · Blok B',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8935, 107.6379),
      capacityPercent: 74,
      heightCm: 59,
      maxHeightCm: 80,
      weightKg: 55.1,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 8 detik lalu',
      status: MonitoringStatus.warning,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-10',
      code: 'TMP-BILIK-10',
      pinLabel: '#10',
      title: 'Bilik #10 · Blok B',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8924, 107.6374),
      capacityPercent: 99,
      heightCm: 79,
      maxHeightCm: 80,
      weightKg: 94.4,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 9 detik lalu',
      status: MonitoringStatus.full,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-11',
      code: 'TMP-BILIK-11',
      pinLabel: '#11',
      title: 'Bilik #11 · Blok B',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8941, 107.6378),
      capacityPercent: 62,
      heightCm: 50,
      maxHeightCm: 80,
      weightKg: 55.4,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 10 detik lalu',
      status: MonitoringStatus.available,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bilik-12',
      code: 'TMP-BILIK-12',
      pinLabel: '#12',
      title: 'Bilik #12 · Blok B',
      categoryLabel: 'TEMPAT PENAMPUNGAN',
      filterType: 'Penampungan',
      position: LatLng(-6.8944, 107.6382),
      capacityPercent: 4,
      heightCm: 3,
      maxHeightCm: 80,
      weightKg: 1.5,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 10 detik lalu',
      status: MonitoringStatus.empty,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'warga-01',
      code: 'WRG-TITIK-01',
      pinLabel: 'W1',
      title: 'Titik Warga 01',
      categoryLabel: 'LINGKUNGAN WARGA',
      filterType: 'Warga',
      position: LatLng(-6.8939, 107.6387),
      capacityPercent: 92,
      heightCm: 110,
      maxHeightCm: 120,
      weightKg: 74.5,
      maxWeightKg: 100,
      updatedAtText: 'Diperbarui 5 detik lalu',
      status: MonitoringStatus.full,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'warga-02',
      code: 'WRG-TITIK-02',
      pinLabel: 'W2',
      title: 'Titik Warga 02',
      categoryLabel: 'LINGKUNGAN WARGA',
      filterType: 'Warga',
      position: LatLng(-6.8946, 107.6356),
      capacityPercent: 82,
      heightCm: 53,
      maxHeightCm: 65,
      weightKg: 33.8,
      maxWeightKg: 45,
      updatedAtText: 'Diperbarui 7 detik lalu',
      status: MonitoringStatus.warning,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'warga-03',
      code: 'WRG-TITIK-03',
      pinLabel: 'W3',
      title: 'Titik Warga 03',
      categoryLabel: 'LINGKUNGAN WARGA',
      filterType: 'Warga',
      position: LatLng(-6.8950, 107.6363),
      capacityPercent: 100,
      heightCm: 65,
      maxHeightCm: 65,
      weightKg: 44.6,
      maxWeightKg: 45,
      updatedAtText: 'Diperbarui Baru saja',
      status: MonitoringStatus.full,
      canOpenOrganikDetail: true,
    ),
    const _MapPointData(
      id: 'bank-sampah',
      code: 'BS-KKN-01',
      pinLabel: 'BS',
      title: 'Bank Sampah KKN',
      categoryLabel: 'BANK SAMPAH KKN',
      filterType: 'Bank Sampah',
      position: LatLng(-6.8955, 107.6373),
      capacityPercent: 65,
      heightCm: 78,
      maxHeightCm: 120,
      weightKg: 196.0,
      maxWeightKg: 300,
      updatedAtText: 'Diperbarui 5 detik lalu',
      status: MonitoringStatus.available,
      canOpenOrganikDetail: false,
    ),
  ];
=======
  final _mapController = MapController();
  final _searchController = TextEditingController();
  late final DeviceReadingSimulator _readings;

  DeviceCategory? _filter; // null = "Semua"
  String _query = '';
  DeviceLocation? _selected;
>>>>>>> farrel/flutter-arsitektur-farrel

  @override
  void initState() {
    super.initState();
<<<<<<< HEAD
    _realtimeTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_isLiveStream) return;
      _tickRealtimeData();
    });
  }

  void _tickRealtimeData() {
    setState(() {
      _tickCount += 1;
      _points = _points.map((p) {
        final delta = (_tickCount % 2 == 0) ? 1.0 : -1.0;
        final nextPct = (p.capacityPercent + delta).clamp(4.0, 100.0);
        final nextWeight = (p.weightKg + (delta * 0.3)).clamp(1.0, p.maxWeightKg);
        final nextHeight =
            ((nextPct / 100.0) * p.maxHeightCm).round().clamp(1, p.maxHeightCm);
        return p.copyWith(
          capacityPercent: nextPct,
          heightCm: nextHeight,
          weightKg: nextWeight,
          status: _statusFromPercent(nextPct),
          updatedAtText: 'Diperbarui Baru saja · Live',
        );
      }).toList();
    });
  }

  MonitoringStatus _statusFromPercent(double pct) {
    if (pct <= 10) return MonitoringStatus.empty;
    if (pct < 70) return MonitoringStatus.available;
    if (pct < 90) return MonitoringStatus.warning;
    return MonitoringStatus.full;
  }

  String _fmtComma(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  List<_MapPointData> get _filteredPoints {
    return _points.where((item) {
      final matchesFilter =
          _selectedFilter == 'Semua' || item.filterType == _selectedFilter;
      final q = _searchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.pinLabel.toLowerCase().contains(q) ||
          item.categoryLabel.toLowerCase().contains(q);
      return matchesFilter && matchesSearch;
    }).toList();
  }

  _MapPointData? get _selectedPoint {
    final visible = _filteredPoints;
    if (visible.isEmpty) return null;
    for (final item in visible) {
      if (item.id == _selectedPointId) return item;
    }
    return visible.first;
  }

  void _selectPin(_MapPointData item) {
    setState(() => _selectedPointId = item.id);
    _mapController.move(item.position, _currentZoom);
  }

  void _changeZoom(double delta) {
    final nextZoom = (_currentZoom + delta).clamp(14.5, 18.8);
    setState(() => _currentZoom = nextZoom);
    final center = _selectedPoint?.position ?? _initialCenter;
    _mapController.move(center, nextZoom);
  }

  void _openDetail(_MapPointData item) {
    final payload = {
      'id': item.id,
      'code': item.code,
      'title': item.title,
      'categoryLabel': item.categoryLabel,
      'capacityPercent': item.capacityPercent,
      'heightCm': item.heightCm,
      'maxHeightCm': item.maxHeightCm,
      'weightText': '${_fmtComma(item.weightKg)} kg',
      'updatedAtText': item.updatedAtText,
      'status': item.status,
    };

    if (widget.onOpenDetail != null) {
      widget.onOpenDetail!(payload);
      return;
    }

    if (item.canOpenOrganikDetail) {
      try {
        context.pushNamed(
          'organik-detail',
          pathParameters: {'deviceCode': item.code},
          extra: payload,
        );
        return;
      } catch (_) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => OrganikDetailScreen(pointData: payload),
          ),
        );
        return;
      }
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
              Text(
                item.categoryLabel,
                style: AppTextStyles.labelCaps.copyWith(
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(item.title, style: AppTextStyles.cardTitle),
              const SizedBox(height: 8),
              Text(
                'Berat ${_fmtComma(item.weightKg)} kg  |  Kapasitas ${item.capacityPercent.toStringAsFixed(0)}%  |  Tinggi ${item.heightCm} cm',
                style: AppTextStyles.bodyMuted.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(item.updatedAtText, style: AppTextStyles.caption),
            ],
          ),
        );
      },
=======
    _readings = DeviceReadingSimulator(
      devices: DeviceLocationRegistry.all,
      seed: 42,
>>>>>>> farrel/flutter-arsitektur-farrel
    );
  }

  @override
  void dispose() {
<<<<<<< HEAD
    _realtimeTimer?.cancel();
=======
    _readings.dispose();
    _mapController.dispose();
>>>>>>> farrel/flutter-arsitektur-farrel
    _searchController.dispose();
    super.dispose();
  }

<<<<<<< HEAD
  @override
  Widget build(BuildContext context) {
    final visible = _filteredPoints;
    final active = _selectedPoint;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Peta Lokasi', style: AppTextStyles.pageTitle),
        actions: [
          IconButton(
            onPressed: () {
              setState(() => _isLiveStream = !_isLiveStream);
              if (_isLiveStream) _tickRealtimeData();
            },
            icon: Icon(
              _isLiveStream
                  ? Icons.sensors_rounded
                  : Icons.sensors_off_rounded,
              color: _isLiveStream ? AppColors.primary : AppColors.textMuted,
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() => _currentZoom = 16.8);
              _mapController.move(_initialCenter, 16.8);
            },
            icon: const Icon(
              Icons.my_location_rounded,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _initialCenter,
              initialZoom: _currentZoom,
              minZoom: 14.5,
              maxZoom: 19,
              onPositionChanged: (pos, _) {
                _currentZoom = pos.zoom;
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.kkn.komposter_pintar',
              ),
              MarkerLayer(
                markers: visible.map((item) {
                  final isSelected = active?.id == item.id;
                  return Marker(
                    point: item.position,
                    width: 58,
                    height: 58,
                    child: GestureDetector(
                      onTap: () => _selectPin(item),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            width: isSelected ? 34 : 28,
                            height: isSelected ? 34 : 28,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.primaryDark,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              item.pinLabel,
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppColors.outline),
                            ),
                            child: Text(
                              item.pinLabel,
                              style: AppTextStyles.caption.copyWith(
                                fontSize: 9.5,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Material(
                  elevation: 3,
                  shadowColor: AppColors.primaryDark.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      hintText: 'Cari titik...',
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
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final f in const [
                        'Semua',
                        'Penampungan',
                        'Warga',
                        'Bank Sampah',
                      ]) ...[
                        _PetaFilterChip(
                          label: f,
                          selected: _selectedFilter == f,
                          onTap: () => setState(() => _selectedFilter = f),
                        ),
                        if (f != 'Bank Sampah') const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _isLiveStream
                              ? AppColors.statusSafe
                              : AppColors.textMuted,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _isLiveStream
                            ? 'Live IoT · ${visible.length} titik'
                            : 'Jeda · ${visible.length} titik',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            bottom: active != null ? 216 : 24,
            child: Column(
              children: [
                _ZoomControlButton(
                  icon: Icons.add_rounded,
                  onTap: () => _changeZoom(0.6),
                ),
                const SizedBox(height: 8),
                _ZoomControlButton(
                  icon: Icons.remove_rounded,
                  onTap: () => _changeZoom(-0.6),
                ),
              ],
            ),
          ),
          if (active != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  border: Border(
                    top: BorderSide(color: AppColors.outline),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.10),
                      blurRadius: 18,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            active.title,
                            style: AppTextStyles.cardTitle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(status: active.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Berat ${_fmtComma(active.weightKg)} kg  |  Kapasitas ${active.capacityPercent.toStringAsFixed(0)}%  |  Tinggi ${active.heightCm} cm',
                      style: AppTextStyles.bodyMuted.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      active.updatedAtText,
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _openDetail(active),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryDark,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Lihat Detail',
                              style: AppTextStyles.button.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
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

class _PetaFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PetaFilterChip({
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
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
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

class _ZoomControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ZoomControlButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      elevation: 3,
      shadowColor: AppColors.primaryDark.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outline),
          ),
          alignment: Alignment.center,
          child: Icon(icon, color: AppColors.textPrimary, size: 20),
        ),
      ),
=======
  List<DeviceLocation> get _visible {
    final q = _query.trim().toLowerCase();
    return DeviceLocationRegistry.all.where((d) {
      final matchFilter = _filter == null || d.category == _filter;
      final matchQuery = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.deviceCode.toLowerCase().contains(q) ||
          d.shortLabel.toLowerCase().contains(q);
      return matchFilter && matchQuery;
    }).toList();
  }

  void _recenterMap() {
    _mapController.move(
      DeviceLocationRegistry.defaultCenter,
      DeviceLocationRegistry.defaultZoom,
    );
  }

  void _focusDevice(DeviceLocation d) {
    setState(() => _selected = d);
    _mapController.move(d.position, 18);
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Lokasi'),
        actions: [
          IconButton(
            tooltip: 'Pusatkan peta',
            icon: const Icon(Icons.center_focus_strong),
            onPressed: _recenterMap,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(child: _buildMap(visible)),
            // Search + filter chips melayang di atas peta.
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: _SearchAndFilters(
                controller: _searchController,
                selected: _filter,
                onQueryChanged: (v) => setState(() => _query = v),
                onFilterChanged: (c) => setState(() => _filter = c),
              ),
            ),
            if (_selected != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ValueListenableBuilder<Map<String, DeviceReading>>(
                  valueListenable: _readings,
                  builder: (context, map, _) => _DeviceSheet(
                    device: _selected!,
                    reading: map[_selected!.deviceCode],
                    onClose: () => setState(() => _selected = null),
                    onDetail: () =>
                        context.push(R.organikDetail(_selected!.deviceCode)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap(List<DeviceLocation> visible) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: DeviceLocationRegistry.defaultCenter,
        initialZoom: DeviceLocationRegistry.defaultZoom,
        minZoom: 3,
        maxZoom: 19,
        onTap: (_, __) => setState(() => _selected = null),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'id.kkn.komposter_pintar',
          maxZoom: 19,
        ),
        ValueListenableBuilder<Map<String, DeviceReading>>(
          valueListenable: _readings,
          builder: (context, map, _) => MarkerLayer(
            markers: [
              for (final d in visible)
                Marker(
                  point: d.position,
                  width: 56,
                  height: 56,
                  alignment: Alignment.topCenter,
                  child: _PinMarker(
                    device: d,
                    reading: map[d.deviceCode],
                    selected: _selected?.deviceCode == d.deviceCode,
                    onTap: () => _focusDevice(d),
                  ),
                ),
            ],
          ),
        ),
        const RichAttributionWidget(
          alignment: AttributionAlignment.bottomLeft,
          attributions: [
            TextSourceAttribution('© OpenStreetMap contributors'),
          ],
        ),
      ],
>>>>>>> farrel/flutter-arsitektur-farrel
    );
  }
}

class _SearchAndFilters extends StatelessWidget {
  const _SearchAndFilters({
    required this.controller,
    required this.selected,
    required this.onQueryChanged,
    required this.onFilterChanged,
  });

  final TextEditingController controller;
  final DeviceCategory? selected;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<DeviceCategory?> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final hPad = hPaddingOf(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(28),
            color: Theme.of(context).colorScheme.surface,
            child: TextField(
              controller: controller,
              onChanged: onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari titik...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          controller.clear();
                          onQueryChanged('');
                        },
                      ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(
                  label: 'Semua',
                  selected: selected == null,
                  onTap: () => onFilterChanged(null),
                ),
                for (final c in DeviceCategory.values) ...[
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: categoryLabel(c),
                    selected: selected == c,
                    onTap: () => onFilterChanged(c),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      elevation: selected ? 2 : 1,
      color: selected ? cs.onSurface : cs.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? cs.onSurface : cs.outlineVariant,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? cs.surface : cs.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

Color _statusColor(CapacityStatus? s, ColorScheme cs) {
  switch (s) {
    case CapacityStatus.penuh:
      return const Color(0xFFB91C1C); // merah
    case CapacityStatus.hampirPenuh:
      return const Color(0xFFB45309); // amber
    case CapacityStatus.tersedia:
      return const Color(0xFF15803D); // hijau
    case CapacityStatus.kosong:
      return cs.outline;
    case null:
      return cs.onSurface;
  }
}

class _PinMarker extends StatelessWidget {
  const _PinMarker({
    required this.device,
    required this.reading,
    required this.selected,
    required this.onTap,
  });

  final DeviceLocation device;
  final DeviceReading? reading;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final status =
        reading != null ? statusFromPercent(reading!.capacityPercent) : null;
    final dotColor = _statusColor(status, cs);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: selected ? 22 : 18,
            height: selected ? 22 : 18,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? cs.primary : cs.surface,
                width: selected ? 3 : 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: cs.surface.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              device.shortLabel,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet detail titik. Mengambil data dari [DeviceReadingSimulator];
/// tukar sumber data saat REST API siap (tanggung jawab Ahmad Farhan).
class _DeviceSheet extends StatelessWidget {
  const _DeviceSheet({
    required this.device,
    required this.reading,
    required this.onClose,
    required this.onDetail,
  });

  final DeviceLocation device;
  final DeviceReading? reading;
  final VoidCallback onClose;
  final VoidCallback onDetail;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final maxW = maxContentWidthOf(context);
    final status =
        reading != null ? statusFromPercent(reading!.capacityPercent) : null;

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW),
          child: Card(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            elevation: 6,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Grabber bar.
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: cs.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          device.name,
                          style: t.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      _StatusPill(
                        label: status != null
                            ? statusLabel(status)
                            : 'Belum ada data',
                        color: _statusColor(status, cs),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        icon: const Icon(Icons.close),
                        onPressed: onClose,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      _Stat(
                        label: 'Berat',
                        value: reading != null
                            ? '${_fmt(reading!.weightKg)} kg'
                            : '— kg',
                      ),
                      const _VSep(),
                      _Stat(
                        label: 'Kapasitas',
                        value: reading != null
                            ? '${reading!.capacityPercent.round()} %'
                            : '— %',
                      ),
                      const _VSep(),
                      _Stat(
                        label: 'Tinggi',
                        value: reading != null
                            ? '${_fmt(reading!.heightCm)} cm'
                            : '— cm',
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    reading != null
                        ? 'Diperbarui ${_relativeTime(reading!.recordedAt)}'
                        : 'Belum ada data terbaru',
                    style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: onDetail,
                      child: const Text('Lihat Detail ›'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _fmt(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  String _relativeTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.inSeconds < 60) return '${diff.inSeconds} detik lalu';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    return '${diff.inHours} jam lalu';
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$label ', style: t.bodySmall),
          TextSpan(
            text: value,
            style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _VSep extends StatelessWidget {
  const _VSep();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Text(
        '|',
        style: TextStyle(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );
  }
}
