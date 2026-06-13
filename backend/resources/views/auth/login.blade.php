<!DOCTYPE html>
<html lang="uz">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - Yodla</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #0D1B2A 0%, #1565C0 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .login-card {
            background: #fff;
            border-radius: 20px;
            padding: 40px;
            width: 100%;
            max-width: 420px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.3);
        }
        .logo-box {
            width: 60px; height: 60px;
            background: #1565C0;
            border-radius: 16px;
            display: flex; align-items: center; justify-content: center;
            font-size: 28px; font-weight: 700; color: #fff;
            margin: 0 auto 16px;
        }
        .form-control { border-radius: 10px; padding: 12px 16px; border-color: #D1D9E0; }
        .form-control:focus { border-color: #1565C0; box-shadow: 0 0 0 3px rgba(21,101,192,.15); }
        .btn-login { background: #1565C0; border: none; border-radius: 10px; padding: 13px; font-weight: 600; font-size: 15px; width: 100%; color: #fff; }
        .btn-login:hover { background: #1976D2; }
    </style>
</head>
<body>
<div class="login-card">
    <div class="text-center mb-4">
        <div class="logo-box">Y</div>
        <h4 style="font-weight:700; color:#1A2332; margin-bottom:4px;">Yodla Admin</h4>
        <p class="text-muted" style="font-size:14px;">Admin paneliga kirish</p>
    </div>

    @if($errors->any())
        <div class="alert alert-danger border-0 rounded-3 mb-3" style="font-size:14px;">
            <i class="bi bi-exclamation-circle me-2"></i>{{ $errors->first() }}
        </div>
    @endif

    <form method="POST" action="{{ route('admin.login.post') }}">
        @csrf
        <div class="mb-3">
            <label class="form-label fw-500" style="font-size:13px; color:#546E7A;">Email</label>
            <div class="input-group">
                <span class="input-group-text" style="border-radius:10px 0 0 10px; border-color:#D1D9E0; background:#F8FAFC;">
                    <i class="bi bi-envelope" style="color:#607D8B;"></i>
                </span>
                <input type="email" name="email" class="form-control @error('email') is-invalid @enderror"
                    style="border-radius:0 10px 10px 0;"
                    value="{{ old('email') }}" placeholder="admin@yodla.uz" required autofocus>
            </div>
        </div>
        <div class="mb-4">
            <label class="form-label" style="font-size:13px; color:#546E7A;">Parol</label>
            <div class="input-group">
                <span class="input-group-text" style="border-radius:10px 0 0 10px; border-color:#D1D9E0; background:#F8FAFC;">
                    <i class="bi bi-lock" style="color:#607D8B;"></i>
                </span>
                <input type="password" name="password" class="form-control"
                    style="border-radius:0 10px 10px 0;"
                    placeholder="••••••••" required>
            </div>
        </div>
        <div class="form-check mb-4">
            <input class="form-check-input" type="checkbox" name="remember" id="remember">
            <label class="form-check-label" for="remember" style="font-size:13px;">Meni eslab qol</label>
        </div>
        <button type="submit" class="btn-login">
            <i class="bi bi-box-arrow-in-right me-2"></i>Kirish
        </button>
    </form>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
