<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Ticket;
use App\Models\Category;
use App\Models\UserProgress;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class TicketController extends Controller
{
    /**
     * GET /api/tickets
     * Barcha biletlar ro'yxati (kategoriya bo'yicha filter)
     */
    public function index(Request $request)
    {
        $query = Ticket::with('category')
            ->where('is_active', true)
            ->withCount('questions');

        if ($request->category_id) {
            $query->where('category_id', $request->category_id);
        }

        $tickets = $query->orderBy('number')->get();

        // Foydalanuvchi progressini qo'shish
        $user = Auth::user();
        $progressMap = [];

        if ($user) {
            $progresses = UserProgress::where('user_id', $user->id)
                ->whereIn('ticket_id', $tickets->pluck('id'))
                ->get()
                ->keyBy('ticket_id');
            $progressMap = $progresses->toArray();
        }

        $lang = $request->header('Accept-Language', 'uz');

        $data = $tickets->map(function ($ticket) use ($progressMap, $lang) {
            $progress = $progressMap[$ticket->id] ?? null;
            return [
                'id'               => $ticket->id,
                'number'           => $ticket->number,
                'title'            => $lang === 'ru' ? $ticket->title_ru : $ticket->title_uz,
                'category'         => [
                    'id'   => $ticket->category->id,
                    'code' => $ticket->category->code,
                    'name' => $lang === 'ru' ? $ticket->category->name_ru : $ticket->category->name_uz,
                ],
                'questions_count'  => $ticket->questions_count,
                'progress'         => $progress ? [
                    'completion_percent' => $progress['completion_percent'],
                    'correct_answers'    => $progress['correct_answers'],
                    'is_completed'       => $progress['is_completed'],
                ] : null,
            ];
        });

        return response()->json([
            'success' => true,
            'data'    => $data,
        ]);
    }

    /**
     * GET /api/tickets/{id}/questions
     * Bilet savollarini olish
     */
    public function questions(Request $request, $id)
    {
        $ticket = Ticket::with(['questions' => function ($q) {
            $q->where('is_active', true)->orderBy('order');
        }])->where('is_active', true)->findOrFail($id);

        $lang = $request->header('Accept-Language', 'uz');

        $questions = $ticket->questions->map(function ($q) use ($lang) {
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
                'topic'       => $q->topic,
                'difficulty'  => $q->difficulty,
            ];
        });

        return response()->json([
            'success' => true,
            'data'    => [
                'ticket'    => [
                    'id'     => $ticket->id,
                    'number' => $ticket->number,
                    'title'  => $lang === 'ru' ? $ticket->title_ru : $ticket->title_uz,
                ],
                'questions' => $questions,
            ],
        ]);
    }

    /**
     * GET /api/categories
     * Kategoriyalar (B, C, D...)
     */
    public function categories(Request $request)
    {
        $lang = $request->header('Accept-Language', 'uz');

        $categories = Category::where('is_active', true)
            ->withCount(['tickets' => fn($q) => $q->where('is_active', true)])
            ->orderBy('order')
            ->get()
            ->map(fn($c) => [
                'id'          => $c->id,
                'code'        => $c->code,
                'name'        => $lang === 'ru' ? $c->name_ru : $c->name_uz,
                'description' => $lang === 'ru' ? $c->description_ru : $c->description_uz,
                'icon'        => $c->icon,
                'tickets_count' => $c->tickets_count,
            ]);

        return response()->json([
            'success' => true,
            'data'    => $categories,
        ]);
    }
}
