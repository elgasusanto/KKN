<?php

namespace Tests\Feature;

use App\Models\User;
use App\Services\AnorganicReadingStore;
use Carbon\Carbon;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AnorganicTanggalTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();

        // 17 Des 2026 18:00 UTC = 18 Des 2026 01:00 WIB.
        Carbon::setTestNow(Carbon::parse('2026-12-17T18:00:00Z'));

        Sanctum::actingAs(
            User::factory()->create(['role' => User::ROLE_PETUGAS]),
            ['petugas']
        );
    }

    protected function tearDown(): void
    {
        Carbon::setTestNow();
        parent::tearDown();
    }

    /**
     * @param  array<string, mixed>  $extra
     * @return array<string, mixed>
     */
    private function payload(array $extra = []): array
    {
        return $extra + [
            'category' => 'plastik',
            'weight_kg' => 3.5,
            'location_name' => 'Bank Sampah RW 01',
        ];
    }

    public function test_recorded_date_hari_ini_menurut_wib_diterima(): void
    {
        // Di UTC masih tanggal 17, tapi di WIB sudah tanggal 18.
        $this->postJson('/api/inorganic', $this->payload(['recorded_date' => '2026-12-18']))
            ->assertCreated()
            ->assertJsonPath('data.recorded_date', '2026-12-18');
    }

    public function test_recorded_date_masa_depan_ditolak(): void
    {
        $this->postJson('/api/inorganic', $this->payload(['recorded_date' => '2026-12-19']))
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['recorded_date']);

        $this->postJson('/api/inorganic', $this->payload(['recorded_date' => '2030-01-01']))
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['recorded_date']);

        $this->assertSame([], app(AnorganicReadingStore::class)->all());
    }

    public function test_recorded_at_masa_depan_ditolak_tapi_selisih_jam_kecil_diterima(): void
    {
        $this->postJson('/api/inorganic', $this->payload(['recorded_at' => '2026-12-17T19:00:00Z']))
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['recorded_at']);

        // Jam HP petugas 2 menit lebih cepat dari server: masih diterima.
        $this->postJson('/api/inorganic', $this->payload(['recorded_at' => '2026-12-17T18:02:00Z']))
            ->assertCreated();
    }

    public function test_recorded_date_dan_recorded_at_yang_tidak_cocok_ditolak(): void
    {
        $this->postJson('/api/inorganic', $this->payload([
            'recorded_date' => '2026-01-01',
            'recorded_at' => '2026-12-17T03:00:00Z',
        ]))->assertUnprocessable()
            ->assertJsonValidationErrors(['recorded_date']);

        $this->assertSame([], app(AnorganicReadingStore::class)->all());
    }

    public function test_recorded_date_dan_recorded_at_yang_cocok_diterima(): void
    {
        // 17:30 UTC = 18 Des 00:30 WIB, jadi tanggal WIB-nya 2026-12-18.
        $this->postJson('/api/inorganic', $this->payload([
            'recorded_date' => '2026-12-18',
            'recorded_at' => '2026-12-17T17:30:00Z',
        ]))->assertCreated()
            ->assertJsonPath('data.recorded_date', '2026-12-18');
    }
}
