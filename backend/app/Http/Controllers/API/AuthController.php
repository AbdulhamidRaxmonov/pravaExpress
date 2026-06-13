<?php

namespace App\Http\Controllers\API;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Tymon\JWTAuth\Facades\JWTAuth;
use Tymon\JWTAuth\Exceptions\JWTException;

class AuthController extends Controller
{
    /**
     * POST /api/auth/register
     */
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name'     => 'required|string|max:100',
            'phone'    => 'required|string|unique:users,phone|max:20',
            'password' => 'required|string|min:6|confirmed',
            'language' => 'nullable|in:uz,ru,en',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors'  => $validator->errors(),
            ], 422);
        }

        $user = User::create([
            'name'     => $request->name,
            'phone'    => $request->phone,
            'password' => Hash::make($request->password),
            'language' => $request->language ?? 'uz',
        ]);

        $token = JWTAuth::fromUser($user);

        return response()->json([
            'success' => true,
            'message' => 'Ro\'yxatdan o\'tildi',
            'data'    => [
                'user'  => $this->userResource($user),
                'token' => $token,
                'token_type' => 'bearer',
                'expires_in' => config('jwt.ttl') * 60,
            ],
        ], 201);
    }

    /**
     * POST /api/auth/login
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'phone'    => 'required|string',
            'password' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors'  => $validator->errors(),
            ], 422);
        }

        $credentials = $request->only('phone', 'password');

        try {
            if (!$token = JWTAuth::attempt(['phone' => $credentials['phone'], 'password' => $credentials['password']])) {
                return response()->json([
                    'success' => false,
                    'message' => 'Telefon raqam yoki parol noto\'g\'ri',
                ], 401);
            }
        } catch (JWTException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Token yaratib bo\'lmadi',
            ], 500);
        }

        $user = Auth::user();

        if (!$user->is_active) {
            return response()->json([
                'success' => false,
                'message' => 'Akkaunt bloklangan',
            ], 403);
        }

        $user->update(['last_seen_at' => now()]);

        // FCM token saqlash
        if ($request->fcm_token) {
            $user->update(['fcm_token' => $request->fcm_token]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Tizimga kirildi',
            'data'    => [
                'user'       => $this->userResource($user),
                'token'      => $token,
                'token_type' => 'bearer',
                'expires_in' => config('jwt.ttl') * 60,
            ],
        ]);
    }

    /**
     * POST /api/auth/logout
     */
    public function logout()
    {
        try {
            JWTAuth::invalidate(JWTAuth::getToken());
            return response()->json([
                'success' => true,
                'message' => 'Tizimdan chiqildi',
            ]);
        } catch (JWTException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Tizimdan chiqib bo\'lmadi',
            ], 500);
        }
    }

    /**
     * POST /api/auth/refresh
     */
    public function refresh()
    {
        try {
            $token = JWTAuth::refresh(JWTAuth::getToken());
            return response()->json([
                'success'    => true,
                'token'      => $token,
                'token_type' => 'bearer',
                'expires_in' => config('jwt.ttl') * 60,
            ]);
        } catch (JWTException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Token yangilab bo\'lmadi',
            ], 401);
        }
    }

    /**
     * GET /api/auth/me
     */
    public function me()
    {
        $user = Auth::user();
        return response()->json([
            'success' => true,
            'data'    => $this->userResource($user),
        ]);
    }

    /**
     * PUT /api/auth/profile
     */
    public function updateProfile(Request $request)
    {
        $user = Auth::user();

        $validator = Validator::make($request->all(), [
            'name'     => 'sometimes|string|max:100',
            'region'   => 'sometimes|string|max:100',
            'language' => 'sometimes|in:uz,ru,en',
            'fcm_token'=> 'sometimes|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'errors' => $validator->errors()], 422);
        }

        $user->update($request->only(['name', 'region', 'language', 'fcm_token']));

        return response()->json([
            'success' => true,
            'message' => 'Profil yangilandi',
            'data'    => $this->userResource($user->fresh()),
        ]);
    }

    /**
     * PUT /api/auth/change-password
     */
    public function changePassword(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'old_password' => 'required|string',
            'new_password' => 'required|string|min:6|confirmed',
        ]);

        if ($validator->fails()) {
            return response()->json(['success' => false, 'errors' => $validator->errors()], 422);
        }

        $user = Auth::user();

        if (!Hash::check($request->old_password, $user->password)) {
            return response()->json([
                'success' => false,
                'message' => 'Eski parol noto\'g\'ri',
            ], 400);
        }

        $user->update(['password' => Hash::make($request->new_password)]);

        return response()->json([
            'success' => true,
            'message' => 'Parol o\'zgartirildi',
        ]);
    }

    private function userResource(User $user): array
    {
        return [
            'id'                  => $user->id,
            'name'                => $user->name,
            'phone'               => $user->phone,
            'email'               => $user->email,
            'avatar'              => $user->avatar,
            'language'            => $user->language,
            'region'              => $user->region,
            'is_premium'          => $user->isPremiumActive(),
            'premium_expires_at'  => $user->premium_expires_at,
            'last_seen_at'        => $user->last_seen_at,
        ];
    }
}
