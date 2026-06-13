<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Video;
use App\Models\VideoCategory;
use Illuminate\Http\Request;

class VideoController extends Controller
{
    public function index(Request $request)
    {
        $query = Video::with('videoCategory');
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('title_uz', 'like', "%{$request->search}%")
                  ->orWhere('title_ru', 'like', "%{$request->search}%");
            });
        }
        if ($request->category_id) $query->where('video_category_id', $request->category_id);
        if ($request->filter === 'premium') $query->where('is_premium', true);

        $videos     = $query->orderByDesc('created_at')->paginate(20);
        $categories = VideoCategory::all();
        return view('admin.videos.index', compact('videos', 'categories'));
    }

    public function create()
    {
        $categories = VideoCategory::where('is_active', true)->get();
        return view('admin.videos.form', compact('categories'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'title_uz'   => 'required|string|max:200',
            'title_ru'   => 'required|string|max:200',
            'youtube_id' => 'required|string|max:50',
        ]);

        Video::create($request->only([
            'video_category_id', 'title_uz', 'title_ru', 'title_en',
            'description_uz', 'description_ru', 'youtube_id',
            'duration', 'is_premium', 'is_active', 'order',
        ]));

        return redirect()->route('admin.videos.index')->with('success', 'Video qo\'shildi');
    }

    public function edit(Video $video)
    {
        $categories = VideoCategory::where('is_active', true)->get();
        return view('admin.videos.form', compact('video', 'categories'));
    }

    public function update(Request $request, Video $video)
    {
        $request->validate([
            'title_uz'   => 'required|string|max:200',
            'title_ru'   => 'required|string|max:200',
            'youtube_id' => 'required|string|max:50',
        ]);

        $video->update($request->only([
            'video_category_id', 'title_uz', 'title_ru', 'title_en',
            'description_uz', 'description_ru', 'youtube_id',
            'duration', 'is_premium', 'is_active', 'order',
        ]));

        return redirect()->route('admin.videos.index')->with('success', 'Video yangilandi');
    }

    public function destroy(Video $video)
    {
        $video->delete();
        return redirect()->route('admin.videos.index')->with('success', 'Video o\'chirildi');
    }

    public function show(Video $video)
    {
        return view('admin.videos.show', compact('video'));
    }
}
