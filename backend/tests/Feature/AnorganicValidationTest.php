<?php

namespace Tests\Feature;

use App\Models\User;
use App\Services\AnorganicReadingStore;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AnorganicValidationTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
    }

    private function actingAsPetugas(string $name = 'Siti Aminah'): User
    {
        $user = User::factory()->create([
            'name' => $name,
            'role' => User::ROLE_PETUGAS,
        ]);

        Sanctum::actingAs($user, ['petugas']);

        return $user;
    }

    public function test_teks_input_dirapikan_dan_recorded_by_tidak_bisa_dipalsukan(): void
    {
        $user = $this->actingAsPetugas('Siti Aminah');

        $response = $this->postJson('/api/inorganic', [
            'category' => '  Kertas  ',
            'weight_kg' => 4.256,
            'location_name' => '  Bank Sampah RW 01  ',
            'recorded_by' => 'Nama Palsu',
            'operator_name' => 'Nama Palsu Lain',
            'notes' => '   ',
        ]);

        $response->assertCreated()
            ->assertJsonPath('data.category', 'kertas')
            ->assertJsonPath('data.weight_kg', 4.26)
            ->assertJsonPath('data.location_name', 'Bank Sampah RW 01')
            ->assertJsonPath('data.recorded_by', 'Siti Aminah')
            ->assertJsonPath('data.created_by', $user->id)
            ->assertJsonPath('data.input_source', 'manual')
            ->assertJsonPath('data.device_code', 'MANUAL_BS')
            ->assertJsonPath('data.notes', null);
    }

    public function test_field_wajib_kosong_ditolak(): void
    {
        $this->actingAsPetugas();

        $this->postJson('/api/inorganic', [])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['category', 'weight_kg', 'location_name']);
    }

    public function test_kategori_sampah_di_luar_daftar_ditolak(): void
    {
        $this->actingAsPetugas();

        $this->postJson('/api/inorganic', [
            'category' => 'organik',
            'weight_kg' => 2.5,
            'location_name' => 'Bank Sampah RW 02',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['category']);
    }

    public function test_berat_nol_negatif_atau_bukan_angka_ditolak(): void
    {
        $this->actingAsPetugas();

        $base = [
            'category' => 'plastik',
            'location_name' => 'Bank Sampah RW 02',
        ];

        $this->postJson('/api/inorganic', $base + ['weight_kg' => 0])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['weight_kg']);

        $this->postJson('/api/inorganic', $base + ['weight_kg' => -0.5])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['weight_kg']);

        $this->postJson('/api/inorganic', $base + ['weight_kg' => 'bukan-angka'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['weight_kg']);

        $this->postJson('/api/inorganic', $base + ['weight_kg' => 10001])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['weight_kg']);
    }

    public function test_recorded_date_dan_timestamp_tidak_valid_ditolak(): void
    {
        $this->actingAsPetugas();

        $this->postJson('/api/inorganic', [
            'category' => 'logam',
            'weight_kg' => 3.5,
            'location_name' => 'Bank Sampah RW 04',
            'recorded_date' => '17-12-2026',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['recorded_date']);

        $this->postJson('/api/inorganic', [
            'category' => 'logam',
            'weight_kg' => 3.5,
            'location_name' => 'Bank Sampah RW 04',
            'recorded_at' => 'bukan-tanggal',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['recorded_at']);
    }

    public function test_timestamp_utc_dikonversi_ke_wib_dan_mengisi_recorded_date(): void
    {
        $this->actingAsPetugas();

        $response = $this->postJson('/api/inorganic', [
            'category' => 'kaca',
            'weight_kg' => 2.5,
            'location_name' => 'Bank Sampah RW 04',
            'recorded_at' => '2026-12-17T03:00:00Z',
        ]);

        $response->assertCreated()
            ->assertJsonPath('data.recorded_date', '2026-12-17');

        $recordedAt = $response->json('data.recorded_at');
        $this->assertStringStartsWith('2026-12-17T10:00:00', $recordedAt);
        $this->assertStringEndsWith('+07:00', $recordedAt);
    }

    public function test_timestamp_kosong_diisi_waktu_wib_sekarang(): void
    {
        $this->actingAsPetugas();

        $response = $this->postJson('/api/inorganic', [
            'category' => 'kertas',
            'weight_kg' => 1.5,
            'location_name' => 'Bank Sampah RW 05',
        ]);

        $response->assertCreated();
        $this->assertMatchesRegularExpression('/^\d{4}-\d{2}-\d{2}$/', $response->json('data.recorded_date'));
        $this->assertStringEndsWith('+07:00', $response->json('data.recorded_at'));
        $this->assertStringEndsWith('+07:00', $response->json('data.created_at'));
    }

    public function test_dua_input_manual_tersimpan_berurutan_tanpa_menimpa(): void
    {
        $this->actingAsPetugas('Budi');

        $this->postJson('/api/inorganic', [
            'category' => 'plastik',
            'weight_kg' => 2.5,
            'location_name' => 'Bank Sampah RW 01',
        ])->assertCreated();

        $this->postJson('/api/inorganic', [
            'category' => 'kertas',
            'weight_kg' => 3.5,
            'location_name' => 'Bank Sampah RW 01',
        ])->assertCreated();

        $all = app(AnorganicReadingStore::class)->all();
        $this->assertCount(2, $all);
        $this->assertSame('kertas', $all[0]['category']);
        $this->assertSame('plastik', $all[1]['category']);
    }

    public function test_data_ditolak_tidak_tersimpan(): void
    {
        $this->actingAsPetugas();

        $this->postJson('/api/inorganic', [
            'category' => 'plastik',
            'weight_kg' => -2,
            'location_name' => 'Bank Sampah RW 01',
        ])->assertUnprocessable();

        $this->assertSame([], app(AnorganicReadingStore::class)->all());
    }

    public function test_filter_tanggal_tidak_valid_ditolak(): void
    {
        $this->getJson('/api/inorganic?start_date=2026-12-20&end_date=2026-12-10')
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['end_date']);
    }
}
