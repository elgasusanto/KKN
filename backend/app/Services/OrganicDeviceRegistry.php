<?php

namespace App\Services;

use App\Models\Device;

// Daftar tong organik dari tabel `devices` (SDD 6.1). Diisi oleh DeviceSeeder.
class OrganicDeviceRegistry
{
    /** @var array<string, array<string, mixed>|null> */
    private array $cache = [];

    public function find(string $code): ?array
    {
        if (array_key_exists($code, $this->cache)) {
            return $this->cache[$code];
        }

        $device = Device::ofType(Device::TYPE_ORGANIC_BIN)
            ->where('device_code', $code)
            ->first();

        return $this->cache[$code] = $device ? [
            'id' => $device->id,
            'device_code' => $device->device_code,
            'name' => $device->name,
            'max_height_cm' => $device->max_height_cm,
            'max_weight_kg' => $device->max_weight_kg,
            'is_active' => $device->is_active,
        ] : null;
    }
}
