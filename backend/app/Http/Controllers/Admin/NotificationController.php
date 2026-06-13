<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Notification;
use App\Models\User;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    public function index()
    {
        $notifications = Notification::orderByDesc('created_at')->paginate(20);
        return view('admin.notifications.index', compact('notifications'));
    }

    public function create()
    {
        $users = User::where('is_active', true)->orderBy('name')->get();
        return view('admin.notifications.form', compact('users'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'title_uz'  => 'required|string|max:200',
            'title_ru'  => 'required|string|max:200',
            'body_uz'   => 'required|string',
            'body_ru'   => 'required|string',
            'type'      => 'required|in:general,exam_reminder,achievement,system',
            'target'    => 'required|in:all,specific',
            'user_id'   => 'nullable|exists:users,id',
        ]);

        if ($request->target === 'all') {
            // Barcha foydalanuvchilarga
            Notification::create([
                'user_id'  => null,
                'title_uz' => $request->title_uz,
                'title_ru' => $request->title_ru,
                'body_uz'  => $request->body_uz,
                'body_ru'  => $request->body_ru,
                'type'     => $request->type,
                'sent_at'  => now(),
            ]);
        } else {
            Notification::create([
                'user_id'  => $request->user_id,
                'title_uz' => $request->title_uz,
                'title_ru' => $request->title_ru,
                'body_uz'  => $request->body_uz,
                'body_ru'  => $request->body_ru,
                'type'     => $request->type,
                'sent_at'  => now(),
            ]);
        }

        return redirect()->route('admin.notifications.index')->with('success', 'Bildirishnoma yuborildi');
    }

    public function destroy(Notification $notification)
    {
        $notification->delete();
        return back()->with('success', 'O\'chirildi');
    }

    public function sendAll(Request $request)
    {
        $request->validate([
            'title_uz' => 'required|string',
            'title_ru' => 'required|string',
            'body_uz'  => 'required|string',
            'body_ru'  => 'required|string',
        ]);

        Notification::create([
            'user_id'  => null,
            'title_uz' => $request->title_uz,
            'title_ru' => $request->title_ru,
            'body_uz'  => $request->body_uz,
            'body_ru'  => $request->body_ru,
            'type'     => 'general',
            'sent_at'  => now(),
        ]);

        return back()->with('success', 'Barcha foydalanuvchilarga yuborildi');
    }
}
