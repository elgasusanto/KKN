import 'package:flutter_test/flutter_test.dart';
import 'package:komposter_pintar/features/anorganik/data/anorganik_data.dart';

void main() {
  group('InorganicRecord.fromJson', () {
    test('membaca nama field dari backend Laravel', () {
      // Bentuk sama dengan AnorganicReadingStore::format() di backend.
      final record = InorganicRecord.fromJson({
        'id': 7,
        'device_code': 'MANUAL_BS',
        'category': 'Plastik',
        'weight_kg': 12.5,
        'location_name': 'Bank Sampah Melati',
        'recorded_date': '2026-12-19',
        'recorded_by': 'Petugas Satu',
        'notes': null,
        'input_source': 'manual',
        'created_at': '2026-12-19T14:00:00+07:00',
      });

      expect(record.id, '7');
      expect(record.location, 'Bank Sampah Melati');
      expect(record.officer, 'Petugas Satu');
      expect(record.category, 'Plastik');
      expect(record.weightKg, 12.5);
    });

    test('tetap menerima nama field lama (location, officer)', () {
      final record = InorganicRecord.fromJson({
        'id': 'api-1',
        'location': 'Bank Sampah KKN',
        'officer': 'Petugas API',
        'category': 'Kertas',
        'weight_kg': 3,
      });

      expect(record.location, 'Bank Sampah KKN');
      expect(record.officer, 'Petugas API');
    });

    test('memakai nilai bawaan bila field tidak dikirim', () {
      final record = InorganicRecord.fromJson({'id': 1, 'weight_kg': 1});

      expect(record.location, 'Penampungan Utama');
      expect(record.officer, 'Petugas');
    });
  });
}
