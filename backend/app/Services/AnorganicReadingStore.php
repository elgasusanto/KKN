<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;

class AnorganicReadingStore
{
    private const CACHE_KEY = 'anorganic_manual_records';

    private const MAX_RECORDS = 100;

    /**
     * @param  array<string, mixed>  $record
     * @return array<string, mixed>
     */
    public function save(array $record): array
    {
        $records = $this->all();
        array_unshift($records, $record);

        if (count($records) > self::MAX_RECORDS) {
            $records = array_slice($records, 0, self::MAX_RECORDS);
        }

        Cache::forever(self::CACHE_KEY, $records);

        return $record;
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function all(): array
    {
        $records = Cache::get(self::CACHE_KEY, []);

        return is_array($records) ? array_values($records) : [];
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public function filter(?string $category = null, ?string $startDate = null, ?string $endDate = null): array
    {
        $normalizedCategory = $category !== null ? strtolower(trim($category)) : null;

        return array_values(array_filter(
            $this->all(),
            function (array $record) use ($normalizedCategory, $startDate, $endDate): bool {
                if ($normalizedCategory !== null && $normalizedCategory !== '') {
                    if (($record['category'] ?? null) !== $normalizedCategory) {
                        return false;
                    }
                }

                $recordedDate = (string) ($record['recorded_date'] ?? '');

                if ($startDate !== null && $startDate !== '' && $recordedDate < $startDate) {
                    return false;
                }

                if ($endDate !== null && $endDate !== '' && $recordedDate > $endDate) {
                    return false;
                }

                return true;
            }
        ));
    }

    /**
     * @return array<string, mixed>|null
     */
    public function latest(): ?array
    {
        $records = $this->all();

        return $records[0] ?? null;
    }

    /**
     * @param  array<int, array<string, mixed>>|null  $records
     */
    public function totalWeightKg(?array $records = null): float
    {
        $items = $records ?? $this->all();
        $total = 0.0;

        foreach ($items as $record) {
            $total += (float) ($record['weight_kg'] ?? 0);
        }

        return round($total, 2);
    }
}
