<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\RoadSign;
use App\Models\SignGroup;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class RoadSignController extends Controller
{
    public function index(Request $request)
    {
        $query = RoadSign::with('group');
        if ($request->group_id) $query->where('sign_group_id', $request->group_id);
        if ($request->search) {
            $query->where(function ($q) use ($request) {
                $q->where('name_uz', 'like', "%{$request->search}%")
                  ->orWhere('code', 'like', "%{$request->search}%");
            });
        }
        $signs  = $query->orderBy('sign_group_id')->orderBy('order')->paginate(30);
        $groups = SignGroup::all();
        return view('admin.signs.index', compact('signs', 'groups'));
    }

    public function create()
    {
        $groups = SignGroup::where('is_active', true)->orderBy('order')->get();
        return view('admin.signs.form', compact('groups'));
    }

    public function store(Request $request)
    {
        $request->validate([
            'sign_group_id' => 'required|exists:sign_groups,id',
            'code'          => 'required|string|max:20|unique:road_signs',
            'name_uz'       => 'required|string|max:200',
            'name_ru'       => 'required|string|max:200',
        ]);

        $imagePath = null;
        if ($request->hasFile('image')) {
            $imagePath = $request->file('image')->store('signs', 'public');
        }

        RoadSign::create(array_merge(
            $request->only(['sign_group_id', 'code', 'name_uz', 'name_ru', 'name_en', 'description_uz', 'description_ru', 'is_active', 'order']),
            ['image' => $imagePath]
        ));

        return redirect()->route('admin.signs.index')->with('success', 'Belgi qo\'shildi');
    }

    public function edit(RoadSign $sign)
    {
        $groups = SignGroup::where('is_active', true)->get();
        return view('admin.signs.form', compact('sign', 'groups'));
    }

    public function update(Request $request, RoadSign $sign)
    {
        $request->validate([
            'sign_group_id' => 'required|exists:sign_groups,id',
            'code'          => 'required|string|max:20|unique:road_signs,code,' . $sign->id,
            'name_uz'       => 'required|string|max:200',
            'name_ru'       => 'required|string|max:200',
        ]);

        $imagePath = $sign->image;
        if ($request->hasFile('image')) {
            if ($imagePath) Storage::disk('public')->delete($imagePath);
            $imagePath = $request->file('image')->store('signs', 'public');
        }

        $sign->update(array_merge(
            $request->only(['sign_group_id', 'code', 'name_uz', 'name_ru', 'name_en', 'description_uz', 'description_ru', 'is_active', 'order']),
            ['image' => $imagePath]
        ));

        return redirect()->route('admin.signs.index')->with('success', 'Belgi yangilandi');
    }

    public function destroy(RoadSign $sign)
    {
        if ($sign->image) Storage::disk('public')->delete($sign->image);
        $sign->delete();
        return redirect()->route('admin.signs.index')->with('success', 'Belgi o\'chirildi');
    }

    public function show(RoadSign $sign)
    {
        return view('admin.signs.show', compact('sign'));
    }
}
