<?php

namespace App\Services;

use Carbon\Carbon;

class AnorganicReadingProcessor
{
    public function __construct(private AnorganicDeviceRegistry $devices) {}

    public function process(array $valid): array
    {
        $device = $this->devices->find($valid['device_code']);
        $height = round((float) $valid['height_cm'], 2);

        $extra = collect($valid['extra_data'] ?? [])
            ->reject(fn ($v) => $v === null)
            ->map(fn ($v) => round((float) $v, 2))
            ->all();

        return [
            'device_code' => $valid['device_code'],
            'weight_kg' => round((float) $valid['weight_kg'], 2),
            'height_cm' => $height,
            'capacity_percent' => min(100, round($height / $device['max_height_cm'] * 100, 2)),
            'recorded_at' => Carbon::parse($valid['recorded_at'] ?? now())->utc()->format('Y-m-d\TH:i:s\Z'),
            'extra_data' => $extra ?: null,
        ];
    }
}