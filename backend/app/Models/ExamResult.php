<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class ExamResult extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'ticket_id',
        'exam_type',            // practice, mock_exam, marathon
        'total_questions',
        'correct_answers',
        'wrong_answers',
        'skipped_answers',
        'score_percent',
        'time_spent',           // seconds
        'passed',               // 85% va undan ko'p = passed
        'answers',              // JSON: [{question_id, selected_option, is_correct}]
        'started_at',
        'finished_at',
    ];

    protected $casts = [
        'answers' => 'array',
        'passed' => 'boolean',
        'started_at' => 'datetime',
        'finished_at' => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function ticket()
    {
        return $this->belongsTo(Ticket::class);
    }
}
