<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DashboardMonitoringController extends Controller
{
    public function summary(): JsonResponse
    {
        return response()->json([
            'status' => 'success',
            'data' => [
                'organic' => [
                    'device_code' => 'TMP-BILIK-02',
                    'category' => 'organic',
                    'weight_kg' => 52.6,
                    'height_cm' => 57.6,
                    'capacity_percent' => 72,
                    'location_name' => 'TPS Pasar Minggu Blok A',
                    'neighborhood_unit' => 'RW 03 / RT 02',
                    'recorded_at' => now()->subMinutes(5)->toIso8601ZuluString(),
                    'extra_data' => [
                        'temp_c' => 54.8,
                        'moisture_pct' => 51.4,
                        'gas_ppm' => 165,
                    ],
                    'input_source' => 'iot',
                    'created_by' => null,
                ],
                'anorganic' => [
                    'device_code' => 'ANORG-BILIK-01',
                    'category' => 'anorganic',
                    'weight_kg' => 28.0,
                    'height_cm' => 41.5,
                    'capacity_percent' => 52,
                    'location_name' => 'Bank Sampah Melati',
                    'neighborhood_unit' => 'RW 03 / RT 01',
                    'recorded_at' => now()->subMinutes(3)->toIso8601ZuluString(),
                    'extra_data' => [
                        'temp_c' => 31.2,
                        'moisture_pct' => 22.0,
                        'gas_ppm' => 45,
                    ],
                    'input_source' => 'iot',
                    'created_by' => null,
                ],
            ],
        ]);
    }

    public function organicLatest(): JsonResponse
    {
        return response()->json([
            'status' => 'success',
            'data' => [
                'device_code' => 'TMP-BILIK-02',
                'category' => 'organic',
                'weight_kg' => 52.6,
                'height_cm' => 57.6,
                'capacity_percent' => 72,
                'location_name' => 'TPS Pasar Minggu Blok A',
                'neighborhood_unit' => 'RW 03 / RT 02',
                'recorded_at' => now()->subMinutes(5)->toIso8601ZuluString(),
                'extra_data' => [
                    'temp_c' => 54.8,
                    'moisture_pct' => 51.4,
                    'gas_ppm' => 165,
                ],
                'input_source' => 'iot',
                'created_by' => null,
            ],
        ]);
    }

    public function organicHistory(Request $request): JsonResponse
    {
        $history = [
            [
                'id' => 1,
                'device_code' => 'TMP-BILIK-01',
                'category' => 'organic',
                'weight_kg' => 24.5,
                'height_cm' => 28.0,
                'capacity_percent' => 35,
                'location_name' => 'TPS Pasar Minggu Blok A',
                'neighborhood_unit' => 'RW 03 / RT 01',
                'recorded_at' => now()->subHours(4)->toIso8601ZuluString(),
                'extra_data' => [
                    'temp_c' => 46.2,
                    'moisture_pct' => 48.0,
                    'gas_ppm' => 110,
                ],
                'input_source' => 'iot',
                'created_by' => null,
            ],
            [
                'id' => 2,
                'device_code' => 'TMP-BILIK-02',
                'category' => 'organic',
                'weight_kg' => 36.8,
                'height_cm' => 40.2,
                'capacity_percent' => 50,
                'location_name' => 'TPS Pasar Minggu Blok A',
                'neighborhood_unit' => 'RW 03 / RT 02',
                'recorded_at' => now()->subHours(2)->toIso8601ZuluString(),
                'extra_data' => [
                    'temp_c' => 50.1,
                    'moisture_pct' => 50.3,
                    'gas_ppm' => 140,
                ],
                'input_source' => 'iot',
                'created_by' => null,
            ],
            [
                'id' => 3,
                'device_code' => 'TMP-BILIK-02',
                'category' => 'organic',
                'weight_kg' => 52.6,
                'height_cm' => 57.6,
                'capacity_percent' => 72,
                'location_name' => 'TPS Pasar Minggu Blok A',
                'neighborhood_unit' => 'RW 03 / RT 02',
                'recorded_at' => now()->subMinutes(5)->toIso8601ZuluString(),
                'extra_data' => [
                    'temp_c' => 54.8,
                    'moisture_pct' => 51.4,
                    'gas_ppm' => 165,
                ],
                'input_source' => 'iot',
                'created_by' => null,
            ],
        ];

        return response()->json([
            'status' => 'success',
            'meta' => [
                'category' => 'organic',
                'total' => count($history),
            ],
            'data' => $history,
        ]);
    }

    public function anorganicLatest(): JsonResponse
    {
        return response()->json([
            'status' => 'success',
            'data' => [
                'device_code' => 'ANORG-BILIK-01',
                'category' => 'anorganic',
                'weight_kg' => 28.0,
                'height_cm' => 41.5,
                'capacity_percent' => 52,
                'location_name' => 'Bank Sampah Melati',
                'neighborhood_unit' => 'RW 03 / RT 01',
                'recorded_at' => now()->subMinutes(3)->toIso8601ZuluString(),
                'extra_data' => [
                    'temp_c' => 31.2,
                    'moisture_pct' => 22.0,
                    'gas_ppm' => 45,
                ],
                'input_source' => 'iot',
                'created_by' => null,
            ],
        ]);
    }

    public function anorganicHistory(Request $request): JsonResponse
    {
        $history = [
            [
                'id' => 1,
                'device_code' => 'ANORG-BILIK-01',
                'category' => 'anorganic',
                'weight_kg' => 12.5,
                'height_cm' => 19.2,
                'capacity_percent' => 24,
                'location_name' => 'Bank Sampah Melati',
                'neighborhood_unit' => 'RW 03 / RT 01',
                'recorded_at' => now()->subHours(4)->toIso8601ZuluString(),
                'extra_data' => [
                    'temp_c' => 29.8,
                    'moisture_pct' => 20.5,
                    'gas_ppm' => 38,
                ],
                'input_source' => 'iot',
                'created_by' => null,
            ],
            [
                'id' => 2,
                'device_code' => 'ANORG-BILIK-02',
                'category' => 'anorganic',
                'weight_kg' => 20.1,
                'height_cm' => 30.4,
                'capacity_percent' => 38,
                'location_name' => 'Drop Point Taman Kota',
                'neighborhood_unit' => 'RW 04 / RT 02',
                'recorded_at' => now()->subHours(2)->toIso8601ZuluString(),
                'extra_data' => [
                    'temp_c' => 30.5,
                    'moisture_pct' => 21.0,
                    'gas_ppm' => 42,
                ],
                'input_source' => 'iot',
                'created_by' => null,
            ],
            [
                'id' => 3,
                'device_code' => 'ANORG-BILIK-01',
                'category' => 'anorganic',
                'weight_kg' => 28.0,
                'height_cm' => 41.5,
                'capacity_percent' => 52,
                'location_name' => 'Bank Sampah Melati',
                'neighborhood_unit' => 'RW 03 / RT 01',
                'recorded_at' => now()->subMinutes(3)->toIso8601ZuluString(),
                'extra_data' => [
                    'temp_c' => 31.2,
                    'moisture_pct' => 22.0,
                    'gas_ppm' => 45,
                ],
                'input_source' => 'iot',
                'created_by' => null,
            ],
        ];

        return response()->json([
            'status' => 'success',
            'meta' => [
                'category' => 'anorganic',
                'total' => count($history),
            ],
            'data' => $history,
        ]);
    }
}