@extends('admin.layouts.app')
@section('title', 'Foydalanuvchilar')
@section('page-title', 'Foydalanuvchilar')

@section('content')
<div class="card-table">
    <div class="card-header d-flex justify-content-between align-items-center flex-wrap gap-2">
        <span><i class="bi bi-people-fill me-2 text-primary"></i>Foydalanuvchilar</span>
        <form class="d-flex gap-2" method="GET">
            <input type="text" name="search" class="form-control form-control-sm" placeholder="Qidirish..." value="{{ request('search') }}" style="width:200px;">
            <select name="filter" class="form-select form-select-sm" style="width:140px;" onchange="this.form.submit()">
                <option value="">Barchasi</option>
                <option value="premium" @selected(request('filter')=='premium')>Premium</option>
                <option value="inactive" @selected(request('filter')=='inactive')>Bloklangan</option>
            </select>
            <button class="btn btn-sm btn-primary"><i class="bi bi-search"></i></button>
        </form>
    </div>
    <div class="table-responsive">
        <table class="table table-hover mb-0">
            <thead>
                <tr>
                    <th>#</th><th>Ism</th><th>Telefon</th><th>Til</th><th>Imtihonlar</th><th>Status</th><th>Sana</th><th>Amal</th>
                </tr>
            </thead>
            <tbody>
                @forelse($users as $user)
                <tr>
                    <td>{{ $user->id }}</td>
                    <td>
                        <a href="{{ route('admin.users.show', $user) }}" class="text-decoration-none">
                            <div class="d-flex align-items-center gap-2">
                                <div style="width:32px;height:32px;background:#E3F2FD;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:13px;font-weight:600;color:#1565C0;">
                                    {{ strtoupper(substr($user->name,0,1)) }}
                                </div>
                                <span style="color:#1A2332;font-weight:500;">{{ $user->name }}</span>
                            </div>
                        </a>
                    </td>
                    <td>{{ $user->phone }}</td>
                    <td><span class="badge bg-light text-dark">{{ strtoupper($user->language) }}</span></td>
                    <td><span class="badge bg-light text-dark">{{ $user->exam_results_count }}</span></td>
                    <td>
                        @if(!$user->is_active)
                            <span class="badge bg-danger">Bloklangan</span>
                        @elseif($user->is_premium)
                            <span class="badge" style="background:#FFF9C4;color:#F57F17;"><i class="bi bi-star-fill me-1"></i>Premium</span>
                        @else
                            <span class="badge bg-success">Faol</span>
                        @endif
                    </td>
                    <td style="font-size:12px;color:#90A4AE;">{{ $user->created_at->format('d.m.Y') }}</td>
                    <td>
                        <div class="d-flex gap-1">
                            <a href="{{ route('admin.users.show', $user) }}" class="btn btn-sm btn-outline-primary"><i class="bi bi-eye"></i></a>
                            <form method="POST" action="{{ route('admin.users.toggle-premium', $user) }}">
                                @csrf
                                <button class="btn btn-sm {{ $user->is_premium ? 'btn-warning' : 'btn-outline-warning' }}" title="Premium">
                                    <i class="bi bi-star-fill"></i>
                                </button>
                            </form>
                            <form method="POST" action="{{ route('admin.users.toggle-active', $user) }}">
                                @csrf
                                <button class="btn btn-sm {{ $user->is_active ? 'btn-outline-danger' : 'btn-success' }}" title="{{ $user->is_active ? 'Bloklash' : 'Faollashtirish' }}">
                                    <i class="bi {{ $user->is_active ? 'bi-lock' : 'bi-unlock' }}"></i>
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
                @empty
                <tr><td colspan="8" class="text-center py-4 text-muted">Foydalanuvchilar topilmadi</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
    <div class="p-3">{{ $users->withQueryString()->links() }}</div>
</div>
@endsection
