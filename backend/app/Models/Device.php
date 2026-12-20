<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

// Satu baris per node ThingSpeak (SDD 6.1 `devices`).
#[Fillable([
    'device_code', 'name', 'type', 'location_id', 'thingspeak_channel_id',
    'max_height_cm', 'max_weight_kg', 'is_active',
])]
class Device extends Model
{
    public const TYPE_ORGANIC_BIN = 'organic_bin';

    public const TYPE_COMPOST = 'compost';

    public const TYPE_SCALE = 'scale';

    public function location(): BelongsTo
    {
        return $this->belongsTo(Location::class);
    }

    public function organicReadings(): HasMany
    {
        return $this->hasMany(OrganicReading::class);
    }

    public function compostReadings(): HasMany
    {
        return $this->hasMany(CompostReading::class);
    }

    public function inorganicRecords(): HasMany
    {
        return $this->hasMany(InorganicRecord::class);
    }

    /** @param  Builder<Device>  $query */
    public function scopeOfType(Builder $query, string $type): void
    {
        $query->where('type', $type);
    }

    protected function casts(): array
    {
        return [
            'max_height_cm' => 'float',
            'max_weight_kg' => 'float',
            'is_active' => 'boolean',
        ];
    }
}
