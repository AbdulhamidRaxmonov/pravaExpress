<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\AppSetting;
use App\Models\Category;
use App\Models\Ticket;
use App\Models\Video;
use App\Models\ExamResult;
use App\Models\UserProgress;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class HomeController extends Controller
{
    /**
     * GET /api/home
     * Bosh sahifa ma'lumotlari
     */
    public function index(Request $request)
    {
        $lang = $request->header('Accept-Language', 'uz');
        $user = Auth::user();

        // Kategoriyalar
        $categories = Category::where('is_active', true)
            ->withCount('tickets')
            ->orderBy('order')
            ->get()
            ->map(fn($c) => [
                'id'   => $c->id,
                'code' => $c->code,
                'name' => $lang === 'ru' ? $c->name_ru : $c->name_uz,
                'icon' => $c->icon,
                'tickets_count' => $c->tickets_count,
            ]);

        // So'nggi videolar
        $recentVideos = Video::where('is_active', true)
            ->where('is_premium', false)
            ->orderByDesc('created_at')
            ->limit(5)
            ->get()
            ->map(fn($v) => [
                'id'         => $v->id,
                'title'      => $lang === 'ru' ? $v->title_ru : $v->title_uz,
                'thumbnail'  => "https://img.youtube.com/vi/{$v->youtube_id}/hqdefault.jpg",
                'youtube_id' => $v->youtube_id,
                'duration'   => $v->duration,
            ]);

        // Foydalanuvchi statistikasi
        $userStats = null;
        if ($user) {
            $totalExams  = ExamResult::where('user_id', $user->id)->whereNotNull('finished_at')->count();
            $passedExams = ExamResult::where('user_id', $user->id)->where('passed', true)->count();
            $completedTickets = UserProgress::where('user_id', $user->id)->where('is_completed', true)->count();

            // Davom ettiriladigan bilet
            $lastProgress = UserProgress::where('user_id', $user->id)
                ->where('is_completed', false)
                ->with('ticket')
                ->latest()
                ->first();

            $userStats = [
                'total_exams'        => $totalExams,
                'passed_exams'       => $passedExams,
                'pass_rate'          => $totalExams > 0 ? round(($passedExams / $totalExams) * 100, 1) : 0,
                'completed_tickets'  => $completedTickets,
                'last_progress'      => $lastProgress ? [
                    'ticket_id'          => $lastProgress->ticket_id,
                    'ticket_number'      => $lastProgress->ticket?->number,
                    'completion_percent' => $lastProgress->completion_percent,
                ] : null,
            ];
        }

        // App settings
        $appVersion = AppSetting::get('app_version', '1.0.0');
        $totalTickets = Ticket::where('is_active', true)->count();

        return response()->json([
            'success' => true,
            'data'    => [
                'categories'   => $categories,
                'recent_videos' => $recentVideos,
                'user_stats'   => $userStats,
                'total_tickets' => $totalTickets,
                'app_version'  => $appVersion,
            ],
        ]);
    }

    /**
     * GET /api/settings
     */
    public function settings()
    {
        $settings = AppSetting::whereIn('key', [
            'app_version',
            'privacy_policy_url',
            'terms_url',
            'support_phone',
            'support_email',
            'pass_threshold',
        ])->get()->keyBy('key');

        return response()->json([
            'success' => true,
            'data'    => $settings->map(fn($s) => $s->value),
        ]);
    }
}
