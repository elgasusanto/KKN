<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

class AnorganicApiTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
    }

    public function test_input_manual_valid_diterima_tanpa_api_key(): void
    {
        $response = $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => 'Plastik',
            'weight_kg' => 12.5,
            'location' => 'Bank Sampah RW 03',
            'operator_name' => 'Budi Santoso',
            'recorded_at' => '2026-12-17T08:30:00Z',
            'notes' => 'Botol PET bersih',
        ]);

        $response->assertCreated()
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('data.waste_type', 'plastik')
            ->assertJsonPath('data.weight_kg', 12.5)
            ->assertJsonPath('data.location', 'Bank Sampah RW 03')
            ->assertJsonPath('data.input_source', 'manual')
            ->assertJsonPath('data.created_by', 'Budi Santoso')
            ->assertJsonPath('data.notes', 'Botol PET bersih');
    }

    public function test_input_manual_tidak_valid_ditolak(): void
    {
        $response = $this->postJson('/api/v1/monitoring/anorganic', [
            'waste_type' => '',
            'weight_kg' => -5,
        ]);

        $response->assertUnprocessable()
            ->assertJsonValidationErrors(['waste_type', 'weight_kg', 'location', 'operator_name']);
    }

    public function test_endpoint_iot_anorganic_lama_sudah_tidak_ada(): void
    {
        $response = $this->postJson('/api/iot/anorganic', []);

        $response->assertNotFound();
    }
}
