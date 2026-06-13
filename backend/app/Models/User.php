<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Tymon\JWTAuth\Contracts\JWTSubject;

class User extends Authenticatable implements JWTSubject
{
    use HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'phone',
        'email',
        'password',
        'avatar',
        'language',        // uz, ru, en
        'region',          // O'zbekiston viloyatlari
        'is_premium',
        'premium_expires_at',
        'fcm_token',       // Firebase push notification token
        'is_active',
        'last_seen_at',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected $casts = [
        'email_verified_at' => 'datetime',
        'premium_expires_at' => 'datetime',
        'last_seen_at' => 'datetime',
        'is_premium' => 'boolean',
        'is_active' => 'boolean',
        'password' => 'hashed',
    ];

    // JWT
    public function getJWTIdentifier()
    {
        return $this->getKey();
    }

    public function getJWTCustomClaims()
    {
        return [];
    }

    // Relationships
    public function examResults()
    {
        return $this->hasMany(ExamResult::class);
    }

    public function practiceResults()
    {
        return $this->hasMany(PracticeResult::class);
    }

    public function userProgress()
    {
        return $this->hasMany(UserProgress::class);
    }

    public function watchedVideos()
    {
        return $this->hasMany(WatchedVideo::class);
    }

    public function favoriteQuestions()
    {
        return $this->belongsToMany(Question::class, 'favorite_questions');
    }

    public function isPremiumActive(): bool
    {
        if (!$this->is_premium) return false;
        if ($this->premium_expires_at && $this->premium_expires_at->isPast()) return false;
        return true;
    }
}
