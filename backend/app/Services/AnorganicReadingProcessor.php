<?php

namespace App\Services;

use Carbon\CarbonImmutable;
use Illuminate\Support\Str;

class AnorganicReadingProcessor
{
    /**
     * @param  array<string, mixed>  $validated
     * @return array<string, mixed>
     */
    public function process(array $validated): array
    {
        $recordedAt = isset($validated['recorded_at']) && $validated['recorded_at'] !== null
            ? CarbonImmutable::parse((string) $validated['recorded_at'])->setTimezone('Asia/Jakarta')
            : CarbonImmutable::now('Asia/Jakarta');

        return [
            'id' => (string) Str::uuid(),
            'waste_type' => (string) $validated['waste_type'],
            'weight_kg' => round((float) $validated['weight_kg'], 2),
            'location' => (string) $validated['location'],
            'input_source' => 'manual',
            'created_by' => (string) $validated['operator_name'],
            'notes' => isset($validated['notes']) ? (string) $validated['notes'] : null,
            'recorded_at' => $recordedAt->toIso8601String(),
        ];
    }
}
