<?php

namespace Tests\Feature;

use App\Models\CompostReading;
use App\Models\Device;
use App\Models\InorganicRecord;
use App\Models\Location;
use App\Models\OrganicReading;
use App\Models\User;
use Database\Seeders\DeviceSeeder;
use Illuminate\Database\QueryException;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

// 2.05 — Pengujian penyimpanan, pembacaan, dan relasi tabel (SDD 6).
class DatabaseStrukturTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(DeviceSeeder::class);
    }

    private function device(string $code): Device
    {
        return Device::where('device_code', $code)->firstOrFail();
    }

    public function test_seeder_mengisi_lokasi_dan_perangkat_serta_aman_diulang(): void
    {
        $this->seed(DeviceSeeder::class);

        $this->assertSame(3, Location::count());
        $this->assertSame(4, Device::count());

        $organik = Location::where('code', 'ORGANIK')->firstOrFail();
        $this->assertEqualsWithDelta(-6.9372778, $organik->latitude, 1e-7);
        $this->assertEqualsWithDelta(107.5539722, $organik->longitude, 1e-7);
        $this->assertTrue($organik->is_monitored);

        $this->assertSame(
            ['NODE_01' => 'organic_bin', 'NODE_02' => 'compost', 'NODE_03' => 'organic_bin', 'NODE_04' => 'scale'],
            Device::orderBy('device_code')->pluck('type', 'device_code')->all(),
        );
    }

    public function test_pembacaan_organik_tersimpan_dan_terbaca_lewat_relasi(): void
    {
        $node = $this->device('NODE_01');
        $node->organicReadings()->create([
            'external_entry_id' => 101,
            'weight_kg' => 12.5,
            'distance_cm' => 40,
            'fill_percent' => 50,
            'status' => 'TERSEDIA',
            'recorded_at' => now(),
        ]);

        $reading = OrganicReading::firstOrFail();
        $this->assertSame('NODE_01', $reading->device->device_code);
        $this->assertSame(12.5, $reading->weight_kg);
        $this->assertSame('iot', $reading->fresh()->input_source);
        $this->assertCount(1, $node->organicReadings);
    }

    public function test_entry_thingspeak_yang_sama_ditolak_database(): void
    {
        $node = $this->device('NODE_01');
        $data = ['external_entry_id' => 5, 'weight_kg' => 1, 'recorded_at' => now()];
        $node->organicReadings()->create($data);

        $this->expectException(UniqueConstraintViolationException::class);
        $node->organicReadings()->create($data);
    }

    public function test_input_manual_tanpa_entry_id_boleh_berulang(): void
    {
        $node = $this->device('NODE_01');
        $user = User::factory()->create(['role' => User::ROLE_PETUGAS]);

        foreach ([1, 2] as $berat) {
            $node->organicReadings()->create([
                'weight_kg' => $berat,
                'input_source' => 'manual',
                'created_by' => $user->id,
                'recorded_at' => now(),
            ]);
        }

        $this->assertSame(2, $user->organicReadings()->count());
    }

    public function test_entry_id_yang_sama_boleh_di_perangkat_berbeda(): void
    {
        $data = ['external_entry_id' => 9, 'weight_kg' => 1, 'recorded_at' => now()];
        $this->device('NODE_01')->organicReadings()->create($data);
        $this->device('NODE_03')->organicReadings()->create($data);

        $this->assertSame(2, OrganicReading::count());
    }

    public function test_pembacaan_kompos_tersimpan(): void
    {
        $this->device('NODE_02')->compostReadings()->create([
            'external_entry_id' => 1,
            'temperature_c' => 54.8,
            'soil_adc' => 2100,
            'humidity_pct' => 51.4,
            'recorded_at' => now(),
        ]);

        $reading = CompostReading::with('device')->firstOrFail();
        $this->assertSame('NODE_02', $reading->device->device_code);
        $this->assertSame(54.8, $reading->temperature_c);
    }

    public function test_catatan_anorganik_dari_timbangan_dan_manual(): void
    {
        $user = User::factory()->create(['role' => User::ROLE_PETUGAS]);
        $base = ['location_name' => 'Bank Sampah', 'category' => 'plastik', 'recorded_date' => '2026-12-18', 'recorded_at' => now()];

        InorganicRecord::create([...$base, 'device_id' => $this->device('NODE_04')->id, 'external_entry_id' => 1, 'weight_kg' => 2, 'input_source' => 'iot']);
        InorganicRecord::create([...$base, 'weight_kg' => 3, 'created_by' => $user->id, 'operator_name' => $user->name]);

        $this->assertSame(1, $this->device('NODE_04')->inorganicRecords()->count());
        $this->assertSame(1, $user->inorganicRecords()->count());
        $this->assertSame(5.0, (float) InorganicRecord::sum('weight_kg'));
    }

    public function test_perangkat_yang_punya_riwayat_tidak_bisa_dihapus(): void
    {
        $node = $this->device('NODE_01');
        $node->organicReadings()->create(['weight_kg' => 1, 'recorded_at' => now()]);

        $this->expectException(QueryException::class);
        $node->delete();
    }

    public function test_lokasi_yang_punya_perangkat_tidak_bisa_dihapus(): void
    {
        $lokasi = Location::where('code', 'ORGANIK')->firstOrFail();
        $this->device('NODE_01')->update(['location_id' => $lokasi->id]);

        $this->expectException(QueryException::class);
        $lokasi->delete();
    }

    public function test_menghapus_user_tidak_menghapus_riwayat(): void
    {
        $user = User::factory()->create(['role' => User::ROLE_PETUGAS]);
        $reading = $this->device('NODE_01')->organicReadings()->create([
            'weight_kg' => 1,
            'input_source' => 'manual',
            'created_by' => $user->id,
            'recorded_at' => now(),
        ]);

        $user->delete();

        $this->assertNull($reading->fresh()->created_by);
    }
}
