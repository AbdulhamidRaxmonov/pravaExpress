<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Question;
use App\Models\Ticket;
use App\Models\Category;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class QuestionController extends Controller
{
    public function index(Request $request)
    {
        $query = Question::with('ticket', 'category');

        if ($request->ticket_id)   $query->where('ticket_id', $request->ticket_id);
        if ($request->category_id) $query->where('category_id', $request->category_id);
        if ($request->difficulty)  $query->where('difficulty', $request->difficulty);
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('question_uz', 'like', "%{$request->search}%")
                  ->orWhere('question_ru', 'like', "%{$request->search}%");
            });
        }

        $questions  = $query->orderByDesc('created_at')->paginate(25);
        $tickets    = Ticket::where('is_active', true)->orderBy('number')->get();
        $categories = Category::where('is_active', true)->get();

        return view('admin.questions.index', compact('questions', 'tickets', 'categories'));
    }

    public function create()
    {
        $tickets    = Ticket::where('is_active', true)->orderBy('number')->get();
        $categories = Category::where('is_active', true)->get();
        return view('admin.questions.form', compact('tickets', 'categories'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'question_uz'    => 'required|string',
            'question_ru'    => 'required|string',
            'options'        => 'required|array|min:2|max:4',
            'options.*.text_uz' => 'required|string',
            'options.*.text_ru' => 'required|string',
            'correct_option' => 'required|integer|min:0|max:3',
            'difficulty'     => 'required|in:easy,medium,hard',
        ]);

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('questions', 'public');
        }

        $options = collect($request->options)->map(fn($opt, $idx) => [
            'text_uz'    => $opt['text_uz'],
            'text_ru'    => $opt['text_ru'],
            'is_correct' => $idx == $request->correct_option,
        ])->values()->toArray();

        Question::create([
            'ticket_id'      => $request->ticket_id,
            'category_id'    => $request->category_id,
            'question_uz'    => $request->question_uz,
            'question_ru'    => $request->question_ru,
            'image'          => $imagePath,
            'explanation_uz' => $request->explanation_uz,
            'explanation_ru' => $request->explanation_ru,
            'options'        => $options,
            'correct_option' => $request->correct_option,
            'topic'          => $request->topic,
            'difficulty'     => $request->difficulty,
            'is_active'      => $request->boolean('is_active', true),
            'order'          => $request->order ?? 0,
        ]);

        // Bilet savol sonini yangilash
        if ($request->ticket_id) {
            Ticket::find($request->ticket_id)?->update([
                'questions_count' => Question::where('ticket_id', $request->ticket_id)->count()
            ]);
        }

        return redirect()->route('admin.questions.index')->with('success', 'Savol qo\'shildi');
    }

    public function edit(Question $question)
    {
        $tickets    = Ticket::where('is_active', true)->orderBy('number')->get();
        $categories = Category::where('is_active', true)->get();
        return view('admin.questions.form', compact('question', 'tickets', 'categories'));
    }

    public function update(Request $request, Question $question)
    {
        $request->validate([
            'question_uz'    => 'required|string',
            'question_ru'    => 'required|string',
            'options'        => 'required|array|min:2|max:4',
            'correct_option' => 'required|integer|min:0|max:3',
            'difficulty'     => 'required|in:easy,medium,hard',
        ]);

        $imagePath = $question->image;
        if ($request->hasFile('image')) {
            if ($imagePath) Storage::disk('public')->delete($imagePath);
            $imagePath = $request->file('image')->store('questions', 'public');
        }

        $options = collect($request->options)->map(fn($opt, $idx) => [
            'text_uz'    => $opt['text_uz'],
            'text_ru'    => $opt['text_ru'],
            'is_correct' => $idx == $request->correct_option,
        ])->values()->toArray();

        $question->update([
            'ticket_id'      => $request->ticket_id,
            'category_id'    => $request->category_id,
            'question_uz'    => $request->question_uz,
            'question_ru'    => $request->question_ru,
            'image'          => $imagePath,
            'explanation_uz' => $request->explanation_uz,
            'explanation_ru' => $request->explanation_ru,
            'options'        => $options,
            'correct_option' => $request->correct_option,
            'topic'          => $request->topic,
            'difficulty'     => $request->difficulty,
            'is_active'      => $request->boolean('is_active', true),
            'order'          => $request->order ?? 0,
        ]);

        return redirect()->route('admin.questions.index')->with('success', 'Savol yangilandi');
    }

    public function destroy(Question $question)
    {
        if ($question->image) Storage::disk('public')->delete($question->image);
        $ticketId = $question->ticket_id;
        $question->delete();

        if ($ticketId) {
            Ticket::find($ticketId)?->update([
                'questions_count' => Question::where('ticket_id', $ticketId)->count()
            ]);
        }

        return redirect()->route('admin.questions.index')->with('success', 'Savol o\'chirildi');
    }

    public function byTicket(Ticket $ticket)
    {
        $questions = $ticket->questions()->orderBy('order')->paginate(20);
        return view('admin.questions.by-ticket', compact('ticket', 'questions'));
    }

    public function show(Question $question)
    {
        return view('admin.questions.show', compact('question'));
    }
}
