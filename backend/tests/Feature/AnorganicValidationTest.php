<?php

namespace Tests\Feature;

use App\Services\AnorganicReadingStore;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

class AnorganicValidationTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
    }

    public function test_teks_input_dirapikan_dan_disimpan_sebagai_manual(): void
    {
        $response = $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => '  Kertas  ',
            'weight_kg' => 4.256,
            'location' => '  Bank Sampah RW 01  ',
            'operator_name' => '  Siti Aminah  ',
            'notes' => '   ',
        ]);

        $response->assertCreated()
            ->assertJsonPath('data.waste_type', 'kertas')
            ->assertJsonPath('data.weight_kg', 4.26)
            ->assertJsonPath('data.location', 'Bank Sampah RW 01')
            ->assertJsonPath('data.created_by', 'Siti Aminah')
            ->assertJsonPath('data.input_source', 'manual')
            ->assertJsonPath('data.notes', null);
    }

    public function test_field_wajib_kosong_ditolak(): void
    {
        $this->postJson('/api/v1/monitoring/anorganic', [])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['waste_type', 'weight_kg', 'location', 'operator_name']);
    }

    public function test_kategori_sampah_di_luar_daftar_ditolak(): void
    {
        $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => 'organik',
            'weight_kg' => 2.5,
            'location' => 'Bank Sampah RW 02',
            'operator_name' => 'Andi',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['waste_type']);
    }

    public function test_berat_nol_negatif_atau_bukan_angka_ditolak(): void
    {
        $base = [
            'waste_type' => 'plastik',
            'location' => 'Bank Sampah RW 02',
            'operator_name' => 'Andi',
        ];

        $this->postJson('/api/v1/monitoring/anorganic', $base + ['weight_kg' => 0])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['weight_kg']);

        $this->postJson('/api/v1/monitoring/anorganic', $base + ['weight_kg' => -0.5])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['weight_kg']);

        $this->postJson('/api/v1/monitoring/anorganic', $base + ['weight_kg' => 'bukan-angka'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['weight_kg']);

        $this->postJson('/api/v1/monitoring/anorganic', $base + ['weight_kg' => 10001])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['weight_kg']);
    }

    public function test_timestamp_tidak_valid_ditolak(): void
    {
        $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => 'logam',
            'weight_kg' => 3.5,
            'location' => 'Bank Sampah RW 04',
            'operator_name' => 'Rina',
            'recorded_at' => 'bukan-tanggal',
        ])->assertUnprocessable()
            ->assertJsonValidationErrors(['recorded_at']);
    }

    public function test_timestamp_utc_dikonversi_ke_wib(): void
    {
        $response = $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => 'kaca',
            'weight_kg' => 2.5,
            'location' => 'Bank Sampah RW 04',
            'operator_name' => 'Rina',
            'recorded_at' => '2026-12-17T03:00:00Z',
        ]);

        $response->assertCreated();
        $recordedAt = $response->json('data.recorded_at');
        $this->assertStringStartsWith('2026-12-17T10:00:00', $recordedAt);
        $this->assertStringEndsWith('+07:00', $recordedAt);
    }

    public function test_timestamp_kosong_diisi_waktu_wib_sekarang(): void
    {
        $response = $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => 'kertas',
            'weight_kg' => 1.5,
            'location' => 'Bank Sampah RW 05',
            'operator_name' => 'Dina',
        ]);

        $response->assertCreated();
        $this->assertStringEndsWith('+07:00', $response->json('data.recorded_at'));
    }

    public function test_dua_input_manual_tersimpan_berurutan_tanpa_menimpa(): void
    {
        $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => 'plastik',
            'weight_kg' => 2.5,
            'location' => 'Bank Sampah RW 01',
            'operator_name' => 'Budi',
        ])->assertCreated();

        $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => 'kertas',
            'weight_kg' => 3.5,
            'location' => 'Bank Sampah RW 01',
            'operator_name' => 'Budi',
        ])->assertCreated();

        $all = app(AnorganicReadingStore::class)->all();
        $this->assertCount(2, $all);
        $this->assertSame('kertas', $all[0]['waste_type']);
        $this->assertSame('plastik', $all[1]['waste_type']);
    }

    public function test_data_ditolak_tidak_tersimpan(): void
    {
        $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => 'plastik',
            'weight_kg' => -2,
            'location' => 'Bank Sampah RW 01',
            'operator_name' => 'Budi',
        ])->assertUnprocessable();

        $this->assertSame([], app(AnorganicReadingStore::class)->all());
    }
}
