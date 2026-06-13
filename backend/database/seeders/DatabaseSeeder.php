<?php

namespace Database\Seeders;

use App\Models\Admin;
use App\Models\AppSetting;
use App\Models\Category;
use App\Models\SignGroup;
use App\Models\Ticket;
use App\Models\VideoCategory;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // Super Admin
        Admin::create([
            'name'     => 'Super Admin',
            'email'    => 'admin@yodla.uz',
            'password' => Hash::make('admin123'),
            'role'     => 'super_admin',
            'is_active'=> true,
        ]);

        // Categories (haydovchilik guvohnomasi turlari)
        $categories = [
            ['code' => 'B',  'name_uz' => 'B toifasi',      'name_ru' => 'Категория B',      'order' => 1],
            ['code' => 'C',  'name_uz' => 'C toifasi',      'name_ru' => 'Категория C',      'order' => 2],
            ['code' => 'D',  'name_uz' => 'D toifasi',      'name_ru' => 'Категория D',      'order' => 3],
            ['code' => 'A',  'name_uz' => 'A toifasi',      'name_ru' => 'Категория A',      'order' => 4],
            ['code' => 'E',  'name_uz' => 'E toifasi',      'name_ru' => 'Категория E',      'order' => 5],
            ['code' => 'BC', 'name_uz' => 'BC toifasi',     'name_ru' => 'Категория BC',     'order' => 6],
        ];

        foreach ($categories as $cat) {
            Category::create(array_merge($cat, ['is_active' => true,
                'description_uz' => $cat['name_uz'] . ' uchun nazariy imtihon biletlari',
                'description_ru' => 'Теоретические билеты для ' . $cat['name_ru'],
            ]));
        }

        // Sample Tickets for B category
        $bCategory = Category::where('code', 'B')->first();
        for ($i = 1; $i <= 10; $i++) {
            Ticket::create([
                'category_id'    => $bCategory->id,
                'number'         => $i,
                'title_uz'       => "B toifasi - {$i}-bilet",
                'title_ru'       => "Категория B - Билет №{$i}",
                'is_active'      => true,
                'questions_count'=> 10,
            ]);
        }

        // Sign Groups
        $signGroups = [
            ['code' => 'warning',      'name_uz' => 'Ogohlantiruvchi belgilar',  'name_ru' => 'Предупреждающие знаки',   'color' => '#FF9800', 'order' => 1],
            ['code' => 'priority',     'name_uz' => 'Ustunlik belgilari',        'name_ru' => 'Знаки приоритета',        'color' => '#F44336', 'order' => 2],
            ['code' => 'prohibitory',  'name_uz' => 'Ta\'qiqlovchi belgilar',    'name_ru' => 'Запрещающие знаки',       'color' => '#F44336', 'order' => 3],
            ['code' => 'mandatory',    'name_uz' => 'Majburiy belgilar',         'name_ru' => 'Предписывающие знаки',    'color' => '#2196F3', 'order' => 4],
            ['code' => 'info',         'name_uz' => 'Ma\'lumot beruvchi belgilar', 'name_ru' => 'Информационные знаки', 'color' => '#4CAF50', 'order' => 5],
            ['code' => 'service',      'name_uz' => 'Xizmat belgilari',          'name_ru' => 'Знаки сервиса',           'color' => '#607D8B', 'order' => 6],
        ];

        foreach ($signGroups as $group) {
            SignGroup::create(array_merge($group, ['is_active' => true]));
        }

        // Video Categories
        $videoCategories = [
            ['name_uz' => 'YHQ Qoidalari',       'name_ru' => 'ПДД Правила',          'order' => 1],
            ['name_uz' => 'Yo\'l belgilari',      'name_ru' => 'Дорожные знаки',       'order' => 2],
            ['name_uz' => 'Chorraha',             'name_ru' => 'Перекрёстки',          'order' => 3],
            ['name_uz' => 'Parkovka',             'name_ru' => 'Парковка',             'order' => 4],
            ['name_uz' => 'Birinchi yordam',      'name_ru' => 'Первая помощь',        'order' => 5],
            ['name_uz' => 'Avtomobil texnikasi',  'name_ru' => 'Техника автомобиля',   'order' => 6],
        ];

        foreach ($videoCategories as $vc) {
            VideoCategory::create(array_merge($vc, ['is_active' => true]));
        }

        // App Settings
        $settings = [
            ['key' => 'app_version',        'value' => '1.0.0',               'type' => 'string',  'group' => 'app',         'description' => 'Ilova versiyasi'],
            ['key' => 'pass_threshold',     'value' => '85',                  'type' => 'integer', 'group' => 'exam',        'description' => 'O\'tish uchun minimal ball (%)'],
            ['key' => 'exam_time_minutes',  'value' => '20',                  'type' => 'integer', 'group' => 'exam',        'description' => 'Mock imtihon vaqti (daqiqa)'],
            ['key' => 'mock_exam_questions','value' => '20',                  'type' => 'integer', 'group' => 'exam',        'description' => 'Mock imtihon savollari soni'],
            ['key' => 'support_phone',      'value' => '+998901234567',       'type' => 'string',  'group' => 'app',         'description' => 'Texnik yordam telefoni'],
            ['key' => 'support_email',      'value' => 'support@yodla.uz',   'type' => 'string',  'group' => 'app',         'description' => 'Texnik yordam email'],
            ['key' => 'privacy_policy_url', 'value' => 'https://yodla.uz/privacy', 'type' => 'string', 'group' => 'app',    'description' => 'Maxfiylik siyosati URL'],
            ['key' => 'terms_url',          'value' => 'https://yodla.uz/terms',   'type' => 'string', 'group' => 'app',    'description' => 'Foydalanish shartlari URL'],
        ];

        foreach ($settings as $setting) {
            AppSetting::create($setting);
        }
    }
}
