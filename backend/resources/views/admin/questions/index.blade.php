@extends('admin.layouts.app')
@section('title', 'Savollar')
@section('page-title', 'Savollar')

@section('topbar-actions')
<a href="{{ route('admin.questions.create') }}" class="btn btn-primary btn-sm">
    <i class="bi bi-plus-lg me-1"></i>Savol qo'shish
</a>
@endsection

@section('content')
<div class="card-table">
    <div class="card-header">
        <form class="row g-2" method="GET">
            <div class="col-md-3">
                <input type="text" name="search" class="form-control form-control-sm" placeholder="Savol matnida qidirish..." value="{{ request('search') }}">
            </div>
            <div class="col-md-2">
                <select name="ticket_id" class="form-select form-select-sm">
                    <option value="">Barcha biletlar</option>
                    @foreach($tickets as $ticket)
                        <option value="{{ $ticket->id }}" @selected(request('ticket_id') == $ticket->id)>Bilet #{{ $ticket->number }}</option>
                    @endforeach
                </select>
            </div>
            <div class="col-md-2">
                <select name="difficulty" class="form-select form-select-sm">
                    <option value="">Qiyinlik</option>
                    <option value="easy" @selected(request('difficulty')=='easy')>Oson</option>
                    <option value="medium" @selected(request('difficulty')=='medium')>O'rta</option>
                    <option value="hard" @selected(request('difficulty')=='hard')>Qiyin</option>
                </select>
            </div>
            <div class="col-auto">
                <button class="btn btn-primary btn-sm"><i class="bi bi-search me-1"></i>Filter</button>
                <a href="{{ route('admin.questions.index') }}" class="btn btn-outline-secondary btn-sm ms-1">Reset</a>
            </div>
        </form>
    </div>
    <div class="table-responsive">
        <table class="table table-hover mb-0">
            <thead>
                <tr><th>#</th><th style="width:40%">Savol (O'zbek)</th><th>Bilet</th><th>Qiyinlik</th><th>Rasmli</th><th>Status</th><th>Amal</th></tr>
            </thead>
            <tbody>
                @forelse($questions as $q)
                <tr>
                    <td>{{ $q->id }}</td>
                    <td style="font-size:13px; max-width:300px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">{{ $q->question_uz }}</td>
                    <td>
                        @if($q->ticket)
                            <a href="{{ route('admin.tickets.show', $q->ticket) }}" class="badge text-decoration-none" style="background:#E3F2FD;color:#1565C0;">
                                Bilet #{{ $q->ticket->number }}
                            </a>
                        @else
                            <span class="badge bg-light text-muted">-</span>
                        @endif
                    </td>
                    <td>
                        @if($q->difficulty === 'easy')
                            <span class="badge bg-success">Oson</span>
                        @elseif($q->difficulty === 'medium')
                            <span class="badge bg-warning text-dark">O'rta</span>
                        @else
                            <span class="badge bg-danger">Qiyin</span>
                        @endif
                    </td>
                    <td>
                        @if($q->image)
                            <i class="bi bi-image text-primary"></i>
                        @else
                            <span class="text-muted">—</span>
                        @endif
                    </td>
                    <td>
                        @if($q->is_active)
                            <span class="badge bg-success">Faol</span>
                        @else
                            <span class="badge bg-secondary">O'chirilgan</span>
                        @endif
                    </td>
                    <td>
                        <div class="d-flex gap-1">
                            <a href="{{ route('admin.questions.edit', $q) }}" class="btn btn-sm btn-outline-primary"><i class="bi bi-pencil"></i></a>
                            <form method="POST" action="{{ route('admin.questions.destroy', $q) }}" onsubmit="return confirm('O\'chirishni tasdiqlang')">
                                @csrf @method('DELETE')
                                <button class="btn btn-sm btn-outline-danger"><i class="bi bi-trash"></i></button>
                            </form>
                        </div>
                    </td>
                </tr>
                @empty
                <tr><td colspan="7" class="text-center py-4 text-muted">Savollar topilmadi</td></tr>
                @endforelse
            </tbody>
        </table>
    </div>
    <div class="p-3">{{ $questions->withQueryString()->links() }}</div>
</div>
@endsection
