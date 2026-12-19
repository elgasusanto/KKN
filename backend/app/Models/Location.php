<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

// Titik lokasi di peta (SDD 6.1 `locations`).
#[Fillable(['code', 'name', 'kind', 'latitude', 'longitude', 'description', 'is_monitored'])]
class Location extends Model
{
    public function devices(): HasMany
    {
        return $this->hasMany(Device::class);
    }

    public function inorganicRecords(): HasMany
    {
        return $this->hasMany(InorganicRecord::class);
    }

    protected function casts(): array
    {
        return [
            'latitude' => 'float',
            'longitude' => 'float',
            'is_monitored' => 'boolean',
        ];
    }
}
