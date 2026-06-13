import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

class ApiClient {
  static ApiClient? _instance;
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  ApiClient._() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: AppConstants.connectTimeout),
      receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: AppConstants.tokenKey);
        final lang  = await _storage.read(key: AppConstants.languageKey) ?? 'uz';
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        options.headers['Accept-Language'] = lang;
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          await _storage.delete(key: AppConstants.tokenKey);
        }
        return handler.next(error);
      },
    ));
  }

  static ApiClient get instance {
    _instance ??= ApiClient._();
    return _instance!;
  }

  Dio get dio => _dio;

  // --- AUTH ---
  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final res = await _dio.post('/auth/register', data: data);
    return res.data;
  }

  Future<Map<String, dynamic>> login(String phone, String password, {String? fcmToken}) async {
    final res = await _dio.post('/auth/login', data: {
      'phone': phone,
      'password': password,
      if (fcmToken != null) 'fcm_token': fcmToken,
    });
    return res.data;
  }

  Future<void> logout() async {
    await _dio.post('/auth/logout');
    await _storage.delete(key: AppConstants.tokenKey);
  }

  Future<Map<String, dynamic>> getMe() async {
    final res = await _dio.get('/auth/me');
    return res.data;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final res = await _dio.put('/auth/profile', data: data);
    return res.data;
  }

  // --- HOME ---
  Future<Map<String, dynamic>> getHome() async {
    final res = await _dio.get('/home');
    return res.data;
  }

  // --- CATEGORIES ---
  Future<Map<String, dynamic>> getCategories() async {
    final res = await _dio.get('/categories');
    return res.data;
  }

  // --- TICKETS ---
  Future<Map<String, dynamic>> getTickets({int? categoryId}) async {
    final res = await _dio.get('/tickets', queryParameters: {
      if (categoryId != null) 'category_id': categoryId,
    });
    return res.data;
  }

  Future<Map<String, dynamic>> getTicketQuestions(int ticketId) async {
    final res = await _dio.get('/tickets/$ticketId/questions');
    return res.data;
  }

  // --- EXAM ---
  Future<Map<String, dynamic>> startExam({
    required String examType,
    int? ticketId,
  }) async {
    final res = await _dio.post('/exam/start', data: {
      'exam_type': examType,
      if (ticketId != null) 'ticket_id': ticketId,
    });
    return res.data;
  }

  Future<Map<String, dynamic>> submitExam({
    required int examSessionId,
    required List<Map<String, dynamic>> answers,
    required int timeSpent,
  }) async {
    final res = await _dio.post('/exam/submit', data: {
      'exam_session_id': examSessionId,
      'answers': answers,
      'time_spent': timeSpent,
    });
    return res.data;
  }

  Future<Map<String, dynamic>> getExamResults({int page = 1}) async {
    final res = await _dio.get('/exam/results', queryParameters: {'page': page});
    return res.data;
  }

  Future<Map<String, dynamic>> getExamStatistics() async {
    final res = await _dio.get('/exam/statistics');
    return res.data;
  }

  // --- ROAD SIGNS ---
  Future<Map<String, dynamic>> getSignGroups() async {
    final res = await _dio.get('/signs/groups');
    return res.data;
  }

  Future<Map<String, dynamic>> getSignsByGroup(int groupId) async {
    final res = await _dio.get('/signs/group/$groupId');
    return res.data;
  }

  Future<Map<String, dynamic>> searchSigns(String query) async {
    final res = await _dio.get('/signs/search', queryParameters: {'q': query});
    return res.data;
  }

  Future<Map<String, dynamic>> getSignDetail(int id) async {
    final res = await _dio.get('/signs/$id');
    return res.data;
  }

  // --- VIDEOS ---
  Future<Map<String, dynamic>> getVideos({int? categoryId}) async {
    final res = await _dio.get('/videos', queryParameters: {
      if (categoryId != null) 'category_id': categoryId,
    });
    return res.data;
  }

  Future<Map<String, dynamic>> getVideoCategories() async {
    final res = await _dio.get('/videos/categories');
    return res.data;
  }

  Future<Map<String, dynamic>> getVideoDetail(int id) async {
    final res = await _dio.get('/videos/$id');
    return res.data;
  }

  Future<void> saveVideoProgress(int videoId, int percent) async {
    await _dio.post('/videos/$videoId/progress', data: {'percent': percent});
  }

  // --- PROFILE ---
  Future<Map<String, dynamic>> getProfileStats() async {
    final res = await _dio.get('/profile/stats');
    return res.data;
  }

  Future<Map<String, dynamic>> getFavorites() async {
    final res = await _dio.get('/profile/favorites');
    return res.data;
  }

  Future<Map<String, dynamic>> toggleFavorite(int questionId) async {
    final res = await _dio.post('/profile/favorites/$questionId');
    return res.data;
  }

  Future<Map<String, dynamic>> getNotifications() async {
    final res = await _dio.get('/profile/notifications');
    return res.data;
  }

  Future<void> markNotificationsRead() async {
    await _dio.post('/profile/notifications/read');
  }
}
