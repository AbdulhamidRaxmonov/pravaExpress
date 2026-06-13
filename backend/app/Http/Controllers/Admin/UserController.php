<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Models\ExamResult;
use Illuminate\Http\Request;

class UserController extends Controller
{
    public function index(Request $request)
    {
        $query = User::withCount('examResults');

        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('name', 'like', "%{$request->search}%")
                  ->orWhere('phone', 'like', "%{$request->search}%")
                  ->orWhere('email', 'like', "%{$request->search}%");
            });
        }
        if ($request->filter === 'premium') $query->where('is_premium', true);
        if ($request->filter === 'inactive') $query->where('is_active', false);

        $users = $query->orderByDesc('created_at')->paginate(25);
        return view('admin.users.index', compact('users'));
    }

    public function show(User $user)
    {
        $user->load('examResults');
        $stats = [
            'total_exams'   => $user->examResults()->whereNotNull('finished_at')->count(),
            'passed_exams'  => $user->examResults()->where('passed', true)->count(),
            'avg_score'     => round($user->examResults()->whereNotNull('finished_at')->avg('score_percent') ?? 0, 1),
        ];
        $recentExams = $user->examResults()->whereNotNull('finished_at')->orderByDesc('finished_at')->limit(10)->get();
        return view('admin.users.show', compact('user', 'stats', 'recentExams'));
    }

    public function destroy(User $user)
    {
        $user->delete();
        return redirect()->route('admin.users.index')->with('success', 'Foydalanuvchi o\'chirildi');
    }

    public function togglePremium(User $user)
    {
        if ($user->is_premium) {
            $user->update(['is_premium' => false, 'premium_expires_at' => null]);
            $message = 'Premium olib tashlandi';
        } else {
            $user->update([
                'is_premium'          => true,
                'premium_expires_at'  => now()->addMonth(),
            ]);
            $message = 'Premium qo\'shildi (1 oy)';
        }
        return back()->with('success', $message);
    }

    public function toggleActive(User $user)
    {
        $user->update(['is_active' => !$user->is_active]);
        return back()->with('success', $user->is_active ? 'Faollashtirildi' : 'Bloklandi');
    }
}
