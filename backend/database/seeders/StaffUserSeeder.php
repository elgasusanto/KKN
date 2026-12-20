<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;

/**
 * Membuat (atau memperbarui) akun admin dan petugas dari config/staff.php (.env).
 *
 * Aman dijalankan berulang kali: akun dicari berdasarkan email, lalu nama,
 * role, dan password-nya diperbarui.
 *
 * Jalankan: php artisan db:seed --class=StaffUserSeeder
 */
class StaffUserSeeder extends Seeder
{
    private const MIN_PASSWORD_LENGTH = 8;

    public function run(): void
    {
        foreach ((array) config('staff.accounts', []) as $account) {
            $role = (string) ($account['role'] ?? '');
            $email = strtolower(trim((string) ($account['email'] ?? '')));
            $password = (string) ($account['password'] ?? '');

            if (! in_array($role, [User::ROLE_ADMIN, User::ROLE_PETUGAS], true)) {
                $this->command?->warn("Role '{$role}' tidak dikenal, akun dilewati.");

                continue;
            }

            if ($email === '' || $password === '') {
                $this->command?->warn("Akun {$role} dilewati: email atau password belum diisi di .env.");

                continue;
            }

            if (strlen($password) < self::MIN_PASSWORD_LENGTH) {
                $this->command?->warn('Akun '.$role.' dilewati: password minimal '.self::MIN_PASSWORD_LENGTH.' karakter.');

                continue;
            }

            // Password di-hash otomatis oleh cast 'hashed' di model User.
            User::updateOrCreate(
                ['email' => $email],
                [
                    'name' => (string) ($account['name'] ?? ucfirst($role)),
                    'role' => $role,
                    'password' => $password,
                ],
            );

            $this->command?->info("Akun {$role} siap: {$email}");
        }
    }
}
