<?php

namespace App\Services;

class AnorganicDeviceRegistry
{
    public function find(string $code): ?array
    {
        $device = (config('iot.anorganic_devices') ?? [])[$code] ?? null;

        return $device ? ['device_code' => $code, ...$device] : null;
    }
}