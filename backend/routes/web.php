<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Admin\AuthController;
use App\Http\Controllers\Admin\DashboardController;
use App\Http\Controllers\Admin\TicketController;
use App\Http\Controllers\Admin\QuestionController;
use App\Http\Controllers\Admin\RoadSignController;
use App\Http\Controllers\Admin\VideoController;
use App\Http\Controllers\Admin\UserController;
use App\Http\Controllers\Admin\NotificationController;
use App\Http\Controllers\Admin\SettingController;

/*
|--------------------------------------------------------------------------
| Admin Panel Routes
|--------------------------------------------------------------------------
*/

// Redirect root to admin
Route::redirect('/', '/admin');

Route::prefix('admin')->name('admin.')->group(function () {

    // Auth
    Route::get('/login', [AuthController::class, 'showLogin'])->name('login');
    Route::post('/login', [AuthController::class, 'login'])->name('login.post');
    Route::post('/logout', [AuthController::class, 'logout'])->name('logout');

    // Protected Admin Routes
    Route::middleware('admin.auth')->group(function () {

        Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');

        // Tickets & Questions
        Route::resource('tickets', TicketController::class);
        Route::resource('questions', QuestionController::class);
        Route::get('/tickets/{ticket}/questions', [QuestionController::class, 'byTicket'])->name('questions.by-ticket');

        // Road Signs
        Route::resource('signs', RoadSignController::class);
        Route::resource('sign-groups', \App\Http\Controllers\Admin\SignGroupController::class);

        // Videos
        Route::resource('videos', VideoController::class);
        Route::resource('video-categories', \App\Http\Controllers\Admin\VideoCategoryController::class);

        // Users
        Route::resource('users', UserController::class)->only(['index', 'show', 'destroy']);
        Route::post('/users/{user}/toggle-premium', [UserController::class, 'togglePremium'])->name('users.toggle-premium');
        Route::post('/users/{user}/toggle-active', [UserController::class, 'toggleActive'])->name('users.toggle-active');

        // Notifications
        Route::resource('notifications', NotificationController::class)->only(['index', 'create', 'store', 'destroy']);
        Route::post('/notifications/send-all', [NotificationController::class, 'sendAll'])->name('notifications.send-all');

        // Settings
        Route::get('/settings', [SettingController::class, 'index'])->name('settings.index');
        Route::post('/settings', [SettingController::class, 'update'])->name('settings.update');

        // Statistics
        Route::get('/statistics', [DashboardController::class, 'statistics'])->name('statistics');
    });
});
