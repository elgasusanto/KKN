<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

// Riwayat pengomposan dari NODE_02 (SDD 6.1 `compost_readings`).
#[Fillable(['device_id', 'external_entry_id', 'temperature_c', 'soil_adc', 'humidity_pct', 'recorded_at'])]
class CompostReading extends Model
{
    public const UPDATED_AT = null;

    public function device(): BelongsTo
    {
        return $this->belongsTo(Device::class);
    }

    protected function casts(): array
    {
        return [
            'external_entry_id' => 'integer',
            'temperature_c' => 'float',
            'soil_adc' => 'float',
            'humidity_pct' => 'float',
            'recorded_at' => 'datetime',
        ];
    }
}
