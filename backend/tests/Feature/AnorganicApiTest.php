<?php

namespace Tests\Feature;

use Tests\TestCase;

class AnorganicApiTest extends TestCase
{
    private array $data = ['device_code' => 'ANORG-BILIK-01', 'weight_kg' => 28.0, 'height_cm' => 41.6];

    protected function setUp(): void
    {
        parent::setUp();
        config(['iot.anorganic_api_key' => 'kunci-tes-anorganik']);
    }

    public function test_data_diterima_dan_tampil_di_latest(): void
    {
        $this->postJson('/api/iot/anorganic', $this->data, ['X-API-Key' => 'kunci-tes-anorganik'])->assertCreated();

        $this->getJson('/api/anorganic/latest')
            ->assertOk()
            ->assertJsonPath('devices.0.device_code', 'ANORG-BILIK-01');
    }

    public function test_api_key_salah_ditolak(): void
    {
        $this->postJson('/api/iot/anorganic', $this->data, ['X-API-Key' => 'salah'])->assertUnauthorized();
    }

    public function test_data_tidak_valid_ditolak(): void
    {
        $this->postJson('/api/iot/anorganic', ['weight_kg' => 900], ['X-API-Key' => 'kunci-tes-anorganik'])
            ->assertUnprocessable();
    }
}