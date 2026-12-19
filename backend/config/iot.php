<?php

// Daftar perangkat sekarang ada di tabel `devices` (lihat database/seeders/DeviceSeeder.php).

return [
    'organic_api_key' => env('IOT_ORGANIC_API_KEY'),

    // Batas kewajaran data sensor.
    'validation' => [
        'tolerance' => 0.10,        // sensor boleh melebihi kapasitas wadah maksimal 10%
        'hard_max_weight_kg' => 500, // batas mutlak (SDD 7.2)
        'hard_max_height_cm' => 250, // batas mutlak (SDD 7.2)
        'max_future_minutes' => 5,   // toleransi jam ESP32 lebih cepat dari server
        'max_age_days' => 7,         // data lebih tua dari ini ditolak
    ],
];
