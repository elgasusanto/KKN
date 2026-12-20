<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class AuthApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_login_berhasil_mengembalikan_token_dan_role(): void
    {
        $user = User::factory()->create([
            'email' => 'petugas@kkn.desa',
            'password' => Hash::make('secret123'),
            'role' => User::ROLE_PETUGAS,
        ]);

        $response = $this->postJson('/api/login', [
            'email' => 'PETUGAS@kkn.desa',
            'password' => 'secret123',
        ]);

        $response->assertOk()
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('token_type', 'Bearer')
            ->assertJsonPath('user.id', $user->id)
            ->assertJsonPath('user.role', 'petugas');

        $this->assertNotEmpty($response->json('token'));
    }

    public function test_login_gagal_password_salah_ditolak_401(): void
    {
        User::factory()->create([
            'email' => 'petugas@kkn.desa',
            'password' => Hash::make('secret123'),
            'role' => User::ROLE_PETUGAS,
        ]);

        $this->postJson('/api/login', [
            'email' => 'petugas@kkn.desa',
            'password' => 'salah-banget',
        ])->assertUnauthorized();
    }

    public function test_me_dan_logout_membutuhkan_token_valid(): void
    {
        $this->getJson('/api/me')->assertUnauthorized();

        $user = User::factory()->create([
            'email' => 'admin@kkn.desa',
            'password' => Hash::make('admin123'),
            'role' => User::ROLE_ADMIN,
        ]);

        $token = $this->postJson('/api/login', [
            'email' => 'admin@kkn.desa',
            'password' => 'admin123',
        ])->assertOk()->json('token');

        $this->withToken($token)
            ->getJson('/api/me')
            ->assertOk()
            ->assertJsonPath('user.id', $user->id)
            ->assertJsonPath('user.role', 'admin');

        $this->withToken($token)
            ->postJson('/api/logout')
            ->assertOk();

        $this->app['auth']->forgetGuards();

        $this->withToken($token)
            ->getJson('/api/me')
            ->assertUnauthorized();
    }
}
