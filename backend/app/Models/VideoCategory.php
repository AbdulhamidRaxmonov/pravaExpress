<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class VideoCategory extends Model
{
    use HasFactory;

    protected $fillable = [
        'name_uz',
        'name_ru',
        'icon',
        'is_active',
        'order',
    ];

    public function videos()
    {
        return $this->hasMany(Video::class);
    }
}
