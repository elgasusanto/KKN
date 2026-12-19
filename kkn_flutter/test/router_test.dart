import 'dart:convert';

import 'package:flutter/widgets.dart';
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
        (_) async => http.Response(
          jsonEncode({
            'devices': [
              {
                'device_code': 'NODE_01',
                'name': 'Tong Sampah Organik 1',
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

    expect(find.text('Monitoring Organik'), findsWidgets);
    expect(find.text('NODE_01'), findsOneWidget);
    expect(find.textContaining('42,5 kg'), findsOneWidget);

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
    expect(find.text('Tong Sampah Organik 1 · NODE_01'), findsOneWidget);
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
