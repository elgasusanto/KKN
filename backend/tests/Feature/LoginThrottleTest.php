<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

class LoginThrottleTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
    }

    public function test_percobaan_login_keenam_dalam_semenit_diblokir(): void
    {
        User::factory()->create([
            'email' => 'petugas@kkn.desa',
            'password' => 'secret123',
            'role' => User::ROLE_PETUGAS,
        ]);

        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/login', ['email' => 'petugas@kkn.desa', 'password' => 'salah'])
                ->assertUnauthorized();
        }

        // Percobaan ke-6, bahkan dengan password benar, tetap diblokir.
        $this->postJson('/api/login', ['email' => 'petugas@kkn.desa', 'password' => 'secret123'])
            ->assertStatus(429)
            ->assertJsonPath('status', 'error');
    }

    public function test_blokir_hanya_untuk_email_yang_salah_terus(): void
    {
        User::factory()->create([
            'email' => 'admin@kkn.desa',
            'password' => 'secret123',
            'role' => User::ROLE_ADMIN,
        ]);

        for ($i = 0; $i < 6; $i++) {
            $this->postJson('/api/login', ['email' => 'petugas@kkn.desa', 'password' => 'salah']);
        }

        // Akun lain dari jaringan (IP) yang sama tetap bisa login.
        $this->postJson('/api/login', ['email' => 'admin@kkn.desa', 'password' => 'secret123'])
            ->assertOk();
    }

    public function test_huruf_besar_kecil_email_tidak_bisa_dipakai_untuk_mengakali_batas(): void
    {
        for ($i = 0; $i < 5; $i++) {
            $this->postJson('/api/login', ['email' => 'petugas@kkn.desa', 'password' => 'salah']);
        }

        $this->postJson('/api/login', ['email' => 'PETUGAS@KKN.DESA', 'password' => 'salah'])
            ->assertStatus(429);
    }
}
