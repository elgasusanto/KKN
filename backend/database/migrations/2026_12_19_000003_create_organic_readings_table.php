<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// 2.03 — Riwayat pembacaan tong organik (SDD 6.1 `organic_readings`).
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('organic_readings', function (Blueprint $table) {
            $table->id();
            $table->foreignId('device_id')->constrained('devices')->restrictOnDelete();
            $table->unsignedBigInteger('external_entry_id')->nullable();
            $table->decimal('weight_kg', 8, 2);
            $table->decimal('distance_cm', 6, 2)->nullable();
            $table->decimal('height_cm', 6, 2)->nullable();
            $table->decimal('fill_percent', 5, 2)->nullable();
            $table->string('status', 32)->nullable();
            $table->json('extra_data')->nullable();
            $table->enum('input_source', ['iot', 'manual'])->default('iot');
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('notes', 255)->nullable();
            $table->timestamp('recorded_at');
            $table->timestamp('created_at')->nullable()->useCurrent();

            // Data ThingSpeak yang sama tidak boleh tersimpan dua kali. Input manual
            // berisi NULL, dan NULL boleh berulang pada unique index.
            $table->unique(['device_id', 'external_entry_id']);
            $table->index(['device_id', 'recorded_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('organic_readings');
    }
};
