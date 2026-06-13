<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\RoadSign;
use App\Models\SignGroup;
use Illuminate\Http\Request;

class RoadSignController extends Controller
{
    /**
     * GET /api/signs
     * Yo'l belgilari guruhlar bo'yicha
     */
    public function index(Request $request)
    {
        $lang = $request->header('Accept-Language', 'uz');

        $groups = SignGroup::where('is_active', true)
            ->with(['signs' => function ($q) {
                $q->where('is_active', true)->orderBy('order');
            }])
            ->orderBy('order')
            ->get();

        $data = $groups->map(function ($group) use ($lang) {
            return [
                'id'     => $group->id,
                'code'   => $group->code,
                'name'   => $lang === 'ru' ? $group->name_ru : $group->name_uz,
                'icon'   => $group->icon,
                'color'  => $group->color,
                'signs_count' => $group->signs->count(),
                'signs'  => $group->signs->map(fn($s) => $this->signResource($s, $lang)),
            ];
        });

        return response()->json([
            'success' => true,
            'data'    => $data,
        ]);
    }

    /**
     * GET /api/signs/groups
     * Faqat guruhlar
     */
    public function groups(Request $request)
    {
        $lang = $request->header('Accept-Language', 'uz');

        $groups = SignGroup::where('is_active', true)
            ->withCount(['signs' => fn($q) => $q->where('is_active', true)])
            ->orderBy('order')
            ->get()
            ->map(fn($g) => [
                'id'          => $g->id,
                'code'        => $g->code,
                'name'        => $lang === 'ru' ? $g->name_ru : $g->name_uz,
                'icon'        => $g->icon,
                'color'       => $g->color,
                'signs_count' => $g->signs_count,
            ]);

        return response()->json([
            'success' => true,
            'data'    => $groups,
        ]);
    }

    /**
     * GET /api/signs/group/{groupId}
     */
    public function byGroup(Request $request, $groupId)
    {
        $lang = $request->header('Accept-Language', 'uz');

        $group = SignGroup::where('is_active', true)->findOrFail($groupId);
        $signs = RoadSign::where('sign_group_id', $groupId)
            ->where('is_active', true)
            ->orderBy('order')
            ->get()
            ->map(fn($s) => $this->signResource($s, $lang));

        return response()->json([
            'success' => true,
            'data'    => [
                'group' => [
                    'id'    => $group->id,
                    'code'  => $group->code,
                    'name'  => $lang === 'ru' ? $group->name_ru : $group->name_uz,
                    'color' => $group->color,
                ],
                'signs' => $signs,
            ],
        ]);
    }

    /**
     * GET /api/signs/{id}
     */
    public function show(Request $request, $id)
    {
        $lang = $request->header('Accept-Language', 'uz');
        $sign = RoadSign::with('group')->where('is_active', true)->findOrFail($id);

        return response()->json([
            'success' => true,
            'data'    => $this->signResource($sign, $lang, true),
        ]);
    }

    /**
     * GET /api/signs/search
     */
    public function search(Request $request)
    {
        $query = $request->q;
        $lang  = $request->header('Accept-Language', 'uz');

        if (!$query) {
            return response()->json(['success' => false, 'message' => 'Qidiruv so\'zi kerak'], 422);
        }

        $signs = RoadSign::where('is_active', true)
            ->where(function ($q) use ($query) {
                $q->where('name_uz', 'like', "%{$query}%")
                  ->orWhere('name_ru', 'like', "%{$query}%")
                  ->orWhere('code', 'like', "%{$query}%");
            })
            ->with('group')
            ->limit(30)
            ->get()
            ->map(fn($s) => $this->signResource($s, $lang));

        return response()->json([
            'success' => true,
            'data'    => $signs,
        ]);
    }

    private function signResource(RoadSign $sign, string $lang, bool $withDescription = false): array
    {
        $data = [
            'id'    => $sign->id,
            'code'  => $sign->code,
            'name'  => $lang === 'ru' ? $sign->name_ru : $sign->name_uz,
            'image' => $sign->image ? asset('storage/' . $sign->image) : null,
        ];

        if ($withDescription) {
            $data['description'] = $lang === 'ru' ? $sign->description_ru : $sign->description_uz;
            if ($sign->group) {
                $data['group'] = [
                    'id'    => $sign->group->id,
                    'code'  => $sign->group->code,
                    'name'  => $lang === 'ru' ? $sign->group->name_ru : $sign->group->name_uz,
                    'color' => $sign->group->color,
                ];
            }
        }

        return $data;
    }
}
