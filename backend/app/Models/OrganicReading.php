<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

// Riwayat pembacaan tong organik (SDD 6.1 `organic_readings`).
#[Fillable([
    'device_id', 'external_entry_id', 'weight_kg', 'distance_cm', 'height_cm',
    'fill_percent', 'status', 'extra_data', 'input_source', 'created_by', 'notes', 'recorded_at',
])]
class OrganicReading extends Model
{
    // Riwayat tidak pernah diubah, jadi tidak ada kolom updated_at.
    public const UPDATED_AT = null;

    public function device(): BelongsTo
    {
        return $this->belongsTo(Device::class);
    }

    public function creator(): BelongsTo
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    protected function casts(): array
    {
        return [
            'external_entry_id' => 'integer',
            'weight_kg' => 'float',
            'distance_cm' => 'float',
            'height_cm' => 'float',
            'fill_percent' => 'float',
            'extra_data' => 'array',
            'recorded_at' => 'datetime',
        ];
    }
}
