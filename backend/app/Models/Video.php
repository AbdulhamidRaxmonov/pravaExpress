<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Video extends Model
{
    use HasFactory;

    protected $fillable = [
        'video_category_id',
        'title_uz',
        'title_ru',
        'title_en',
        'description_uz',
        'description_ru',
        'youtube_id',       // YouTube video ID
        'thumbnail',
        'duration',         // seconds
        'is_premium',
        'is_active',
        'views_count',
        'order',
    ];

    protected $casts = [
        'is_premium' => 'boolean',
        'is_active' => 'boolean',
    ];

    public function videoCategory()
    {
        return $this->belongsTo(VideoCategory::class);
    }

    public function watchedBy()
    {
        return $this->hasMany(WatchedVideo::class);
    }
}
