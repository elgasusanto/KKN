<?php

namespace Tests\Feature;

use App\Models\OrganicReading;
use Database\Seeders\DeviceSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

class OrganicApiTest extends TestCase
{
    use RefreshDatabase;

    private array $data = ['device_code' => 'NODE_01', 'weight_kg' => 42.5, 'height_cm' => 58];

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DeviceSeeder::class);
        config(['iot.organic_api_key' => 'kunci-tes']);
    }

    public function test_data_diterima_dan_tampil_di_latest(): void
    {
        $this->postJson('/api/iot/organic', $this->data, ['X-API-Key' => 'kunci-tes'])->assertCreated();

        $this->getJson('/api/organic/latest')
            ->assertOk()
            ->assertJsonPath('devices.0.device_code', 'NODE_01');
    }

    public function test_entry_yang_sama_dari_perangkat_yang_sama_tidak_disimpan_dua_kali(): void
    {
        $payload = [...$this->data, 'external_entry_id' => 12345];

        $this->postJson('/api/iot/organic', $payload, ['X-API-Key' => 'kunci-tes'])
            ->assertCreated();
        $this->postJson('/api/iot/organic', [...$payload, 'weight_kg' => 25], ['X-API-Key' => 'kunci-tes'])
            ->assertOk()
            ->assertJsonPath('message', 'Data sensor sebelumnya sudah diterima')
            ->assertJsonPath('data.weight_kg', 42.5);

        $this->getJson('/api/organic/latest')
            ->assertOk()
            ->assertJsonCount(1, 'devices')
            ->assertJsonPath('devices.0.weight_kg', 42.5);
    }

    public function test_entry_yang_sama_dari_perangkat_berbeda_tetap_disimpan(): void
    {
        $this->postJson('/api/iot/organic', [...$this->data, 'external_entry_id' => 12345], ['X-API-Key' => 'kunci-tes'])
            ->assertCreated();
        $this->postJson('/api/iot/organic', [
            ...$this->data,
            'device_code' => 'NODE_03',
            'external_entry_id' => 12345,
        ], ['X-API-Key' => 'kunci-tes'])->assertCreated();

        $this->getJson('/api/organic/latest')->assertOk()->assertJsonCount(2, 'devices');
    }

    public function test_data_tersimpan_di_database_dan_tidak_hilang_saat_cache_dikosongkan(): void
    {
        $this->postJson('/api/iot/organic', [...$this->data, 'external_entry_id' => 7], ['X-API-Key' => 'kunci-tes'])
            ->assertCreated();

        Cache::flush();

        $this->assertSame(1, OrganicReading::count());
        $this->getJson('/api/organic/latest')
            ->assertOk()
            ->assertJsonPath('devices.0.device_code', 'NODE_01')
            ->assertJsonPath('devices.0.name', 'Tong Sampah Organik 1')
            ->assertJsonPath('devices.0.external_entry_id', 7);
    }

    public function test_latest_mengambil_waktu_pencatatan_terbaru_per_perangkat(): void
    {
        $kirim = fn (array $extra) => $this->postJson('/api/iot/organic', [...$this->data, ...$extra], ['X-API-Key' => 'kunci-tes']);

        $kirim(['weight_kg' => 30, 'recorded_at' => now()->utc()->subMinutes(5)->format('Y-m-d\TH:i:s\Z')])->assertCreated();
        // Data lebih lama yang datang terlambat tidak menggantikan data terbaru.
        $kirim(['weight_kg' => 10, 'recorded_at' => now()->utc()->subHour()->format('Y-m-d\TH:i:s\Z')])->assertCreated();

        $this->getJson('/api/organic/latest')
            ->assertOk()
            ->assertJsonCount(1, 'devices')
            ->assertJsonPath('devices.0.weight_kg', 30);
        $this->assertSame(2, OrganicReading::count());
    }

    public function test_api_key_salah_ditolak(): void
    {
        $this->postJson('/api/iot/organic', $this->data, ['X-API-Key' => 'salah'])->assertUnauthorized();
    }

    public function test_data_tidak_valid_ditolak(): void
    {
        $this->postJson('/api/iot/organic', ['weight_kg' => 900], ['X-API-Key' => 'kunci-tes'])
            ->assertUnprocessable();
    }
}
