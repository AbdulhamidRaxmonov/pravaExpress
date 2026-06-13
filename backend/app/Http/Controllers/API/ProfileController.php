<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\ExamResult;
use App\Models\UserProgress;
use App\Models\WatchedVideo;
use App\Models\Question;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class ProfileController extends Controller
{
    /**
     * GET /api/profile/stats
     * Foydalanuvchi statistikasi
     */
    public function stats()
    {
        $userId = Auth::id();

        $totalExams   = ExamResult::where('user_id', $userId)->whereNotNull('finished_at')->count();
        $passedExams  = ExamResult::where('user_id', $userId)->where('passed', true)->count();
        $avgScore     = ExamResult::where('user_id', $userId)->whereNotNull('finished_at')->avg('score_percent');
        $completedTickets = UserProgress::where('user_id', $userId)->where('is_completed', true)->count();
        $watchedVideos    = WatchedVideo::where('user_id', $userId)->where('is_completed', true)->count();
        $favoriteCount    = Auth::user()->favoriteQuestions()->count();

        return response()->json([
            'success' => true,
            'data'    => [
                'total_exams'       => $totalExams,
                'passed_exams'      => $passedExams,
                'pass_rate'         => $totalExams > 0 ? round(($passedExams / $totalExams) * 100, 1) : 0,
                'avg_score'         => round($avgScore ?? 0, 1),
                'completed_tickets' => $completedTickets,
                'watched_videos'    => $watchedVideos,
                'favorite_questions' => $favoriteCount,
            ],
        ]);
    }

    /**
     * GET /api/profile/progress
     * Barcha biletlar bo'yicha progress
     */
    public function progress()
    {
        $progresses = UserProgress::where('user_id', Auth::id())
            ->with('ticket')
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $progresses,
        ]);
    }

    /**
     * GET /api/profile/favorites
     * Sevimli savollar
     */
    public function favorites(Request $request)
    {
        $lang = $request->header('Accept-Language', 'uz');
        $user = Auth::user();

        $questions = $user->favoriteQuestions()
            ->where('is_active', true)
            ->get()
            ->map(function ($q) use ($lang) {
                $options = collect($q->options)->map(fn($opt) => [
                    'text'       => $lang === 'ru' ? $opt['text_ru'] : $opt['text_uz'],
                    'is_correct' => $opt['is_correct'],
                ])->values();

                return [
                    'id'          => $q->id,
                    'question'    => $lang === 'ru' ? $q->question_ru : $q->question_uz,
                    'image'       => $q->image ? asset('storage/' . $q->image) : null,
                    'options'     => $options,
                    'explanation' => $lang === 'ru' ? $q->explanation_ru : $q->explanation_uz,
                ];
            });

        return response()->json([
            'success' => true,
            'data'    => $questions,
        ]);
    }

    /**
     * POST /api/profile/favorites/{questionId}
     * Savolni sevimliga qo'shish/olib tashlash
     */
    public function toggleFavorite($questionId)
    {
        $user = Auth::user();
        $question = Question::findOrFail($questionId);

        $existing = $user->favoriteQuestions()->where('question_id', $questionId)->first();

        if ($existing) {
            $user->favoriteQuestions()->detach($questionId);
            $message = 'Sevimlilardan olib tashlandi';
            $isFavorite = false;
        } else {
            $user->favoriteQuestions()->attach($questionId);
            $message = 'Sevimlilarga qo\'shildi';
            $isFavorite = true;
        }

        return response()->json([
            'success'     => true,
            'message'     => $message,
            'is_favorite' => $isFavorite,
        ]);
    }

    /**
     * GET /api/profile/notifications
     */
    public function notifications()
    {
        $notifications = Auth::user()
            ->notifications()
            ->orWhere(function ($q) {
                $q->whereNull('user_id');
            })
            ->orderByDesc('created_at')
            ->limit(50)
            ->get();

        return response()->json([
            'success' => true,
            'data'    => $notifications,
        ]);
    }

    /**
     * POST /api/profile/notifications/read
     */
    public function markNotificationsRead(Request $request)
    {
        Auth::user()
            ->notifications()
            ->where('is_read', false)
            ->update(['is_read' => true]);

        return response()->json(['success' => true]);
    }
}
