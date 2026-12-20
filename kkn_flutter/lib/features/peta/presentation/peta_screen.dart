import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/utils/breakpoints.dart';
import '../../../core/utils/capacity_status.dart';
import '../../../core/widgets/monitoring_feedback.dart';
import '../../../providers/monitoring_provider.dart';
import '../data/device_location.dart';
import '../data/device_reading.dart';

/// Wireframe: 05 - Peta Lokasi.
///
/// Menampilkan 3 titik lokasi nyata di Kelurahan Gempolsari: Tempat
/// Penampungan Organik (dipantau), Kantor Kelurahan, dan TPS Residu (penanda
/// lokasi). Bilik komposter belum punya koordinat masing-masing, jadi daftar
/// 12 bilik beserta pembacaan API-nya dibuka dari titik Organik.
class PetaScreen extends StatefulWidget {
  const PetaScreen({super.key});

  @override
  State<PetaScreen> createState() => _PetaScreenState();
}

class _PetaScreenState extends State<PetaScreen> {
  final _mapController = MapController();
  final _tileProvider = NetworkTileProvider();

  SiteLocation? _selected;

  static final CameraFit _fitAll = CameraFit.bounds(
    bounds: LatLngBounds.fromPoints(SiteRegistry.points),
    padding: const EdgeInsets.fromLTRB(56, 72, 56, 96),
  );

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _showAll() {
    setState(() => _selected = null);
    _mapController.fitCamera(_fitAll);
  }

  void _focusSite(SiteLocation site) {
    setState(() => _selected = site);
    _mapController.move(site.position, 17);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MonitoringProvider>();
    // /api/organic/latest hanya berisi tong organik (SDD 6.1 `devices`).
    final bilik = provider.organicDevices
        .map(DeviceReading.fromOrganicMonitoring)
        .toList()
      ..sort((a, b) => a.deviceCode.compareTo(b.deviceCode));
    final worst = _worstStatus(bilik);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Peta Lokasi'),
        actions: [
          IconButton(
            tooltip: 'Perbarui data',
            icon: const Icon(Icons.refresh),
            onPressed:
                provider.isLoading ? null : () => provider.fetchAllData(),
          ),
          IconButton(
            tooltip: 'Tampilkan semua titik',
            icon: const Icon(Icons.zoom_out_map),
            onPressed: _showAll,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(child: _buildMap(worst)),
            if (provider.errorMessage != null)
              Positioned(
                top: 8,
                left: hPaddingOf(context),
                right: hPaddingOf(context),
                child: MonitoringErrorCard(
                  message: provider.errorMessage!,
                  onRetry: () => provider.fetchAllData(),
                ),
              )
            else if (provider.isLoading)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: LinearProgressIndicator(),
              ),
            if (_selected != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _SiteSheet(
                  site: _selected!,
                  bilik: bilik,
                  onClose: () => setState(() => _selected = null),
                  onOpenBilik: (code) => context.push(R.organikDetail(code)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMap(CapacityStatus? worst) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        // initialCameraFit tidak memuat tile di web (peta abu-abu), jadi pakai
        // titik tengah + zoom tetap. Tombol "Tampilkan semua" memakai fitCamera.
        initialCenter: SiteRegistry.center,
        initialZoom: SiteRegistry.initialZoom,
        minZoom: 3,
        maxZoom: 19,
        onTap: (_, __) => setState(() => _selected = null),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'id.kkn.komposter_pintar',
          maxZoom: 19,
          tileProvider: _tileProvider,
        ),
        MarkerLayer(
          markers: [
            for (final site in SiteRegistry.all)
              Marker(
                point: site.position,
                width: 110,
                // Ruang untuk pin terpilih (30) + label + bayangan seleksi.
                height: 72,
                child: _SiteMarker(
                  key: ValueKey('site-${site.kind.name}'),
                  site: site,
                  status: site.kind == SiteKind.organik ? worst : null,
                  selected: _selected?.kind == site.kind,
                  onTap: () => _focusSite(site),
                ),
              ),
          ],
        ),
        const RichAttributionWidget(
          alignment: AttributionAlignment.bottomLeft,
          attributions: [
            TextSourceAttribution('© OpenStreetMap contributors'),
          ],
        ),
      ],
    );
  }
}

CapacityStatus? _worstStatus(List<DeviceReading> bilik) {
  CapacityStatus? worst;
  for (final b in bilik) {
    final s = statusFromPercent(b.capacityPercent);
    if (worst == null || s.index > worst.index) worst = s;
  }
  return worst;
}

Color _siteColor(SiteKind kind) {
  switch (kind) {
    case SiteKind.organik:
      return const Color(0xFF3F6B3A);
    case SiteKind.kelurahan:
      return const Color(0xFF2F5D8A);
    case SiteKind.residu:
      return const Color(0xFF6B5B4B);
  }
}

IconData _siteIcon(SiteKind kind) {
  switch (kind) {
    case SiteKind.organik:
      return Icons.eco;
    case SiteKind.kelurahan:
      return Icons.account_balance;
    case SiteKind.residu:
      return Icons.delete_outline;
  }
}

class _SiteMarker extends StatelessWidget {
  const _SiteMarker({
    super.key,
    required this.site,
    required this.status,
    required this.selected,
    required this.onTap,
  });

  final SiteLocation site;
  final CapacityStatus? status;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final size = selected ? 30.0 : 26.0;
    return Semantics(
      button: true,
      label: site.name,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: _siteColor(site.kind),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      if (selected)
                        BoxShadow(
                          color: cs.primary.withValues(alpha: 0.35),
                          spreadRadius: 4,
                        ),
                      const BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 1),
                      ),
                    ],
                  ),
                  child:
                      Icon(_siteIcon(site.kind), size: 14, color: Colors.white),
                ),
                if (status != null)
                  Positioned(
                    top: -3,
                    right: -3,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: capacityStatusColor(status, cs),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: cs.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                site.shortLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet keterangan titik. Untuk titik Organik, berisi ringkasan dan
/// daftar bilik dengan pembacaan terbaru dari API.
class _SiteSheet extends StatelessWidget {
  const _SiteSheet({
    required this.site,
    required this.bilik,
    required this.onClose,
    required this.onOpenBilik,
  });

  final SiteLocation site;
  final List<DeviceReading> bilik;
  final VoidCallback onClose;
  final ValueChanged<String> onOpenBilik;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final maxW = maxContentWidthOf(context);
    final maxH = MediaQuery.sizeOf(context).height * 0.6;

    return SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxW, maxHeight: maxH),
          child: Card(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            elevation: 6,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 8, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                          site.name,
                          style: t.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      _Pill(
                        label: site.monitored ? 'Dipantau' : 'Penanda lokasi',
                        color: site.monitored ? cs.primary : cs.outline,
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        icon: const Icon(Icons.close),
                        onPressed: onClose,
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(site.description, style: t.bodyMedium),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    site.dms,
                    style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  if (site.kind == SiteKind.organik)
                    ..._organikContent(context)
                  else
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Tidak ada data pemantauan di titik ini.',
                        style: t.bodySmall,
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

  List<Widget> _organikContent(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    if (bilik.isEmpty) {
      return [
        Text(
          'Belum ada data tong organik dari server.',
          style: t.bodySmall?.copyWith(color: cs.onSurfaceVariant),
        ),
      ];
    }

    final average = bilik.fold<double>(0, (sum, b) => sum + b.capacityPercent) /
        bilik.length;
    final penuh = bilik
        .where(
            (b) => statusFromPercent(b.capacityPercent) == CapacityStatus.penuh)
        .length;

    return [
      Text.rich(
        TextSpan(
          children: [
            TextSpan(
                text: '${bilik.length} tong · rata-rata ', style: t.bodySmall),
            TextSpan(
              text: '${average.round()} %',
              style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (penuh > 0)
              TextSpan(
                text: ' · $penuh penuh',
                style: t.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.error,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 4),
      Flexible(
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: bilik.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final b = bilik[i];
            final status = statusFromPercent(b.capacityPercent);
            return ListTile(
              dense: true,
              contentPadding: const EdgeInsets.only(right: 8),
              title: Text(
                deviceLabel(b.deviceCode, b.name),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${_fmt(b.weightKg)} kg · ${b.capacityPercent.round()} % · '
                '${_relativeTime(b.recordedAt)}',
              ),
              trailing: _Pill(
                label: statusLabel(status),
                color: capacityStatusColor(status, cs),
              ),
              onTap: () => onOpenBilik(b.deviceCode),
            );
          },
        ),
      ),
    ];
  }

  String _fmt(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  String _relativeTime(DateTime t) {
    final diff = DateTime.now().difference(t);
    if (diff.isNegative || diff.inSeconds < 60) return 'baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    return '${diff.inDays} hari lalu';
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color});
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
