<?php

namespace Database\Seeders;

use App\Models\Location;
use Illuminate\Database\Seeder;

// 2.02 — Titik lokasi hasil survei lapangan (SDD 6.4). Aman dijalankan berulang.
class LocationSeeder extends Seeder
{
    public const LOCATIONS = [
        [
            'code' => 'ORGANIK',
            'name' => 'Tempat Penampungan Organik',
            'kind' => 'penampungan_organik',
            'latitude' => -6.9372778, // 6°56'14.2"S
            'longitude' => 107.5539722, // 107°33'14.3"E
            'description' => '12 bilik komposter (Blok A #1-#6 & Blok B #7-#12).',
            'is_monitored' => true,
        ],
        [
            'code' => 'KELURAHAN',
            'name' => 'Kantor Kelurahan Gempolsari',
            'kind' => 'kantor',
            'latitude' => -6.9291389, // 6°55'44.9"S
            'longitude' => 107.5592500, // 107°33'33.3"E
            'description' => 'Penanda lokasi, tidak ada data sampah.',
            'is_monitored' => false,
        ],
        [
            'code' => 'RESIDU',
            'name' => 'TPS Residu',
            'kind' => 'tps_residu',
            'latitude' => -6.9308056, // 6°55'50.9"S
            'longitude' => 107.5483611, // 107°32'54.1"E
            'description' => 'Penanda lokasi, belum dipantau sistem.',
            'is_monitored' => false,
        ],
    ];

    public function run(): void
    {
        foreach (self::LOCATIONS as $location) {
            Location::updateOrCreate(['code' => $location['code']], $location);
        }
    }
}
