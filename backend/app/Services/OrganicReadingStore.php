<?php

namespace App\Services;

use Illuminate\Support\Facades\Cache;

// Penyimpanan SEMENTARA di cache: hanya bacaan terakhir tiap perangkat.
// Bagian penyimpanan (Dimitri): ganti isi kedua fungsi ini dengan query database.
class OrganicReadingStore
{
    private const KEY = 'organic.latest';

    public function save(array $reading): array
    {
        if (isset($reading['external_entry_id'])) {
            $deduplicationKey = self::KEY . '.seen.' . hash(
                'sha256',
                $reading['device_code'] . "\0" . (string) $reading['external_entry_id'],
            );

            if (! Cache::add($deduplicationKey, $reading)) {
                return [
                    'reading' => Cache::get($deduplicationKey, $reading),
                    'duplicate' => true,
                ];
            }
        }

        $all = Cache::get(self::KEY, []);
        $all[$reading['device_code']] = $reading;
        Cache::forever(self::KEY, $all);

        return ['reading' => $reading, 'duplicate' => false];
    }

    public function latest(): array
    {
        return array_values(Cache::get(self::KEY, []));
    }
}
