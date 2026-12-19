<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

// Riwayat penimbangan anorganik (SDD 6.1 `inorganic_records`).
#[Fillable([
    'location_id', 'location_name', 'device_id', 'external_entry_id', 'category', 'weight_kg',
    'input_source', 'created_by', 'operator_name', 'notes', 'recorded_date', 'recorded_at',
])]
class InorganicRecord extends Model
{
    public const UPDATED_AT = null;

    public function location(): BelongsTo
    {
        return $this->belongsTo(Location::class);
    }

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
            'recorded_date' => 'date:Y-m-d',
            'recorded_at' => 'datetime',
        ];
    }
}
