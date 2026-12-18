<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\StaffUserSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class StaffUserSeederTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
    }

    /**
     * @param  array<string, mixed>  $admin
     * @param  array<string, mixed>  $petugas
     */
    private function setAccounts(array $admin, array $petugas): void
    {
        config(['staff.accounts' => [
            $admin + ['role' => 'admin', 'name' => 'Admin KKN'],
            $petugas + ['role' => 'petugas', 'name' => 'Petugas BS'],
        ]]);
    }

    public function test_seeder_membuat_akun_admin_dan_petugas_yang_bisa_login(): void
    {
        $this->setAccounts(
            ['email' => 'Admin@KKN.desa', 'password' => 'admin-pass-123'],
            ['email' => 'petugas@kkn.desa', 'password' => 'petugas-pass-123'],
        );

        $this->seed(StaffUserSeeder::class);

        $admin = User::where('email', 'admin@kkn.desa')->firstOrFail();
        $this->assertSame(User::ROLE_ADMIN, $admin->role);
        $this->assertTrue(Hash::check('admin-pass-123', $admin->password));
        $this->assertSame(User::ROLE_PETUGAS, User::where('email', 'petugas@kkn.desa')->value('role'));

        $this->postJson('/api/login', ['email' => 'petugas@kkn.desa', 'password' => 'petugas-pass-123'])
            ->assertOk()
            ->assertJsonPath('user.role', User::ROLE_PETUGAS);
    }

    public function test_seeder_aman_dijalankan_ulang_dan_memperbarui_password(): void
    {
        $this->setAccounts(
            ['email' => 'admin@kkn.desa', 'password' => 'admin-pass-123'],
            ['email' => 'petugas@kkn.desa', 'password' => 'petugas-pass-123'],
        );
        $this->seed(StaffUserSeeder::class);

        $this->setAccounts(
            ['email' => 'admin@kkn.desa', 'password' => 'admin-pass-baru'],
            ['email' => 'petugas@kkn.desa', 'password' => 'petugas-pass-123'],
        );
        $this->seed(StaffUserSeeder::class);

        $this->assertSame(2, User::count());
        $this->assertTrue(Hash::check('admin-pass-baru', User::where('email', 'admin@kkn.desa')->value('password')));
    }

    public function test_akun_dengan_email_atau_password_kosong_atau_pendek_dilewati(): void
    {
        $this->setAccounts(
            ['email' => 'admin@kkn.desa', 'password' => null],
            ['email' => 'petugas@kkn.desa', 'password' => 'pendek'],
        );

        $this->seed(StaffUserSeeder::class);

        $this->assertSame(0, User::count());
    }
}
