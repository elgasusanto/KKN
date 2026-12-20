<?php

/*
|--------------------------------------------------------------------------
| Akun Admin & Petugas Awal
|--------------------------------------------------------------------------
|
| Dipakai oleh Database\Seeders\StaffUserSeeder. Email dan password diisi
| lewat .env, jangan ditulis langsung di kode. Akun yang email atau
| password-nya kosong akan dilewati.
|
*/

return [
    'accounts' => [
        [
            'role' => 'admin',
            'name' => env('STAFF_ADMIN_NAME', 'Admin KKN'),
            'email' => env('STAFF_ADMIN_EMAIL'),
            'password' => env('STAFF_ADMIN_PASSWORD'),
        ],
        [
            'role' => 'petugas',
            'name' => env('STAFF_PETUGAS_NAME', 'Petugas Bank Sampah'),
            'email' => env('STAFF_PETUGAS_EMAIL'),
            'password' => env('STAFF_PETUGAS_PASSWORD'),
        ],
    ],
];
