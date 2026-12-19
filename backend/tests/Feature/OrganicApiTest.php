<?php

namespace Tests\Feature;

use Tests\TestCase;

class OrganicApiTest extends TestCase
{
    private array $data = ['device_code' => 'TMP-BILIK-02', 'weight_kg' => 42.5, 'height_cm' => 58];

    protected function setUp(): void
    {
        parent::setUp();
        config(['iot.organic_api_key' => 'kunci-tes']);
    }

    public function test_data_diterima_dan_tampil_di_latest(): void
    {
        $this->postJson('/api/iot/organic', $this->data, ['X-API-Key' => 'kunci-tes'])->assertCreated();

        $this->getJson('/api/organic/latest')
            ->assertOk()
            ->assertJsonPath('devices.0.device_code', 'TMP-BILIK-02');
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
            'device_code' => 'WRG-TITIK-01',
            'external_entry_id' => 12345,
        ], ['X-API-Key' => 'kunci-tes'])->assertCreated();

        $this->getJson('/api/organic/latest')->assertOk()->assertJsonCount(2, 'devices');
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
