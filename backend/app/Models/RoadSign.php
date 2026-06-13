<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class RoadSign extends Model
{
    use HasFactory;

    protected $fillable = [
        'sign_group_id',
        'code',             // 1.1, 1.2, 2.1, etc.
        'name_uz',
        'name_ru',
        'name_en',
        'description_uz',
        'description_ru',
        'image',
        'is_active',
        'order',
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function group()
    {
        return $this->belongsTo(SignGroup::class, 'sign_group_id');
    }
}
