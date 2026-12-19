<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// 2.02 — Satu baris per node ThingSpeak (SDD 6.1 `devices`).
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('devices', function (Blueprint $table) {
            $table->id();
            $table->string('device_code', 32)->unique();
            $table->string('name', 120);
            $table->enum('type', ['organic_bin', 'compost', 'scale']);
            // Boleh kosong sampai tim Elektro memastikan lokasi tiap node (SDD 2.4).
            $table->foreignId('location_id')->nullable()->constrained('locations')->restrictOnDelete();
            $table->string('thingspeak_channel_id', 20)->nullable();
            $table->decimal('max_height_cm', 6, 2)->nullable();
            $table->decimal('max_weight_kg', 8, 2)->nullable();
            $table->boolean('is_active')->default(true);
            $table->timestamps();

            $table->index(['type', 'is_active']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('devices');
    }
};
