<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\Ticket;
use App\Models\Question;
use App\Models\Video;
use App\Models\RoadSign;
use App\Models\ExamResult;
use Illuminate\Support\Facades\DB;

class DashboardController extends Controller
{
    public function index()
    {
        $stats = [
            'total_users'      => User::count(),
            'premium_users'    => User::where('is_premium', true)->count(),
            'active_users'     => User::where('is_active', true)->count(),
            'total_tickets'    => Ticket::count(),
            'total_questions'  => Question::count(),
            'total_videos'     => Video::count(),
            'total_signs'      => RoadSign::count(),
            'total_exams'      => ExamResult::whereNotNull('finished_at')->count(),
            'passed_exams'     => ExamResult::where('passed', true)->count(),
            'today_users'      => User::whereDate('created_at', today())->count(),
            'today_exams'      => ExamResult::whereDate('created_at', today())->whereNotNull('finished_at')->count(),
        ];

        // Oxirgi 7 kunlik ro'yxatdan o'tganlar grafigi
        $registrations = User::selectRaw('DATE(created_at) as date, COUNT(*) as count')
            ->whereDate('created_at', '>=', now()->subDays(7))
            ->groupBy('date')
            ->orderBy('date')
            ->get();

        // Oxirgi 10 ta foydalanuvchi
        $recentUsers = User::orderByDesc('created_at')->limit(10)->get();

        // Oxirgi 10 ta imtihon natijasi
        $recentExams = ExamResult::with('user', 'ticket')
            ->whereNotNull('finished_at')
            ->orderByDesc('finished_at')
            ->limit(10)
            ->get();

        return view('admin.dashboard.index', compact('stats', 'registrations', 'recentUsers', 'recentExams'));
    }

    public function statistics()
    {
        // Biletlar bo'yicha o'tish foizi
        $ticketStats = ExamResult::select('ticket_id',
                DB::raw('COUNT(*) as total'),
                DB::raw('SUM(CASE WHEN passed = 1 THEN 1 ELSE 0 END) as passed'),
                DB::raw('AVG(score_percent) as avg_score')
            )
            ->whereNotNull('finished_at')
            ->whereNotNull('ticket_id')
            ->with('ticket')
            ->groupBy('ticket_id')
            ->orderByRaw('total DESC')
            ->limit(20)
            ->get();

        // Kunlik faollik (30 kun)
        $dailyActivity = ExamResult::selectRaw('DATE(created_at) as date, COUNT(*) as exams')
            ->whereDate('created_at', '>=', now()->subDays(30))
            ->whereNotNull('finished_at')
            ->groupBy('date')
            ->orderBy('date')
            ->get();

        return view('admin.dashboard.statistics', compact('ticketStats', 'dailyActivity'));
    }
}
