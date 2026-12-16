<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;

class AnorganicReadingStore
{
    private const KEY = 'anorganic.latest';

    public function save(array $reading): array
    {
        $all = Cache::get(self::KEY, []);
        $all[$reading['device_code']] = $reading;
        Cache::forever(self::KEY, $all);

        return $reading;
    }

    public function latest(): array
    {
        return array_values(Cache::get(self::KEY, []));
    }
}