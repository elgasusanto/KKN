<?php

namespace Tests\Feature;

use App\Models\User;
use App\Services\AnorganicReadingStore;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AnorganicApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
    }

    public function test_input_manual_tanpa_login_ditolak_401(): void
    {
        $this->postJson('/api/inorganic', [
            'category' => 'plastik',
            'weight_kg' => 12.5,
            'location_name' => 'Tempat Penampungan / Bank Sampah KKN',
        ])->assertUnauthorized();

        $this->assertSame([], app(AnorganicReadingStore::class)->all());
    }

    public function test_viewer_tidak_boleh_input_manual_403(): void
    {
        $viewer = User::factory()->create(['role' => User::ROLE_VIEWER]);
        Sanctum::actingAs($viewer, ['viewer']);

        $this->postJson('/api/inorganic', [
            'category' => 'plastik',
            'weight_kg' => 5.5,
            'location_name' => 'Tempat Penampungan / Bank Sampah KKN',
        ])->assertForbidden();

        $this->assertSame([], app(AnorganicReadingStore::class)->all());
    }

    public function test_petugas_login_bisa_input_dan_muncul_di_inorganic_serta_dashboard(): void
    {
        $petugas = User::factory()->create([
            'name' => 'Petugas Lapangan 01',
            'email' => 'petugas@kkn.desa',
            'password' => Hash::make('petugas123'),
            'role' => User::ROLE_PETUGAS,
        ]);

        $token = $this->postJson('/api/login', [
            'email' => 'petugas@kkn.desa',
            'password' => 'petugas123',
        ])->assertOk()->json('token');

        $post = $this->withToken($token)->postJson('/api/inorganic', [
            'category' => 'Plastik',
            'weight_kg' => 12.5,
            'location_name' => 'Tempat Penampungan / Bank Sampah KKN',
            'recorded_date' => '2026-12-17',
            'notes' => 'Botol PET bersih',
        ]);

        $post->assertCreated()
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('data.device_code', 'MANUAL_BS')
            ->assertJsonPath('data.category', 'plastik')
            ->assertJsonPath('data.weight_kg', 12.5)
            ->assertJsonPath('data.location_name', 'Tempat Penampungan / Bank Sampah KKN')
            ->assertJsonPath('data.recorded_date', '2026-12-17')
            ->assertJsonPath('data.recorded_by', 'Petugas Lapangan 01')
            ->assertJsonPath('data.created_by', $petugas->id)
            ->assertJsonPath('data.input_source', 'manual')
            ->assertJsonPath('data.notes', 'Botol PET bersih');

        $id = $post->json('data.id');

        $this->getJson('/api/inorganic')
            ->assertOk()
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('meta.total_weight_kg', 12.5)
            ->assertJsonPath('data.0.id', $id);

        $this->getJson('/api/v1/monitoring/anorganic/latest')
            ->assertOk()
            ->assertJsonPath('data.id', $id)
            ->assertJsonPath('data.device_code', 'MANUAL_BS')
            ->assertJsonPath('data.input_source', 'manual');

        $this->getJson('/api/v1/monitoring/anorganic/history')
            ->assertOk()
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('meta.total_weight_kg', 12.5)
            ->assertJsonPath('data.0.id', $id);

        $this->getJson('/api/v1/monitoring/summary')
            ->assertOk()
            ->assertJsonPath('meta.anorganic_total_records', 1)
            ->assertJsonPath('meta.anorganic_total_weight_kg', 12.5)
            ->assertJsonPath('data.anorganic.id', $id);
    }

    public function test_admin_bisa_input_manual(): void
    {
        $admin = User::factory()->create(['role' => User::ROLE_ADMIN]);
        Sanctum::actingAs($admin, ['admin']);

        $this->postJson('/api/inorganic', [
            'category' => 'logam',
            'weight_kg' => 8.2,
            'location_name' => 'Bank Sampah KKN',
        ])->assertCreated()
            ->assertJsonPath('data.category', 'logam')
            ->assertJsonPath('data.created_by', $admin->id);
    }

    public function test_dashboard_anorganic_tanpa_fallback_contoh_saat_kosong(): void
    {
        $this->getJson('/api/inorganic')
            ->assertOk()
            ->assertJsonPath('meta.total', 0)
            ->assertJsonPath('data', []);

        $this->getJson('/api/v1/monitoring/anorganic/latest')
            ->assertOk()
            ->assertJsonPath('data', null);

        $this->getJson('/api/v1/monitoring/anorganic/history')
            ->assertOk()
            ->assertJsonPath('meta.total', 0)
            ->assertJsonPath('meta.total_weight_kg', 0)
            ->assertJsonPath('data', []);

        $this->getJson('/api/v1/monitoring/summary')
            ->assertOk()
            ->assertJsonPath('meta.anorganic_total_records', 0)
            ->assertJsonPath('data.anorganic', null);
    }

    public function test_filter_get_inorganic_berdasarkan_kategori_dan_tanggal(): void
    {
        $petugas = User::factory()->create(['role' => User::ROLE_PETUGAS]);
        Sanctum::actingAs($petugas, ['petugas']);

        $this->postJson('/api/inorganic', [
            'category' => 'plastik',
            'weight_kg' => 5.0,
            'location_name' => 'Bank Sampah KKN',
            'recorded_date' => '2026-12-10',
        ])->assertCreated();

        $this->postJson('/api/inorganic', [
            'category' => 'kertas',
            'weight_kg' => 7.5,
            'location_name' => 'Bank Sampah KKN',
            'recorded_date' => '2026-12-15',
        ])->assertCreated();

        $this->postJson('/api/inorganic', [
            'category' => 'plastik',
            'weight_kg' => 3.5,
            'location_name' => 'Bank Sampah KKN',
            'recorded_date' => '2026-12-16',
        ])->assertCreated();

        $this->getJson('/api/inorganic?category=Plastik&start_date=2026-12-12&end_date=2026-12-17')
            ->assertOk()
            ->assertJsonPath('meta.total', 1)
            ->assertJsonPath('meta.total_weight_kg', 3.5)
            ->assertJsonPath('data.0.recorded_date', '2026-12-16');
    }

    public function test_endpoint_lama_iot_dan_post_v1_monitoring_anorganic_tidak_ada(): void
    {
        $this->postJson('/api/iot/anorganic', [])->assertNotFound();
        $this->getJson('/api/anorganic/latest')->assertNotFound();
        $this->postJson('/api/v1/monitoring/anorganic', [])->assertNotFound();
    }
}
