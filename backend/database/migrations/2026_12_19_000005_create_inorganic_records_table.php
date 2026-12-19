<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// 2.04 — Riwayat penimbangan anorganik dari timbangan NODE_04 atau input petugas
// (SDD 6.1 `inorganic_records`).
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('inorganic_records', function (Blueprint $table) {
            $table->id();
            // Lokasi terdaftar bila diketahui; form petugas mengisi nama lokasi bebas.
            $table->foreignId('location_id')->nullable()->constrained('locations')->restrictOnDelete();
            $table->string('location_name', 120);
            $table->foreignId('device_id')->nullable()->constrained('devices')->nullOnDelete();
            $table->unsignedBigInteger('external_entry_id')->nullable();
            $table->enum('category', ['plastik', 'kertas', 'logam', 'kaca']);
            $table->decimal('weight_kg', 8, 2);
            $table->enum('input_source', ['iot', 'manual'])->default('manual');
            $table->foreignId('created_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('operator_name', 120)->nullable();
            $table->string('notes', 500)->nullable();
            $table->date('recorded_date');
            $table->timestamp('recorded_at');
            $table->timestamp('created_at')->nullable()->useCurrent();

            $table->unique(['device_id', 'external_entry_id']);
            $table->index(['recorded_date', 'category']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('inorganic_records');
    }
};
