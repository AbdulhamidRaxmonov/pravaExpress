<!DOCTYPE html>
<html lang="uz">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>@yield('title', 'Dashboard') - Yodla Admin</title>
    <meta name="csrf-token" content="{{ csrf_token() }}">

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">

    <style>
        :root {
            --primary:   #1565C0;
            --primary-light: #1976D2;
            --sidebar-bg: #0D1B2A;
            --sidebar-text: #B0BEC5;
            --sidebar-active: #1976D2;
            --accent: #FFD600;
        }

        * { font-family: 'Inter', sans-serif; }

        body { background: #F0F4F8; min-height: 100vh; }

        /* Sidebar */
        .sidebar {
            width: 260px;
            background: var(--sidebar-bg);
            min-height: 100vh;
            position: fixed;
            left: 0; top: 0;
            z-index: 1000;
            overflow-y: auto;
            transition: transform .3s;
        }
        .sidebar-brand {
            padding: 20px 24px;
            border-bottom: 1px solid #1e2d3d;
            display: flex;
            align-items: center;
            gap: 12px;
        }
        .sidebar-brand .logo {
            width: 38px; height: 38px;
            background: var(--primary);
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-weight: 700; color: #fff; font-size: 18px;
        }
        .sidebar-brand span { color: #fff; font-weight: 700; font-size: 18px; }
        .sidebar-brand small { color: var(--sidebar-text); font-size: 11px; display: block; }

        .sidebar-nav { padding: 12px 0; }
        .nav-section {
            padding: 6px 16px 4px;
            font-size: 10px;
            font-weight: 600;
            color: #546E7A;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            margin-top: 8px;
        }
        .sidebar .nav-link {
            color: var(--sidebar-text);
            padding: 10px 24px;
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 14px;
            border-radius: 0;
            transition: all .2s;
        }
        .sidebar .nav-link:hover {
            color: #fff;
            background: rgba(255,255,255,0.07);
        }
        .sidebar .nav-link.active {
            color: #fff;
            background: var(--sidebar-active);
            border-left: 3px solid var(--accent);
        }
        .sidebar .nav-link i { font-size: 17px; width: 20px; text-align: center; }
        .badge-count {
            margin-left: auto;
            background: #263238;
            color: #90A4AE;
            font-size: 11px;
            padding: 2px 7px;
            border-radius: 10px;
        }

        /* Main */
        .main-content {
            margin-left: 260px;
            min-height: 100vh;
            display: flex; flex-direction: column;
        }

        /* Topbar */
        .topbar {
            background: #fff;
            height: 60px;
            border-bottom: 1px solid #E0E7EF;
            display: flex;
            align-items: center;
            padding: 0 24px;
            gap: 16px;
            position: sticky; top: 0; z-index: 100;
        }
        .topbar .page-title {
            font-size: 18px; font-weight: 600; color: #1A2332;
            flex: 1;
        }
        .topbar .admin-info { display: flex; align-items: center; gap: 8px; }
        .topbar .admin-avatar {
            width: 36px; height: 36px;
            background: var(--primary);
            border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            color: #fff; font-weight: 600; font-size: 15px;
        }

        /* Page body */
        .page-body { padding: 24px; flex: 1; }

        /* Stats cards */
        .stat-card {
            background: #fff;
            border-radius: 12px;
            padding: 20px;
            box-shadow: 0 1px 4px rgba(0,0,0,.06);
            border: 1px solid #E8EDF5;
            height: 100%;
        }
        .stat-card .icon {
            width: 44px; height: 44px;
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 20px;
        }
        .stat-card .value { font-size: 28px; font-weight: 700; color: #1A2332; }
        .stat-card .label { font-size: 13px; color: #607D8B; }

        /* Table */
        .card-table { background: #fff; border-radius: 12px; box-shadow: 0 1px 4px rgba(0,0,0,.06); border: 1px solid #E8EDF5; overflow: hidden; }
        .card-table .card-header { background: #fff; border-bottom: 1px solid #E8EDF5; padding: 16px 20px; font-weight: 600; color: #1A2332; }
        .table thead th { background: #F8FAFC; font-size: 12px; font-weight: 600; color: #546E7A; text-transform: uppercase; letter-spacing: 0.5px; border-bottom: 1px solid #E8EDF5; }
        .table tbody td { vertical-align: middle; font-size: 14px; color: #37474F; }

        /* Form */
        .form-card { background: #fff; border-radius: 12px; box-shadow: 0 1px 4px rgba(0,0,0,.06); border: 1px solid #E8EDF5; padding: 24px; }
        .form-label { font-weight: 500; font-size: 13px; color: #546E7A; }
        .form-control, .form-select { font-size: 14px; border-radius: 8px; border-color: #D1D9E0; }
        .form-control:focus, .form-select:focus { border-color: var(--primary); box-shadow: 0 0 0 3px rgba(21,101,192,.15); }

        /* Buttons */
        .btn-primary { background: var(--primary); border-color: var(--primary); border-radius: 8px; }
        .btn-primary:hover { background: var(--primary-light); border-color: var(--primary-light); }
        .btn { border-radius: 8px; font-size: 14px; font-weight: 500; }

        /* Alerts */
        .alert { border-radius: 10px; border: none; }

        /* Badge */
        .badge { font-size: 11px; font-weight: 500; border-radius: 6px; padding: 4px 8px; }

        @media (max-width: 768px) {
            .sidebar { transform: translateX(-100%); }
            .main-content { margin-left: 0; }
        }
    </style>

    @stack('styles')
</head>
<body>

<!-- Sidebar -->
<div class="sidebar" id="sidebar">
    <div class="sidebar-brand">
        <div class="logo">Y</div>
        <div>
            <span>Yodla</span>
            <small>Admin Panel</small>
        </div>
    </div>

    <nav class="sidebar-nav">
        <div class="nav-section">Asosiy</div>
        <a href="{{ route('admin.dashboard') }}" class="nav-link @if(request()->routeIs('admin.dashboard')) active @endif">
            <i class="bi bi-grid-fill"></i> Dashboard
        </a>
        <a href="{{ route('admin.statistics') }}" class="nav-link @if(request()->routeIs('admin.statistics')) active @endif">
            <i class="bi bi-bar-chart-fill"></i> Statistika
        </a>

        <div class="nav-section">Kontent</div>
        <a href="{{ route('admin.tickets.index') }}" class="nav-link @if(request()->routeIs('admin.tickets*')) active @endif">
            <i class="bi bi-card-list"></i> Biletlar
        </a>
        <a href="{{ route('admin.questions.index') }}" class="nav-link @if(request()->routeIs('admin.questions*')) active @endif">
            <i class="bi bi-question-circle-fill"></i> Savollar
        </a>
        <a href="{{ route('admin.signs.index') }}" class="nav-link @if(request()->routeIs('admin.signs*')) active @endif">
            <i class="bi bi-sign-stop-fill"></i> Yo'l belgilari
        </a>
        <a href="{{ route('admin.sign-groups.index') }}" class="nav-link @if(request()->routeIs('admin.sign-groups*')) active @endif">
            <i class="bi bi-collection-fill"></i> Belgi guruhlari
        </a>
        <a href="{{ route('admin.videos.index') }}" class="nav-link @if(request()->routeIs('admin.videos*')) active @endif">
            <i class="bi bi-play-btn-fill"></i> Videolar
        </a>
        <a href="{{ route('admin.video-categories.index') }}" class="nav-link @if(request()->routeIs('admin.video-categories*')) active @endif">
            <i class="bi bi-film"></i> Video kategoriyalar
        </a>

        <div class="nav-section">Foydalanuvchilar</div>
        <a href="{{ route('admin.users.index') }}" class="nav-link @if(request()->routeIs('admin.users*')) active @endif">
            <i class="bi bi-people-fill"></i> Foydalanuvchilar
        </a>
        <a href="{{ route('admin.notifications.index') }}" class="nav-link @if(request()->routeIs('admin.notifications*')) active @endif">
            <i class="bi bi-bell-fill"></i> Bildirishnomalar
        </a>

        <div class="nav-section">Tizim</div>
        <a href="{{ route('admin.settings.index') }}" class="nav-link @if(request()->routeIs('admin.settings*')) active @endif">
            <i class="bi bi-gear-fill"></i> Sozlamalar
        </a>

        <form method="POST" action="{{ route('admin.logout') }}" class="px-3 mt-2">
            @csrf
            <button type="submit" class="nav-link w-100 border-0 bg-transparent text-danger">
                <i class="bi bi-box-arrow-left"></i> Chiqish
            </button>
        </form>
    </nav>
</div>

<!-- Main Content -->
<div class="main-content">
    <!-- Topbar -->
    <div class="topbar">
        <div class="page-title">@yield('page-title', 'Dashboard')</div>
        @yield('topbar-actions')
        <div class="admin-info">
            <div class="admin-avatar">
                {{ strtoupper(substr(Auth::guard('admin')->user()->name ?? 'A', 0, 1)) }}
            </div>
            <div>
                <div style="font-size:13px; font-weight:600; color:#1A2332;">{{ Auth::guard('admin')->user()->name }}</div>
                <div style="font-size:11px; color:#607D8B;">{{ ucfirst(Auth::guard('admin')->user()->role) }}</div>
            </div>
        </div>
    </div>

    <!-- Page Content -->
    <div class="page-body">
        @if(session('success'))
            <div class="alert alert-success alert-dismissible fade show mb-4" role="alert">
                <i class="bi bi-check-circle-fill me-2"></i>{{ session('success') }}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        @endif
        @if(session('error'))
            <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
                <i class="bi bi-exclamation-circle-fill me-2"></i>{{ session('error') }}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        @endif

        @yield('content')
    </div>
</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
@stack('scripts')
</body>
</html>
