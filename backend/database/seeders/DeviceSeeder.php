<?php

namespace Database\Seeders;

use App\Models\Device;
use App\Models\Location;
use Illuminate\Database\Seeder;

// 2.02 — Node ThingSpeak yang terpasang (SDD 2.4). Aman dijalankan berulang.
//
// MENUNGGU KONFIRMASI TIM ELEKTRO (SDD 2.4):
// - location_code masih null: lokasi fisik tiap node belum dipastikan.
// - max_height_cm / max_weight_kg tong organik masih nilai sementara (80 cm / 100 kg).
// Setelah dikonfirmasi, ubah nilai di bawah lalu jalankan ulang:
//   php artisan db:seed --class=DeviceSeeder --force
class DeviceSeeder extends Seeder
{
    public const DEVICES = [
        [
            'device_code' => 'NODE_01',
            'name' => 'Tong Sampah Organik 1',
            'type' => Device::TYPE_ORGANIC_BIN,
            'thingspeak_channel_id' => '3620156',
            'location_code' => null,
            'max_height_cm' => 80,
            'max_weight_kg' => 100,
        ],
        [
            'device_code' => 'NODE_02',
            'name' => 'Sensor Pengomposan',
            'type' => Device::TYPE_COMPOST,
            'thingspeak_channel_id' => '3618247',
            'location_code' => null,
            'max_height_cm' => null,
            'max_weight_kg' => null,
        ],
        [
            'device_code' => 'NODE_03',
            'name' => 'Tong Sampah Organik 2',
            'type' => Device::TYPE_ORGANIC_BIN,
            'thingspeak_channel_id' => '3620683',
            'location_code' => null,
            'max_height_cm' => 80,
            'max_weight_kg' => 100,
        ],
        [
            'device_code' => 'NODE_04',
            'name' => 'Timbangan Bank Sampah',
            'type' => Device::TYPE_SCALE,
            'thingspeak_channel_id' => '3619489',
            'location_code' => null,
            'max_height_cm' => null,
            'max_weight_kg' => null,
        ],
    ];

    public function run(): void
    {
        $this->call(LocationSeeder::class);

        foreach (self::DEVICES as $device) {
            $locationCode = $device['location_code'];
            unset($device['location_code']);

            $device['location_id'] = $locationCode === null
                ? null
                : Location::where('code', $locationCode)->value('id');

            Device::updateOrCreate(
                ['device_code' => $device['device_code']],
                [...$device, 'is_active' => true],
            );
        }
    }
}
