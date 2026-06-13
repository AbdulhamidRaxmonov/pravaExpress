<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Ticket;
use App\Models\Category;
use Illuminate\Http\Request;

class TicketController extends Controller
{
    public function index(Request $request)
    {
        $query = Ticket::with('category')->withCount('questions');

        if ($request->category_id) {
            $query->where('category_id', $request->category_id);
        }
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('title_uz', 'like', "%{$request->search}%")
                  ->orWhere('title_ru', 'like', "%{$request->search}%");
            });
        }

        $tickets = $query->orderBy('category_id')->orderBy('number')->paginate(20);
        $categories = Category::where('is_active', true)->get();

        return view('admin.tickets.index', compact('tickets', 'categories'));
    }

    public function create()
    {
        $categories = Category::where('is_active', true)->orderBy('order')->get();
        return view('admin.tickets.form', compact('categories'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'category_id' => 'required|exists:categories,id',
            'number'      => 'required|integer|min:1',
            'title_uz'    => 'required|string|max:200',
            'title_ru'    => 'required|string|max:200',
        ]);

        Ticket::create($request->only(['category_id', 'number', 'title_uz', 'title_ru', 'is_active']));
        return redirect()->route('admin.tickets.index')->with('success', 'Bilet qo\'shildi');
    }

    public function edit(Ticket $ticket)
    {
        $categories = Category::where('is_active', true)->orderBy('order')->get();
        return view('admin.tickets.form', compact('ticket', 'categories'));
    }

    public function update(Request $request, Ticket $ticket)
    {
        $request->validate([
            'category_id' => 'required|exists:categories,id',
            'number'      => 'required|integer|min:1',
            'title_uz'    => 'required|string|max:200',
            'title_ru'    => 'required|string|max:200',
        ]);

        $ticket->update($request->only(['category_id', 'number', 'title_uz', 'title_ru', 'is_active']));
        return redirect()->route('admin.tickets.index')->with('success', 'Bilet yangilandi');
    }

    public function destroy(Ticket $ticket)
    {
        $ticket->delete();
        return redirect()->route('admin.tickets.index')->with('success', 'Bilet o\'chirildi');
    }

    public function show(Ticket $ticket)
    {
        $ticket->load('questions', 'category');
        return view('admin.tickets.show', compact('ticket'));
    }
}
