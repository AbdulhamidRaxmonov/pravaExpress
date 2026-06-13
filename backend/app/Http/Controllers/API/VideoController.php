<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\Video;
use App\Models\VideoCategory;
use App\Models\WatchedVideo;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;

class VideoController extends Controller
{
    /**
     * GET /api/videos
     * Barcha videolar
     */
    public function index(Request $request)
    {
        $lang = $request->header('Accept-Language', 'uz');
        $user = Auth::user();

        $query = Video::with('videoCategory')
            ->where('is_active', true)
            ->orderBy('order');

        if ($request->category_id) {
            $query->where('video_category_id', $request->category_id);
        }

        // Premium bo'lmasa faqat bepul videolar
        if (!$user || !$user->isPremiumActive()) {
            $query->where('is_premium', false);
        }

        $videos = $query->get();

        // Ko'rilgan videolarni belgilash
        $watchedIds = [];
        if ($user) {
            $watchedIds = WatchedVideo::where('user_id', $user->id)
                ->where('is_completed', true)
                ->pluck('video_id')
                ->toArray();
        }

        $data = $videos->map(fn($v) => $this->videoResource($v, $lang, $watchedIds));

        return response()->json([
            'success' => true,
            'data'    => $data,
        ]);
    }

    /**
     * GET /api/videos/categories
     */
    public function categories(Request $request)
    {
        $lang = $request->header('Accept-Language', 'uz');

        $categories = VideoCategory::where('is_active', true)
            ->withCount(['videos' => fn($q) => $q->where('is_active', true)])
            ->orderBy('order')
            ->get()
            ->map(fn($c) => [
                'id'           => $c->id,
                'name'         => $lang === 'ru' ? $c->name_ru : $c->name_uz,
                'icon'         => $c->icon,
                'videos_count' => $c->videos_count,
            ]);

        return response()->json([
            'success' => true,
            'data'    => $categories,
        ]);
    }

    /**
     * GET /api/videos/{id}
     */
    public function show(Request $request, $id)
    {
        $lang  = $request->header('Accept-Language', 'uz');
        $user  = Auth::user();
        $video = Video::with('videoCategory')->where('is_active', true)->findOrFail($id);

        if ($video->is_premium && (!$user || !$user->isPremiumActive())) {
            return response()->json([
                'success' => false,
                'message' => 'Bu video faqat Premium foydalanuvchilar uchun',
                'requires_premium' => true,
            ], 403);
        }

        // Ko'rishlar sonini oshirish
        $video->increment('views_count');

        return response()->json([
            'success' => true,
            'data'    => $this->videoResource($video, $lang, [], true),
        ]);
    }

    /**
     * POST /api/videos/{id}/progress
     * Video ko'rish progressini saqlash
     */
    public function saveProgress(Request $request, $id)
    {
        $video = Video::findOrFail($id);
        $user  = Auth::user();

        $percent = min(100, max(0, (int) $request->percent));

        WatchedVideo::updateOrCreate(
            ['user_id' => $user->id, 'video_id' => $video->id],
            [
                'watched_percent' => $percent,
                'is_completed'    => $percent >= 90,
            ]
        );

        return response()->json(['success' => true]);
    }

    private function videoResource(Video $v, string $lang, array $watchedIds = [], bool $withDetails = false): array
    {
        $data = [
            'id'           => $v->id,
            'title'        => $lang === 'ru' ? $v->title_ru : $v->title_uz,
            'thumbnail'    => $v->thumbnail ? asset('storage/' . $v->thumbnail) : "https://img.youtube.com/vi/{$v->youtube_id}/hqdefault.jpg",
            'youtube_id'   => $v->youtube_id,
            'duration'     => $v->duration,
            'is_premium'   => $v->is_premium,
            'views_count'  => $v->views_count,
            'is_watched'   => in_array($v->id, $watchedIds),
            'category'     => $v->videoCategory ? [
                'id'   => $v->videoCategory->id,
                'name' => $lang === 'ru' ? $v->videoCategory->name_ru : $v->videoCategory->name_uz,
            ] : null,
        ];

        if ($withDetails) {
            $data['description'] = $lang === 'ru' ? $v->description_ru : $v->description_uz;
        }

        return $data;
    }
}
