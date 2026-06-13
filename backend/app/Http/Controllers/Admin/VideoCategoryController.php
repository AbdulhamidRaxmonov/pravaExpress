<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\VideoCategory;
use Illuminate\Http\Request;

class VideoCategoryController extends Controller
{
    public function index()
    {
        $categories = VideoCategory::withCount('videos')->orderBy('order')->get();
        return view('admin.videos.categories.index', compact('categories'));
    }

    public function create()
    {
        return view('admin.videos.categories.form');
    }

    public function store(Request $request)
    {
        $request->validate([
            'name_uz' => 'required|string|max:100',
            'name_ru' => 'required|string|max:100',
        ]);
        VideoCategory::create($request->only(['name_uz', 'name_ru', 'icon', 'is_active', 'order']));
        return redirect()->route('admin.video-categories.index')->with('success', 'Kategoriya qo\'shildi');
    }

    public function edit(VideoCategory $videoCategory)
    {
        return view('admin.videos.categories.form', ['category' => $videoCategory]);
    }

    public function update(Request $request, VideoCategory $videoCategory)
    {
        $request->validate(['name_uz' => 'required|string|max:100', 'name_ru' => 'required|string|max:100']);
        $videoCategory->update($request->only(['name_uz', 'name_ru', 'icon', 'is_active', 'order']));
        return redirect()->route('admin.video-categories.index')->with('success', 'Yangilandi');
    }

    public function destroy(VideoCategory $videoCategory)
    {
        $videoCategory->delete();
        return redirect()->route('admin.video-categories.index')->with('success', 'O\'chirildi');
    }

    public function show(VideoCategory $videoCategory)
    {
        return view('admin.videos.categories.show', ['category' => $videoCategory]);
    }
}
