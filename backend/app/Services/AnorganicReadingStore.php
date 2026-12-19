<?php

namespace App\Services;

use App\Models\InorganicRecord;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;

// Penyimpanan catatan anorganik di tabel `inorganic_records` (SDD 6.1).
class AnorganicReadingStore
{
    private const TIMEZONE = 'Asia/Jakarta';

    /**
     * @param  array<string, mixed>  $record  hasil AnorganicReadingProcessor
     * @return array<string, mixed>
     */
    public function save(array $record): array
    {
        $model = InorganicRecord::create([
            'location_name' => $record['location_name'],
            'category' => $record['category'],
            'weight_kg' => $record['weight_kg'],
            'input_source' => $record['input_source'] ?? 'manual',
            'created_by' => $record['created_by'] ?? null,
            'operator_name' => $record['recorded_by'] ?? null,
            'notes' => $record['notes'] ?? null,
            'recorded_date' => $record['recorded_date'],
            // Kolom timestamp tidak menyimpan zona waktu: simpan selalu dalam UTC.
            'recorded_at' => CarbonImmutable::parse((string) $record['recorded_at'])->utc(),
        ]);

        return $this->format($model->fresh());
    }

    /**
     * Semua catatan, terbaru disimpan lebih dulu.
     *
     * @return array<int, array<string, mixed>>
     */
    public function all(): array
    {
        return $this->filter();
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function filter(?string $category = null, ?string $startDate = null, ?string $endDate = null): array
    {
        $category = $category !== null ? strtolower(trim($category)) : null;

        return $this->newestFirst()
            ->when($category, fn (Builder $q) => $q->where('category', $category))
            ->when($startDate, fn (Builder $q) => $q->whereDate('recorded_date', '>=', $startDate))
            ->when($endDate, fn (Builder $q) => $q->whereDate('recorded_date', '<=', $endDate))
            ->get()
            ->map(fn (InorganicRecord $r) => $this->format($r))
            ->all();
    }

    /**
     * @return array<string, mixed>|null
     */
    public function latest(): ?array
    {
        $record = $this->newestFirst()->first();

        return $record ? $this->format($record) : null;
    }

    /**
     * @param  array<int, array<string, mixed>>|null  $records
     */
    public function totalWeightKg(?array $records = null): float
    {
        if ($records === null) {
            return round((float) InorganicRecord::sum('weight_kg'), 2);
        }

        return round(array_sum(array_map(fn (array $r) => (float) ($r['weight_kg'] ?? 0), $records)), 2);
    }

    private function newestFirst(): Builder
    {
        return InorganicRecord::query()->with('device')->orderByDesc('id');
    }

    /** Bentuk JSON sama seperti sebelum pindah ke database. */
    private function format(InorganicRecord $record): array
    {
        return [
            'id' => $record->id,
            'device_code' => $record->device?->device_code ?? 'MANUAL_BS',
            'category' => $record->category,
            'weight_kg' => $record->weight_kg,
            'location_name' => $record->location_name,
            'recorded_date' => $record->recorded_date->format('Y-m-d'),
            'recorded_by' => $record->operator_name,
            'created_by' => $record->created_by,
            'notes' => $record->notes,
            'input_source' => $record->input_source,
            'recorded_at' => $record->recorded_at->setTimezone(self::TIMEZONE)->toIso8601String(),
            'created_at' => $record->created_at?->setTimezone(self::TIMEZONE)->toIso8601String(),
        ];
    }
}
