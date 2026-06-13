<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Ticket extends Model
{
    use HasFactory;

    protected $fillable = [
        'category_id',
        'number',           // Bilet raqami (1-70)
        'title_uz',
        'title_ru',
        'is_active',
        'questions_count',  // Cache: savollar soni
    ];

    protected $casts = [
        'is_active' => 'boolean',
    ];

    public function category()
    {
        return $this->belongsTo(Category::class);
    }

    public function questions()
    {
        return $this->hasMany(Question::class)->orderBy('order');
    }

    public function examResults()
    {
        return $this->hasMany(ExamResult::class);
    }
}
