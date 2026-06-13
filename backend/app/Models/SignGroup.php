<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class SignGroup extends Model
{
    use HasFactory;

    protected $fillable = [
        'name_uz',
        'name_ru',
        'name_en',
        'code',         // warning, priority, prohibitory, mandatory, info
        'icon',
        'color',        // Hex color for UI
        'is_active',
        'order',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function signs()
    {
        return $this->hasMany(RoadSign::class);
    }
}
