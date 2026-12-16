<?php

namespace Tests\Feature;

use Tests\TestCase;

class AnorganicValidationTest extends TestCase
{
    private array $valid = [
        'device_code' => 'ANORG-BILIK-01',
        'weight_kg' => 28.0,
        'height_cm' => 41.6,
        'extra_data' => ['temp_c' => 31.2, 'moisture_pct' => 22.0, 'gas_ppm' => 45],
    ];

    protected function setUp(): void
    {
        parent::setUp();
        config(['iot.anorganic_api_key' => 'kunci-tes-anorganik']);
    }

    private function kirim(array $payload)
    {
        return $this->postJson('/api/iot/anorganic', $payload, ['X-API-Key' => 'kunci-tes-anorganik']);
    }

    public function test_payload_valid_diproses_dan_capacity_dihitung(): void
    {
        $this->kirim([...$this->valid, 'recorded_at' => now()->utc()->subMinute()->format('Y-m-d\TH:i:s\Z')])
            ->assertCreated()
            ->assertJsonPath('data.device_code', 'ANORG-BILIK-01')
            ->assertJsonPath('data.capacity_percent', 52)
            ->assertJsonPath('data.input_source', 'iot')
            ->assertJsonPath('data.extra_data.gas_ppm', 45);
    }

    public function test_kode_perangkat_dirapikan(): void
    {
        $this->kirim([...$this->valid, 'device_code' => '  anorg-bilik-01 '])
            ->assertCreated()
            ->assertJsonPath('data.device_code', 'ANORG-BILIK-01');
    }

    public function test_perangkat_tidak_terdaftar_ditolak(): void
    {
        $this->kirim([...$this->valid, 'device_code' => 'ANORG-BILIK-99'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('device_code');
    }

    public function test_format_kode_perangkat_salah_ditolak(): void
    {
        $this->kirim([...$this->valid, 'device_code' => 'ANORG-1'])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('device_code');
    }

    public function test_perangkat_nonaktif_ditolak(): void
    {
        config(['iot.anorganic_devices.ANORG-BILIK-03.is_active' => false]);

        $this->kirim([...$this->valid, 'device_code' => 'ANORG-BILIK-03'])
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

    public function test_titik_warga_pakai_batas_sendiri(): void
    {
        $this->kirim([...$this->valid, 'device_code' => 'ANORG-TITIK-01', 'weight_kg' => 60, 'height_cm' => 30])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('weight_kg');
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

        $this->kirim([...$payload, 'distance_cm' => 30])
            ->assertCreated()
            ->assertJsonPath('data.height_cm', 50)
            ->assertJsonPath('data.capacity_percent', 62.5);
    }

    public function test_data_ditolak_tidak_tersimpan(): void
    {
        $this->kirim([...$this->valid, 'weight_kg' => 900])->assertUnprocessable();

        $this->getJson('/api/anorganic/latest')->assertOk()->assertJsonCount(0, 'devices');
    }
}