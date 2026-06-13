# 🚗 Yodla - O'zbekiston Haydovchilik Imtihon Ilovasi

O'zbekistondagi haydovchilik guvohnomasi nazariy imtihoniga tayyorlanish uchun to'liq platforma.

---

## 📱 Ilova haqida

**Yodla** — [`com.yodla.app`](https://play.google.com/store/apps/details?id=com.yodla.app) ilovasining to'liq funksional kloni. Ushbu loyiha quyidagi texnologiyalar orqali qurilgan:

| Qism | Texnologiya |
|------|-------------|
| 📱 Mobile | Flutter (Dart) |
| 🔧 API | Laravel 10 + JWT Auth |
| 🖥️ Admin Panel | Laravel + Bootstrap 5 Blade |
| 🗄️ Database | MySQL |

---

## 🌟 Asosiy funksiyalar

### 📱 Flutter Mobile App
- **Onboarding** - 4 ta ekranli kirish bosqichi
- **Autentifikatsiya** - Kirish / Ro'yxatdan o'tish (telefon + parol)
- **Bosh sahifa** - Kategoriyalar, tez harakatlar, progress, oxirgi videolar
- **Biletlar** - 70+ rasmiy imtihon bileti (A, B, C, D, E toifalari)
- **Mock imtihon** - 20 savol, 20 daqiqa, 85% o'tish chegarasi
- **Marathon rejimi** - Barcha savollar ketma-ket
- **Imtihon natijalari** - Tortli grafik, statistika, tarix
- **Yo'l belgilari** - Guruhlar bo'yicha (ogohlandirish, taqiqlash, majburiy...)
- **O'quv videolari** - YouTube integratsiya, kategoriyalar
- **Profil** - Statistika, sevimli savollar, bildirishnomalar
- **Ko'p tillilik** - O'zbek / Rus tili

### 🖥️ Admin Panel
- **Dashboard** - Real-time statistika, grafiklar, oxirgi foydalanuvchilar
- **Biletlar CRUD** - Kategoriya bo'yicha boshqarish
- **Savollar CRUD** - Rasm yuklash, 4 ta variant, tushuntirish
- **Yo'l belgilari** - Guruhlar bilan boshqarish
- **Videolar** - YouTube ID orqali qo'shish, premium belgilash
- **Foydalanuvchilar** - Ko'rish, premium/blok almashtirish
- **Bildirishnomalar** - Barcha yoki alohida foydalanuvchiga yuborish
- **Sozlamalar** - App versiyasi, imtihon vaqti, o'tish chegarasi va h.k.

### 🔧 Laravel API (v1)
- JWT autentifikatsiya
- Ko'p tillik javoblar (`Accept-Language` header)
- Foydalanuvchi progressini kuzatish
- Imtihon sessiyasi va natijalar
- Sevimli savollar
- Bildirishnomalar

---

## 🗂️ Loyiha strukturasi

```
pravaExpress/
├── backend/                    # Laravel API + Admin Panel
│   ├── app/
│   │   ├── Http/
│   │   │   ├── Controllers/
│   │   │   │   ├── API/        # REST API controllers
│   │   │   │   └── Admin/      # Admin panel controllers
│   │   │   └── Middleware/
│   │   └── Models/             # Eloquent models
│   ├── database/
│   │   ├── migrations/         # 16 ta migration
│   │   └── seeders/            # Demo data
│   ├── resources/views/admin/  # Blade templates
│   └── routes/
│       ├── api.php             # API routes
│       └── web.php             # Admin routes
│
└── mobile/                     # Flutter App
    └── lib/
        ├── core/
        │   ├── constants/
        │   ├── network/         # Dio API client
        │   ├── router/          # GoRouter
        │   ├── theme/           # AppTheme, AppColors
        │   └── widgets/         # Shared widgets
        └── features/
            ├── auth/            # Login, Register, Splash, Onboarding
            ├── home/            # Home screen, Shell
            ├── tickets/         # Biletlar, Savol ko'rish
            ├── exam/            # Imtihon, Natija, Tarix
            ├── signs/           # Yo'l belgilari
            ├── videos/          # Video darslar
            └── profile/         # Profil, Sevimlilar, Sozlamalar
```

---

## 🚀 O'rnatish

### Backend (Laravel)

```bash
cd backend

# Dependenciyalarni o'rnatish
composer install

# .env faylini sozlash
cp .env.example .env
php artisan key:generate

# JWT secret
php artisan jwt:secret

# Database sozlash (.env da DB_DATABASE, DB_USERNAME, DB_PASSWORD)

# Migrasiyalar va seed data
php artisan migrate --seed

# Storage link
php artisan storage:link

# Serverni ishga tushirish
php artisan serve --port=8000
```

**Admin kirish:**
- URL: `http://localhost:8000/admin`
- Email: `admin@yodla.uz`
- Parol: `admin123`

### Flutter Mobile

```bash
cd mobile

# .env dagi API URL ni sozlang
# lib/core/constants/app_constants.dart da baseUrl ni o'zgartiring

# Dependenciyalarni o'rnatish
flutter pub get

# Ilovani ishga tushirish
flutter run
```

---

## 🗄️ Database

| Jadval | Tavsif |
|--------|--------|
| `admins` | Admin foydalanuvchilar |
| `users` | Mobil foydalanuvchilar |
| `categories` | Toifalar (A, B, C, D, E) |
| `tickets` | Imtihon biletlari |
| `questions` | Savollar (JSON variantlar) |
| `sign_groups` | Yo'l belgilari guruhlari |
| `road_signs` | Yo'l belgilari |
| `video_categories` | Video kategoriyalar |
| `videos` | O'quv videolari |
| `exam_results` | Imtihon natijalari |
| `practice_results` | Mashq natijalari |
| `user_progress` | Foydalanuvchi prgressi |
| `watched_videos` | Ko'rilgan videolar |
| `favorite_questions` | Sevimli savollar |
| `notifications` | Bildirishnomalar |
| `app_settings` | Ilova sozlamalari |

---

## 📡 API Endpoints

### Public
```
GET  /api/v1/home
GET  /api/v1/categories
GET  /api/v1/tickets
GET  /api/v1/tickets/{id}/questions
GET  /api/v1/signs/groups
GET  /api/v1/signs/group/{id}
GET  /api/v1/signs/search?q=...
GET  /api/v1/videos
GET  /api/v1/videos/categories
POST /api/v1/auth/register
POST /api/v1/auth/login
```

### Protected (JWT token kerak)
```
POST   /api/v1/auth/logout
GET    /api/v1/auth/me
PUT    /api/v1/auth/profile
POST   /api/v1/exam/start
POST   /api/v1/exam/submit
GET    /api/v1/exam/results
GET    /api/v1/exam/statistics
GET    /api/v1/profile/stats
GET    /api/v1/profile/favorites
POST   /api/v1/profile/favorites/{id}
GET    /api/v1/profile/notifications
```

---

## 📄 Litsenziya

MIT License © 2024 Yodla
