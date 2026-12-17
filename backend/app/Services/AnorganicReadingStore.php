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
     * @return array<string, mixed>|null
     */
    public function latest(): ?array
    {
        $records = $this->all();

        return $records[0] ?? null;
    }
}
