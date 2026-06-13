<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\API\AuthController;
use App\Http\Controllers\API\TicketController;
use App\Http\Controllers\API\ExamController;
use App\Http\Controllers\API\RoadSignController;
use App\Http\Controllers\API\VideoController;
use App\Http\Controllers\API\ProfileController;
use App\Http\Controllers\API\HomeController;

/*
|--------------------------------------------------------------------------
| Yodla API Routes - v1
|--------------------------------------------------------------------------
*/

Route::prefix('v1')->group(function () {

    // ---- PUBLIC routes ----
    Route::get('/home', [HomeController::class, 'index']);
    Route::get('/settings', [HomeController::class, 'settings']);

    // Auth
    Route::prefix('auth')->group(function () {
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/login', [AuthController::class, 'login']);
        Route::post('/refresh', [AuthController::class, 'refresh']);
    });

    // Categories & Tickets (public)
    Route::get('/categories', [TicketController::class, 'categories']);
    Route::get('/tickets', [TicketController::class, 'index']);
    Route::get('/tickets/{id}/questions', [TicketController::class, 'questions']);

    // Road Signs (public)
    Route::prefix('signs')->group(function () {
        Route::get('/', [RoadSignController::class, 'index']);
        Route::get('/groups', [RoadSignController::class, 'groups']);
        Route::get('/group/{groupId}', [RoadSignController::class, 'byGroup']);
        Route::get('/search', [RoadSignController::class, 'search']);
        Route::get('/{id}', [RoadSignController::class, 'show']);
    });

    // Videos (public, premium controlled inside)
    Route::prefix('videos')->group(function () {
        Route::get('/', [VideoController::class, 'index']);
        Route::get('/categories', [VideoController::class, 'categories']);
        Route::get('/{id}', [VideoController::class, 'show']);
    });

    // ---- PROTECTED routes (JWT auth required) ----
    Route::middleware('auth:api')->group(function () {

        // Auth
        Route::prefix('auth')->group(function () {
            Route::post('/logout', [AuthController::class, 'logout']);
            Route::get('/me', [AuthController::class, 'me']);
            Route::put('/profile', [AuthController::class, 'updateProfile']);
            Route::put('/change-password', [AuthController::class, 'changePassword']);
        });

        // Exam
        Route::prefix('exam')->group(function () {
            Route::post('/start', [ExamController::class, 'start']);
            Route::post('/submit', [ExamController::class, 'submit']);
            Route::get('/results', [ExamResult::class, 'results']);
            Route::get('/results/{id}', [ExamController::class, 'resultDetail']);
            Route::get('/statistics', [ExamController::class, 'statistics']);
        });

        // Profile
        Route::prefix('profile')->group(function () {
            Route::get('/stats', [ProfileController::class, 'stats']);
            Route::get('/progress', [ProfileController::class, 'progress']);
            Route::get('/favorites', [ProfileController::class, 'favorites']);
            Route::post('/favorites/{questionId}', [ProfileController::class, 'toggleFavorite']);
            Route::get('/notifications', [ProfileController::class, 'notifications']);
            Route::post('/notifications/read', [ProfileController::class, 'markNotificationsRead']);
        });

        // Video progress
        Route::post('/videos/{id}/progress', [VideoController::class, 'saveProgress']);
    });
});
