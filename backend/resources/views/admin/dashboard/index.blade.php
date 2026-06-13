@extends('admin.layouts.app')

@section('title', 'Dashboard')
@section('page-title', 'Dashboard')

@section('topbar-actions')
<span class="badge bg-success" style="font-size:12px; padding:6px 12px;">
    <i class="bi bi-circle-fill me-1" style="font-size:8px;"></i>Jonli
</span>
@endsection

@push('styles')
<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
@endpush

@section('content')

<!-- Stats Row 1 -->
<div class="row g-3 mb-4">
    <div class="col-6 col-md-3">
        <div class="stat-card">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div class="icon" style="background:#E3F2FD; color:#1565C0;">
                    <i class="bi bi-people-fill"></i>
                </div>
                <span class="badge" style="background:#E8F5E9; color:#2E7D32; font-size:11px;">Jami</span>
            </div>
            <div class="value">{{ number_format($stats['total_users']) }}</div>
            <div class="label">Foydalanuvchilar</div>
            <div class="mt-2" style="font-size:12px; color:#4CAF50;">
                <i class="bi bi-person-plus-fill me-1"></i>+{{ $stats['today_users'] }} bugun
            </div>
        </div>
    </div>
    <div class="col-6 col-md-3">
        <div class="stat-card">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div class="icon" style="background:#FFF9C4; color:#F57F17;">
                    <i class="bi bi-star-fill"></i>
                </div>
                <span class="badge" style="background:#FFF9C4; color:#F57F17; font-size:11px;">Premium</span>
            </div>
            <div class="value">{{ number_format($stats['premium_users']) }}</div>
            <div class="label">Premium a'zolar</div>
        </div>
    </div>
    <div class="col-6 col-md-3">
        <div class="stat-card">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div class="icon" style="background:#F3E5F5; color:#7B1FA2;">
                    <i class="bi bi-clipboard-check-fill"></i>
                </div>
            </div>
            <div class="value">{{ number_format($stats['total_exams']) }}</div>
            <div class="label">Imtihonlar</div>
            <div class="mt-2" style="font-size:12px; color:#7B1FA2;">
                <i class="bi bi-check-circle me-1"></i>{{ $stats['today_exams'] }} bugun
            </div>
        </div>
    </div>
    <div class="col-6 col-md-3">
        <div class="stat-card">
            <div class="d-flex justify-content-between align-items-start mb-3">
                <div class="icon" style="background:#E8F5E9; color:#2E7D32;">
                    <i class="bi bi-trophy-fill"></i>
                </div>
            </div>
            <div class="value">{{ $stats['total_exams'] > 0 ? round($stats['passed_exams'] / $stats['total_exams'] * 100) : 0 }}%</div>
            <div class="label">O'tish foizi</div>
        </div>
    </div>
</div>

<!-- Stats Row 2 -->
<div class="row g-3 mb-4">
    <div class="col-6 col-md-3">
        <div class="stat-card">
            <div class="icon mb-2" style="background:#E3F2FD; color:#1565C0; width:36px; height:36px; font-size:16px;">
                <i class="bi bi-card-list"></i>
            </div>
            <div class="value" style="font-size:22px;">{{ $stats['total_tickets'] }}</div>
            <div class="label">Biletlar</div>
        </div>
    </div>
    <div class="col-6 col-md-3">
        <div class="stat-card">
            <div class="icon mb-2" style="background:#FFF3E0; color:#E65100; width:36px; height:36px; font-size:16px;">
                <i class="bi bi-question-circle-fill"></i>
            </div>
            <div class="value" style="font-size:22px;">{{ $stats['total_questions'] }}</div>
            <div class="label">Savollar</div>
        </div>
    </div>
    <div class="col-6 col-md-3">
        <div class="stat-card">
            <div class="icon mb-2" style="background:#E8EAF6; color:#3949AB; width:36px; height:36px; font-size:16px;">
                <i class="bi bi-sign-stop-fill"></i>
            </div>
            <div class="value" style="font-size:22px;">{{ $stats['total_signs'] }}</div>
            <div class="label">Yo'l belgilari</div>
        </div>
    </div>
    <div class="col-6 col-md-3">
        <div class="stat-card">
            <div class="icon mb-2" style="background:#FCE4EC; color:#C62828; width:36px; height:36px; font-size:16px;">
                <i class="bi bi-play-btn-fill"></i>
            </div>
            <div class="value" style="font-size:22px;">{{ $stats['total_videos'] }}</div>
            <div class="label">Videolar</div>
        </div>
    </div>
</div>

<!-- Chart + Recent Users -->
<div class="row g-3 mb-4">
    <div class="col-md-8">
        <div class="card-table">
            <div class="card-header d-flex justify-content-between align-items-center">
                <span><i class="bi bi-graph-up me-2 text-primary"></i>Ro'yxatdan o'tishlar (7 kun)</span>
            </div>
            <div class="p-3">
                <canvas id="registrationChart" height="80"></canvas>
            </div>
        </div>
    </div>
    <div class="col-md-4">
        <div class="card-table h-100">
            <div class="card-header"><i class="bi bi-clock-history me-2 text-primary"></i>Oxirgi imtihonlar</div>
            <div class="p-0">
                @foreach($recentExams->take(6) as $exam)
                <div class="d-flex align-items-center px-3 py-2 border-bottom">
                    <div class="me-3">
                        @if($exam->passed)
                            <span class="badge bg-success">O'tdi</span>
                        @else
                            <span class="badge bg-danger">O'tmadi</span>
                        @endif
                    </div>
                    <div style="flex:1; min-width:0;">
                        <div style="font-size:13px; font-weight:500; color:#1A2332; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">
                            {{ $exam->user?->name ?? 'Mehmon' }}
                        </div>
                        <div style="font-size:11px; color:#90A4AE;">{{ $exam->score_percent }}% • {{ $exam->finished_at?->diffForHumans() }}</div>
                    </div>
                </div>
                @endforeach
            </div>
        </div>
    </div>
</div>

<!-- Recent Users Table -->
<div class="card-table">
    <div class="card-header d-flex justify-content-between align-items-center">
        <span><i class="bi bi-person-lines-fill me-2 text-primary"></i>So'nggi foydalanuvchilar</span>
        <a href="{{ route('admin.users.index') }}" class="btn btn-sm btn-outline-primary">Hammasini ko'r</a>
    </div>
    <div class="table-responsive">
        <table class="table table-hover mb-0">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Ism</th>
                    <th>Telefon</th>
                    <th>Til</th>
                    <th>Status</th>
                    <th>Ro'yxat sanasi</th>
                </tr>
            </thead>
            <tbody>
                @foreach($recentUsers as $user)
                <tr>
                    <td>{{ $user->id }}</td>
                    <td>
                        <div class="d-flex align-items-center gap-2">
                            <div style="width:30px;height:30px;background:#E3F2FD;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:13px;font-weight:600;color:#1565C0;">
                                {{ strtoupper(substr($user->name,0,1)) }}
                            </div>
                            {{ $user->name }}
                        </div>
                    </td>
                    <td>{{ $user->phone }}</td>
                    <td><span class="badge bg-light text-dark">{{ strtoupper($user->language) }}</span></td>
                    <td>
                        @if($user->is_premium)
                            <span class="badge" style="background:#FFF9C4;color:#F57F17;"><i class="bi bi-star-fill me-1"></i>Premium</span>
                        @else
                            <span class="badge bg-light text-muted">Oddiy</span>
                        @endif
                    </td>
                    <td style="font-size:13px;color:#607D8B;">{{ $user->created_at->format('d.m.Y H:i') }}</td>
                </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</div>

@endsection

@push('scripts')
<script>
const labels = @json($registrations->pluck('date'));
const data = @json($registrations->pluck('count'));

new Chart(document.getElementById('registrationChart'), {
    type: 'line',
    data: {
        labels: labels,
        datasets: [{
            label: "Ro'yxatdan o'tishlar",
            data: data,
            borderColor: '#1565C0',
            backgroundColor: 'rgba(21,101,192,0.08)',
            fill: true,
            tension: 0.4,
            pointRadius: 4,
            pointBackgroundColor: '#1565C0',
        }]
    },
    options: {
        responsive: true,
        plugins: { legend: { display: false } },
        scales: {
            y: { beginAtZero: true, ticks: { precision: 0 } },
            x: { grid: { display: false } }
        }
    }
});
</script>
@endpush
