<?php

namespace Tests\Feature;

use App\Models\Device;
use Database\Seeders\DeviceSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

// Tes validasi & pengolahan payload IoT (SDD 7.2). Perangkat dari DeviceSeeder.
class OrganicValidationTest extends TestCase
{
    use RefreshDatabase;

    private array $valid = [
        'device_code' => 'NODE_01',
        'weight_kg' => 52.6,
        'height_cm' => 57.6,
        'extra_data' => ['temp_c' => 54.8, 'moisture_pct' => 51.4, 'gas_ppm' => 165],
    ];

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DeviceSeeder::class);
        config(['iot.organic_api_key' => 'kunci-tes']);
    }

    private function kirim(array $payload)
    {
        return $this->postJson('/api/iot/organic', $payload, ['X-API-Key' => 'kunci-tes']);
    }

    public function test_payload_valid_diproses_dan_capacity_dihitung(): void
    {
        $this->kirim([...$this->valid, 'recorded_at' => now()->utc()->subMinute()->format('Y-m-d\TH:i:s\Z')])
            ->assertCreated()
            ->assertJsonPath('data.device_code', 'NODE_01')
            ->assertJsonPath('data.capacity_percent', 72)
            ->assertJsonPath('data.input_source', 'iot')
            ->assertJsonPath('data.extra_data.gas_ppm', 165);
    }

    public function test_kode_perangkat_dirapikan(): void
    {
        $this->kirim([...$this->valid, 'device_code' => '  node_01 '])
            ->assertCreated()
            ->assertJsonPath('data.device_code', 'NODE_01');
    }

    public function test_perangkat_tidak_terdaftar_ditolak(): void
    {
        $this->kirim([...$this->valid, 'device_code' => 'NODE_99'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('device_code');
    }

    public function test_format_kode_perangkat_salah_ditolak(): void
    {
        $this->kirim([...$this->valid, 'device_code' => 'BILIK-2'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('device_code');
    }

    public function test_perangkat_nonaktif_ditolak(): void
    {
        Device::where('device_code', 'NODE_03')->update(['is_active' => false]);

        $this->kirim([...$this->valid, 'device_code' => 'NODE_03'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('device_code');
    }

    public function test_field_wajib_kosong_ditolak(): void
    {
        $this->kirim([])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['device_code', 'weight_kg', 'height_cm']);
    }

    public function test_nilai_tidak_wajar_ditolak(): void
    {
        $this->kirim([...$this->valid, 'weight_kg' => 300])->assertJsonValidationErrors('weight_kg');
        $this->kirim([...$this->valid, 'weight_kg' => -1])->assertJsonValidationErrors('weight_kg');
        $this->kirim([...$this->valid, 'height_cm' => 120])->assertJsonValidationErrors('height_cm');
        $this->kirim([...$this->valid, 'weight_kg' => 'abc'])->assertJsonValidationErrors('weight_kg');
    }

    public function test_tiap_perangkat_pakai_batas_sendiri(): void
    {
        // Batas berat diambil dari tabel devices: 45 kg (+10%), jadi 60 kg tidak wajar.
        Device::where('device_code', 'NODE_03')->update(['max_weight_kg' => 45]);

        $this->kirim([...$this->valid, 'device_code' => 'NODE_03', 'weight_kg' => 60, 'height_cm' => 30])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('weight_kg');
    }

    public function test_perangkat_bukan_tong_organik_ditolak(): void
    {
        // NODE_02 (pengomposan) dan NODE_04 (timbangan) punya endpoint sendiri.
        $this->kirim([...$this->valid, 'device_code' => 'NODE_02'])->assertJsonValidationErrors('device_code');
        $this->kirim([...$this->valid, 'device_code' => 'NODE_04'])->assertJsonValidationErrors('device_code');
    }

    public function test_ditolak_bila_tinggi_maksimum_wadah_belum_diatur(): void
    {
        Device::where('device_code', 'NODE_01')->update(['max_height_cm' => null]);

        $this->kirim($this->valid)
            ->assertUnprocessable()
            ->assertJsonValidationErrors('device_code');
    }

    public function test_extra_data_tidak_valid_ditolak(): void
    {
        $this->kirim([...$this->valid, 'extra_data' => ['temp_c' => 500]])->assertJsonValidationErrors('extra_data.temp_c');
        $this->kirim([...$this->valid, 'extra_data' => ['moisture_pct' => 120]])->assertJsonValidationErrors('extra_data.moisture_pct');
        $this->kirim([...$this->valid, 'extra_data' => ['aneh' => 1]])->assertJsonValidationErrors('extra_data');
        $this->kirim([...$this->valid, 'extra_data' => 'teks'])->assertJsonValidationErrors('extra_data');
    }

    public function test_timestamp_tidak_valid_ditolak(): void
    {
        $this->kirim([...$this->valid, 'recorded_at' => now()->utc()->addHour()->format('Y-m-d\TH:i:s\Z')])
            ->assertJsonValidationErrors('recorded_at');
        $this->kirim([...$this->valid, 'recorded_at' => now()->utc()->subDays(30)->format('Y-m-d\TH:i:s\Z')])
            ->assertJsonValidationErrors('recorded_at');
        $this->kirim([...$this->valid, 'recorded_at' => 'kemarin sore'])
            ->assertJsonValidationErrors('recorded_at');
    }

    public function test_timestamp_kosong_diisi_waktu_server(): void
    {
        $this->kirim($this->valid)->assertCreated()->assertJsonStructure(['data' => ['recorded_at']]);
    }

    public function test_distance_cm_dikonversi_jadi_height_cm(): void
    {
        $payload = $this->valid;
        unset($payload['height_cm']);

        // tinggi maksimal tong 80 cm, jarak kosong 30 cm -> tinggi tumpukan 50 cm
        $this->kirim([...$payload, 'distance_cm' => 30])
            ->assertCreated()
            ->assertJsonPath('data.height_cm', 50)
            ->assertJsonPath('data.capacity_percent', 62.5);
    }

    public function test_data_ditolak_tidak_tersimpan(): void
    {
        $this->kirim([...$this->valid, 'weight_kg' => 900])->assertUnprocessable();

        $this->getJson('/api/organic/latest')->assertOk()->assertJsonCount(0, 'devices');
    }
}
