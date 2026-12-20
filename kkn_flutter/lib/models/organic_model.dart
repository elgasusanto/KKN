class OrganicMonitoring {
  final String deviceCode;

  /// Nama perangkat dari tabel `devices`, mis. `Tong Sampah Organik 1`.
  final String? name;
  final double weightKg;
  final double heightCm;
  final double capacityPercent;
  final DateTime recordedAt;
  final Map<String, double>? extraData;

  const OrganicMonitoring({
    required this.deviceCode,
    this.name,
    required this.weightKg,
    required this.heightCm,
    required this.capacityPercent,
    required this.recordedAt,
    this.extraData,
  });

  factory OrganicMonitoring.fromJson(Map<String, dynamic> json) {
    final rawExtraData = json['extra_data'];
    Map<String, double>? extraData;

    if (rawExtraData != null) {
      if (rawExtraData is! Map) {
        throw const FormatException('extra_data harus berupa objek JSON.');
      }

      final values = Map<String, dynamic>.from(rawExtraData);
      const allowedKeys = {'temp_c', 'moisture_pct', 'gas_ppm'};
      if (values.keys.any((key) => !allowedKeys.contains(key))) {
        throw const FormatException(
            'extra_data berisi kunci yang tidak dikenal.');
      }

      extraData = values.map((key, value) {
        if (value is! num) {
          throw FormatException('extra_data.$key harus berupa angka.');
        }
        return MapEntry(key, value.toDouble());
      });
    }

    final deviceCode = json['device_code'];
    final weightKg = json['weight_kg'];
    final heightCm = json['height_cm'];
    final capacityPercent = json['capacity_percent'];
    final recordedAt = json['recorded_at'];

    if (deviceCode is! String ||
        weightKg is! num ||
        heightCm is! num ||
        capacityPercent is! num ||
        recordedAt is! String) {
      throw const FormatException(
          'Format data monitoring organik tidak valid.');
    }

    final name = json['name'];

    return OrganicMonitoring(
      deviceCode: deviceCode,
      name: name is String && name.trim().isNotEmpty ? name : null,
      weightKg: weightKg.toDouble(),
      heightCm: heightCm.toDouble(),
      capacityPercent: capacityPercent.toDouble(),
      recordedAt: DateTime.parse(recordedAt),
      extraData: extraData,
    );
  }
}
