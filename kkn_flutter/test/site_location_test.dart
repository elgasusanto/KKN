import 'package:flutter_test/flutter_test.dart';
import 'package:komposter_pintar/features/peta/data/device_location.dart';

void main() {
  test('koordinat DMS dikonversi ke desimal dengan benar', () {
    SiteLocation site(SiteKind kind) =>
        SiteRegistry.all.firstWhere((s) => s.kind == kind);

    final organik = site(SiteKind.organik).position;
    expect(organik.latitude, closeTo(-6.937278, 1e-6));
    expect(organik.longitude, closeTo(107.553972, 1e-6));

    final kelurahan = site(SiteKind.kelurahan).position;
    expect(kelurahan.latitude, closeTo(-6.929139, 1e-6));
    expect(kelurahan.longitude, closeTo(107.559250, 1e-6));

    final residu = site(SiteKind.residu).position;
    expect(residu.latitude, closeTo(-6.930806, 1e-6));
    expect(residu.longitude, closeTo(107.548361, 1e-6));
  });

  test('hanya titik Organik yang dipantau', () {
    expect(
      SiteRegistry.all.where((s) => s.monitored).map((s) => s.kind),
      [SiteKind.organik],
    );
  });

  test('nama bilik dari kode perangkat', () {
    expect(bilikName('TMP-BILIK-02'), 'Bilik #2 · Blok A');
    expect(bilikName('TMP-BILIK-11'), 'Bilik #11 · Blok B');
    expect(isPenampunganDevice('TMP-BILIK-01'), isTrue);
    expect(isPenampunganDevice('WRG-TITIK-01'), isFalse);
  });
}
