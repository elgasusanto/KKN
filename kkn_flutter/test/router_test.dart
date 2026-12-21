import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:komposter_pintar/app.dart';
import 'package:komposter_pintar/providers/monitoring_provider.dart';
import 'package:komposter_pintar/services/api_service.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('bottom navigation berpindah antar tab', (tester) async {
    final service = ApiService(
      client: MockClient(
        (request) async => request.url.path.endsWith('/inorganic')
            ? http.Response(jsonEncode([]), 200)
            : http.Response(
                jsonEncode({
                  'devices': [
                    {
                      'device_code': 'TMP-BILIK-02',
                      'weight_kg': 42.5,
                      'height_cm': 58.0,
                      'capacity_percent': 72.5,
                      'recorded_at': '2026-12-15T10:00:00Z',
                      'extra_data': null,
                    },
                  ],
                }),
                200,
              ),
      ),
    );
    addTearDown(service.dispose);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => MonitoringProvider(service)..fetchAllData(),
        child: const KomposterPintarApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Aplikasi dibuka di splash; video tidak bisa diputar di lingkungan test.
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(find.text('Monitoring Organik'), findsWidgets);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.textContaining('TMP-BILIK-02'), findsOneWidget);

    await tester.tap(find.text('Anorganik').last);
    await tester.pumpAndSettle();
    expect(find.text('Monitoring Anorganik'), findsWidgets);

    await tester.tap(find.text('Peta').last);
    await tester.pumpAndSettle();
    expect(find.text('Peta Lokasi'), findsWidgets);
    expect(find.text('Kelurahan'), findsOneWidget);
    expect(find.text('Residu'), findsOneWidget);

    // Titik Organik membuka daftar bilik dengan pembacaan dari API.
    await tester.tap(find.byKey(const ValueKey('site-organik')));
    await tester.pumpAndSettle();
    expect(find.text('Tempat Penampungan Organik'), findsOneWidget);
    // Label perangkat di peta = device_code dari API (data uji tanpa `name`).
    expect(find.text('TMP-BILIK-02'), findsOneWidget);
    expect(find.textContaining('42,5 kg'), findsOneWidget);

    // Kembali ke tampilan semua titik, lalu buka Residu (penanda lokasi saja).
    await tester.tap(find.byTooltip('Tampilkan semua titik'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('site-residu')));
    await tester.pumpAndSettle();
    expect(find.text('TPS Residu'), findsOneWidget);
    expect(
        find.text('Tidak ada data pemantauan di titik ini.'), findsOneWidget);
  });
}
