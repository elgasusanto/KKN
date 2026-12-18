<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreAnorganicReadingRequest;
use App\Services\AnorganicReadingStore;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;

class DashboardMonitoringController extends Controller
{
    public function __construct(
        private readonly AnorganicReadingStore $anorganicStore,
    ) {}

    public function summary(): JsonResponse
    {
        $anorganicRecords = $this->anorganicStore->all();

        return response()->json([
            'status' => 'success',
            'meta' => [
                'anorganic_total_records' => count($anorganicRecords),
                'anorganic_total_weight_kg' => $this->anorganicStore->totalWeightKg($anorganicRecords),
            ],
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
                'anorganic' => $anorganicRecords[0] ?? null,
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
        $latest = $this->anorganicStore->latest();

        $payload = [
            'status' => 'success',
            'data' => $latest,
        ];

        if ($latest === null) {
            $payload['message'] = 'Belum ada data sampah anorganik manual.';
        }

        return response()->json($payload);
    }

    public function anorganicHistory(Request $request): JsonResponse
    {
        $rawCategory = $request->query('category');
        $input = [
            'category' => is_string($rawCategory) ? strtolower(trim($rawCategory)) : $rawCategory,
            'start_date' => $request->query('start_date'),
            'end_date' => $request->query('end_date'),
        ];

        $validator = Validator::make($input, [
            'category' => ['nullable', 'string', Rule::in(StoreAnorganicReadingRequest::ALLOWED_CATEGORIES)],
            'start_date' => ['nullable', 'date_format:Y-m-d'],
            'end_date' => ['nullable', 'date_format:Y-m-d', 'after_or_equal:start_date'],
        ]);

        if ($validator->fails()) {
            return response()->json([
                'message' => 'Parameter filter tidak valid.',
                'errors' => $validator->errors(),
            ], 422);
        }

        $validated = $validator->validated();
        $history = $this->anorganicStore->filter(
            $validated['category'] ?? null,
            $validated['start_date'] ?? null,
            $validated['end_date'] ?? null,
        );

        return response()->json([
            'status' => 'success',
            'meta' => [
                'category' => 'anorganic',
                'total' => count($history),
                'total_weight_kg' => $this->anorganicStore->totalWeightKg($history),
            ],
            'data' => $history,
        ]);
    }
}
