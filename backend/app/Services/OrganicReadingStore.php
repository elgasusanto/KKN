<?php

namespace App\Services;

use App\Models\Device;
use App\Models\OrganicReading;
use Carbon\CarbonImmutable;
use Illuminate\Database\UniqueConstraintViolationException;

// Penyimpanan pembacaan organik di tabel `organic_readings` (SDD 6.1).
class OrganicReadingStore
{
    /**
     * @param  array<string, mixed>  $reading  hasil OrganicReadingProcessor + input_source, created_by
     * @return array{reading: array<string, mixed>, duplicate: bool}
     */
    public function save(array $reading): array
    {
        $device = Device::where('device_code', $reading['device_code'])->firstOrFail();
        $entryId = $reading['external_entry_id'] ?? null;

        if ($entryId !== null && ($existing = $this->findEntry($device, $entryId))) {
            return ['reading' => $this->format($existing), 'duplicate' => true];
        }

        try {
            $model = $device->organicReadings()->create([
                'external_entry_id' => $entryId,
                'weight_kg' => $reading['weight_kg'],
                'height_cm' => $reading['height_cm'] ?? null,
                'distance_cm' => $reading['distance_cm'] ?? null,
                'fill_percent' => $reading['capacity_percent'] ?? null,
                'status' => $reading['status'] ?? null,
                'extra_data' => $reading['extra_data'] ?? null,
                'input_source' => $reading['input_source'] ?? 'iot',
                'created_by' => $reading['created_by'] ?? null,
                'notes' => $reading['notes'] ?? null,
                // Kolom timestamp tidak menyimpan zona waktu: simpan selalu dalam UTC.
                'recorded_at' => CarbonImmutable::parse((string) $reading['recorded_at'])->utc(),
            ]);
        } catch (UniqueConstraintViolationException) {
            // Dua kiriman yang sama tiba bersamaan: yang kalah membaca yang sudah tersimpan.
            return ['reading' => $this->format($this->findEntry($device, $entryId)), 'duplicate' => true];
        }

        $model->setRelation('device', $device);

        return ['reading' => $this->format($model), 'duplicate' => false];
    }

    /**
     * Pembacaan terbaru tiap tong organik aktif (yang sudah pernah mengirim data).
     *
     * @return array<int, array<string, mixed>>
     */
    public function latest(): array
    {
        return Device::ofType(Device::TYPE_ORGANIC_BIN)
            ->where('is_active', true)
            ->orderBy('device_code')
            ->get()
            ->map(function (Device $device) {
                $reading = $device->organicReadings()
                    ->orderByDesc('recorded_at')
                    ->orderByDesc('id')
                    ->first();

                return $reading ? $this->format($reading->setRelation('device', $device)) : null;
            })
            ->filter()
            ->values()
            ->all();
    }

    private function findEntry(Device $device, int $entryId): ?OrganicReading
    {
        return $device->organicReadings()
            ->where('external_entry_id', $entryId)
            ->first()
            ?->setRelation('device', $device);
    }

    /** Bentuk JSON sama seperti sebelum pindah ke database. */
    private function format(OrganicReading $reading): array
    {
        return [
            'device_code' => $reading->device->device_code,
            'name' => $reading->device->name,
            ...($reading->external_entry_id !== null ? ['external_entry_id' => $reading->external_entry_id] : []),
            'weight_kg' => $reading->weight_kg,
            'height_cm' => $reading->height_cm,
            'capacity_percent' => $reading->fill_percent,
            'recorded_at' => $reading->recorded_at->utc()->format('Y-m-d\TH:i:s\Z'),
            'extra_data' => $reading->extra_data,
            'input_source' => $reading->input_source,
            'created_by' => $reading->created_by,
        ];
    }
}
