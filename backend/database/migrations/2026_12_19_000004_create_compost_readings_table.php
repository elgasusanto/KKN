<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// 2.05 — Riwayat suhu, nilai tanah, dan kelembapan pengomposan (SDD 6.1 `compost_readings`).
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('compost_readings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('device_id')->constrained('devices')->restrictOnDelete();
            $table->unsignedBigInteger('external_entry_id');
            $table->decimal('temperature_c', 5, 2)->nullable();
            $table->decimal('soil_adc', 8, 2)->nullable();
            $table->decimal('humidity_pct', 5, 2)->nullable();
            $table->timestamp('recorded_at');
            $table->timestamp('created_at')->nullable()->useCurrent();

            $table->unique(['device_id', 'external_entry_id']);
            $table->index(['device_id', 'recorded_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('compost_readings');
    }
};
