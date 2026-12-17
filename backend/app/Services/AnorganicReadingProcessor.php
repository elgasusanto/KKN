<?php

namespace App\Services;

use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Str;

class AnorganicReadingProcessor
{
    /**
     * @param  array<string, mixed>  $validated
     * @return array<string, mixed>
     */
    public function process(array $validated, User $user): array
    {
        $now = CarbonImmutable::now('Asia/Jakarta');

        if (! empty($validated['recorded_at'])) {
            $recordedAt = CarbonImmutable::parse((string) $validated['recorded_at'])->setTimezone('Asia/Jakarta');
            $recordedDate = ! empty($validated['recorded_date'])
                ? (string) $validated['recorded_date']
                : $recordedAt->toDateString();
        } elseif (! empty($validated['recorded_date'])) {
            $recordedDate = (string) $validated['recorded_date'];
            $recordedAt = CarbonImmutable::parse($recordedDate, 'Asia/Jakarta')->setTimeFrom($now);
        } else {
            $recordedAt = $now;
            $recordedDate = $now->toDateString();
        }

        return [
            'id' => (string) Str::uuid(),
            'device_code' => 'MANUAL_BS',
            'category' => (string) $validated['category'],
            'weight_kg' => round((float) $validated['weight_kg'], 2),
            'location_name' => (string) $validated['location_name'],
            'recorded_date' => $recordedDate,
            'recorded_by' => (string) $user->name,
            'created_by' => $user->id,
            'notes' => isset($validated['notes']) ? (string) $validated['notes'] : null,
            'input_source' => 'manual',
            'recorded_at' => $recordedAt->toIso8601String(),
            'created_at' => $now->toIso8601String(),
        ];
    }
}
