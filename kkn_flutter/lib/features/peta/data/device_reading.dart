import '../../../models/organic_model.dart';

/// Adapter pembacaan API untuk komponen visual peta.
class DeviceReading {
  const DeviceReading({
    required this.deviceCode,
    this.name,
    required this.weightKg,
    required this.heightCm,
    required this.capacityPercent,
    required this.recordedAt,
  });

  final String deviceCode;
  final String? name;
  final double weightKg;
  final double heightCm;
  final double capacityPercent;
  final DateTime recordedAt;

  factory DeviceReading.fromOrganicMonitoring(OrganicMonitoring device) {
    return DeviceReading(
      deviceCode: device.deviceCode,
      name: device.name,
      weightKg: device.weightKg,
      heightCm: device.heightCm,
      capacityPercent: device.capacityPercent,
      recordedAt: device.recordedAt,
    );
  }
}
