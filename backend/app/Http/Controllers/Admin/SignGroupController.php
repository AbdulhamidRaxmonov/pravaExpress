<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\SignGroup;
use Illuminate\Http\Request;

class SignGroupController extends Controller
{
    public function index()
    {
        $groups = SignGroup::withCount('signs')->orderBy('order')->get();
        return view('admin.signs.groups.index', compact('groups'));
    }

    public function create()
    {
        return view('admin.signs.groups.form');
    }

    public function store(Request $request)
    {
        $request->validate([
            'name_uz' => 'required|string|max:100',
            'name_ru' => 'required|string|max:100',
            'code'    => 'required|string|unique:sign_groups|max:50',
            'color'   => 'nullable|string|max:10',
        ]);
        SignGroup::create($request->only(['name_uz', 'name_ru', 'name_en', 'code', 'icon', 'color', 'is_active', 'order']));
        return redirect()->route('admin.sign-groups.index')->with('success', 'Guruh qo\'shildi');
    }

    public function edit(SignGroup $signGroup)
    {
        return view('admin.signs.groups.form', ['group' => $signGroup]);
    }

    public function update(Request $request, SignGroup $signGroup)
    {
        $request->validate([
            'name_uz' => 'required|string|max:100',
            'name_ru' => 'required|string|max:100',
        ]);
        $signGroup->update($request->only(['name_uz', 'name_ru', 'name_en', 'code', 'icon', 'color', 'is_active', 'order']));
        return redirect()->route('admin.sign-groups.index')->with('success', 'Guruh yangilandi');
    }

    public function destroy(SignGroup $signGroup)
    {
        $signGroup->delete();
        return redirect()->route('admin.sign-groups.index')->with('success', 'O\'chirildi');
    }

    public function show(SignGroup $signGroup)
    {
        return view('admin.signs.groups.show', ['group' => $signGroup]);
    }
}
