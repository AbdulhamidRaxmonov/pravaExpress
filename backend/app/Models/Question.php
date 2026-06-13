<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class Question extends Model
{
    use HasFactory;

    protected $fillable = [
        'ticket_id',
        'category_id',
        'question_uz',
        'question_ru',
        'question_en',
        'image',            // Savol rasmi
        'explanation_uz',   // To'g'ri javob tushuntirishi
        'explanation_ru',
        'options',          // JSON: [{text_uz, text_ru, is_correct}]
        'correct_option',   // 0-3 index
        'topic',            // Mavzu: signs, rules, priority, etc.
        'difficulty',       // easy, medium, hard
        'is_active',
        'order',
    ];

    protected $casts = [
        'options' => 'array',
        'is_active' => 'boolean',
    ];

    public function ticket()
    {
        return $this->belongsTo(Ticket::class);
    }

    public function category()
    {
        return $this->belongsTo(Category::class);
    }

    public function favoritedBy()
    {
        return $this->belongsToMany(User::class, 'favorite_questions');
    }

    public function userAnswers()
    {
        return $this->hasMany(UserAnswer::class);
    }
}
