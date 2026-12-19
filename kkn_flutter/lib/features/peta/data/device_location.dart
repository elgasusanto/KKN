import 'package:latlong2/latlong.dart';

/// Jenis titik lokasi di Peta.
///
/// - [organik]: Tempat Penampungan (12 bilik komposter) — dipantau sistem.
/// - [kelurahan]: Kantor Kelurahan — penanda lokasi saja.
/// - [residu]: TPS Residu — penanda lokasi saja, belum dipantau sistem.
enum SiteKind { organik, kelurahan, residu }

class SiteLocation {
  const SiteLocation({
    required this.kind,
    required this.name,
    required this.shortLabel,
    required this.description,
    required this.position,
    required this.dms,
    required this.monitored,
  });

  final SiteKind kind;

  /// Nama lengkap untuk bottom sheet.
  final String name;

  /// Label pendek di bawah pin.
  final String shortLabel;

  final String description;

  final LatLng position;

  /// Koordinat asli dalam format derajat-menit-detik.
  final String dms;

  /// Apakah titik ini punya data pemantauan di sistem.
  final bool monitored;
}

/// Ubah derajat-menit-detik ke desimal. Selatan/Barat bernilai negatif.
double dmsToDecimal(
  int degrees,
  int minutes,
  double seconds, {
  required bool negative,
}) {
  final value = degrees + minutes / 60 + seconds / 3600;
  return negative ? -value : value;
}

/// Titik lokasi pengelolaan sampah di Kelurahan Gempolsari (survei Tim KKN).
///
/// Bilik komposter dan titik warga belum punya koordinat masing-masing,
/// jadi data 12 bilik ditampilkan lewat titik [SiteKind.organik].
class SiteRegistry {
  SiteRegistry._();

  static final List<SiteLocation> all = [
    SiteLocation(
      kind: SiteKind.organik,
      name: 'Tempat Penampungan Organik',
      shortLabel: 'Organik',
      description:
          '12 bilik komposter (Blok A #1–#6 & Blok B #7–#12) untuk mengolah '
          'sampah organik warga.',
      position: LatLng(
        dmsToDecimal(6, 56, 14.2, negative: true),
        dmsToDecimal(107, 33, 14.3, negative: false),
      ),
      dms: '6°56\'14.2"S 107°33\'14.3"E',
      monitored: true,
    ),
    SiteLocation(
      kind: SiteKind.kelurahan,
      name: 'Kantor Kelurahan Gempolsari',
      shortLabel: 'Kelurahan',
      description:
          'Kantor pelayanan kelurahan. Penanda lokasi, tidak ada data sampah '
          'di titik ini.',
      position: LatLng(
        dmsToDecimal(6, 55, 44.9, negative: true),
        dmsToDecimal(107, 33, 33.3, negative: false),
      ),
      dms: '6°55\'44.9"S 107°33\'33.3"E',
      monitored: false,
    ),
    SiteLocation(
      kind: SiteKind.residu,
      name: 'TPS Residu',
      shortLabel: 'Residu',
      description:
          'Tempat pembuangan sampah residu. Lokasi ini belum dipantau oleh '
          'sistem.',
      position: LatLng(
        dmsToDecimal(6, 55, 50.9, negative: true),
        dmsToDecimal(107, 32, 54.1, negative: false),
      ),
      dms: '6°55\'50.9"S 107°32\'54.1"E',
      monitored: false,
    ),
  ];

  static List<LatLng> get points => [for (final s in all) s.position];

  /// Titik tengah ketiga lokasi, untuk posisi awal peta.
  static LatLng get center => LatLng(
        points.fold<double>(0, (sum, p) => sum + p.latitude) / points.length,
        points.fold<double>(0, (sum, p) => sum + p.longitude) / points.length,
      );

  /// Zoom 15 memuat ketiga titik (jarak ±1,2 km) di layar ponsel.
  static const double initialZoom = 15;
}

/// Kode perangkat bilik komposter, mis. `TMP-BILIK-02`.
bool isPenampunganDevice(String deviceCode) =>
    deviceCode.startsWith('TMP-BILIK-');

/// Nama tampilan bilik: `TMP-BILIK-02` -> `Bilik #2 · Blok A`.
String bilikName(String deviceCode) {
  final number = int.tryParse(deviceCode.split('-').last);
  if (number == null) return deviceCode;
  return 'Bilik #$number · Blok ${number <= 6 ? 'A' : 'B'}';
}
