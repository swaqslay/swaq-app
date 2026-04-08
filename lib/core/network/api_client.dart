import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';
import '../../shared/models/meal_model.dart';
import 'api_exception.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

class ApiClient {
  late final Dio _dio;
  final _storage = const FlutterSecureStorage();

  /// Called when token refresh fails — set by AuthNotifier to drive logout.
  VoidCallback? onAuthExpired;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(
          seconds: AppConstants.connectTimeoutSecs,
        ),
        receiveTimeout: const Duration(
          seconds: AppConstants.receiveTimeoutSecs,
        ),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(_AuthInterceptor(_dio, _storage, this));
  }

  Dio get dio => _dio;

  /// Parse the standard Swaq response envelope.
  T _unwrap<T>(Response response, T Function(dynamic) fromJson) {
    final body = response.data as Map<String, dynamic>;
    if (body['success'] == true) {
      return fromJson(body['data']);
    }
    final err = body['error'] as Map<String, dynamic>? ?? {};
    throw ApiException(
      code: err['code'] as String? ?? 'UNKNOWN_ERROR',
      message: err['message'] as String? ?? 'An error occurred',
      statusCode: response.statusCode,
    );
  }

  // ── Auth ──

  Future<Map<String, dynamic>> register({
    required String email,
    required String name,
    required String password,
  }) async {
    final resp = await _request(
      () => _dio.post(
        '/auth/register',
        data: {'email': email, 'name': name, 'password': password},
      ),
    );
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final resp = await _request(
      () => _dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      ),
    );
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> refreshToken(String refreshToken) async {
    final resp = await _request(
      () => _dio.post('/auth/refresh', data: {'refresh_token': refreshToken}),
    );
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  // ── Profile ──

  Future<Map<String, dynamic>> getProfile() async {
    final resp = await _request(() => _dio.get('/profile/'));
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> createProfile(Map<String, dynamic> data) async {
    final resp = await _request(() => _dio.post('/profile/', data: data));
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final resp = await _request(() => _dio.patch('/profile/', data: data));
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  // ── Meals ──

  Future<MealModel> scanMeal({
    required List<int> imageBytes,
    required String mimeType,
    required String mealType,
    String? notes,
  }) async {
    final formData = FormData.fromMap({
      'image': MultipartFile.fromBytes(
        imageBytes,
        filename: 'meal.jpg',
        contentType: DioMediaType.parse(mimeType),
      ),
      'meal_type': mealType,
    });
    if (notes != null && notes.isNotEmpty) {
      formData.fields.add(MapEntry('notes', notes));
    }
    final resp = await _request(
      () => _dio.post(
        '/meals/scan',
        data: formData,
        options: Options(
          sendTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 45),
        ),
      ),
    );
    if (resp.statusCode != 201) {
      throw ApiException(
        code: 'UNEXPECTED_STATUS',
        message: 'Server returned ${resp.statusCode} for scan submission.',
        statusCode: resp.statusCode,
      );
    }
    return _unwrap(
      resp,
      (d) => MealModel.fromJson(Map<String, dynamic>.from(d as Map)),
    );
  }

  Future<List<dynamic>> getQuickSnacks() async {
    final resp = await _request(() => _dio.get('/meals/quick-snacks'));
    return _unwrap(resp, (d) => (d as Map<String, dynamic>)['snacks'] as List<dynamic>);
  }

  Future<MealModel> logQuickSnack({
    required String snackId,
    required String mealType,
    double quantity = 1.0,
  }) async {
    final resp = await _request(() => _dio.post(
      '/meals/quick-log',
      data: {'snack_id': snackId, 'meal_type': mealType, 'quantity': quantity},
    ));
    return _unwrap(
      resp,
      (d) => MealModel.fromJson(Map<String, dynamic>.from(d as Map)),
    );
  }

  Future<List<dynamic>> getMealHistory({
    String? date,
    String? from,
    String? to,
  }) async {
    final query = <String, String>{};
    if (date != null) query['date'] = date;
    if (from != null) query['from'] = from;
    if (to != null) query['to'] = to;
    final resp = await _request(
      () => _dio.get('/meals/history', queryParameters: query),
    );
    return _unwrap(resp, (d) => d as List<dynamic>);
  }

  Future<Map<String, dynamic>> getMeal(String mealId) async {
    final resp = await _request(() => _dio.get('/meals/$mealId'));
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  Future<void> deleteMeal(String mealId) async {
    await _request(() => _dio.delete('/meals/$mealId'));
  }

  Future<Map<String, dynamic>> updateFoodItem({
    required String mealId,
    required String itemId,
    required Map<String, dynamic> data,
  }) async {
    final resp = await _request(
      () => _dio.patch('/meals/$mealId/items/$itemId', data: data),
    );
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  // ── Dashboard ──

  Future<Map<String, dynamic>> getDashboardToday() async {
    final resp = await _request(() => _dio.get('/dashboard/today'));
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getDashboardWeekly() async {
    final resp = await _request(() => _dio.get('/dashboard/weekly'));
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> getNutrientHeatmap() async {
    final resp = await _request(() => _dio.get('/dashboard/nutrients'));
    return _unwrap(resp, (d) => d as Map<String, dynamic>);
  }

  // ── Internal helpers ──

  Future<Response> _request(Future<Response> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      if (e.response != null) {
        final body = e.response!.data;
        if (body is Map && body['error'] != null) {
          final err = body['error'] as Map<String, dynamic>;
          throw ApiException(
            code: err['code'] as String? ?? 'UNKNOWN_ERROR',
            message: err['message'] as String? ?? 'An error occurred',
            statusCode: e.response!.statusCode,
          );
        }
        throw ApiException(
          code: 'HTTP_ERROR',
          message: 'Server returned ${e.response!.statusCode}',
          statusCode: e.response!.statusCode,
        );
      }
      throw NetworkException(
        e.type == DioExceptionType.connectionTimeout ||
                e.type == DioExceptionType.receiveTimeout
            ? 'Request timed out. Check your connection.'
            : 'No internet connection.',
      );
    }
  }
}

// ── Auth Interceptor: attaches Bearer token, handles 401 → refresh ──
// Queues concurrent 401 requests so only one refresh happens at a time.

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._dio, this._storage, this._client);

  final Dio _dio;
  final FlutterSecureStorage _storage;
  final ApiClient _client;
  bool _isRefreshing = false;
  final _pendingRequests =
      <({ErrorInterceptorHandler handler, DioException error})>[];

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: AppConstants.accessTokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // If this 401 came from the refresh endpoint itself, don't retry — just
    // fail immediately. Without this guard, _isRefreshing == true would cause
    // the refresh response to be queued and never resolved (deadlock).
    if (err.requestOptions.path.contains('/auth/refresh')) {
      _isRefreshing = false;
      await _storage.deleteAll();
      _client.onAuthExpired?.call();
      for (final pending in _pendingRequests) {
        pending.handler.next(pending.error);
      }
      _pendingRequests.clear();
      return handler.next(err);
    }

    // Queue this request if a refresh is already in progress
    if (_isRefreshing) {
      _pendingRequests.add((handler: handler, error: err));
      return;
    }

    _isRefreshing = true;
    try {
      final refreshToken = await _storage.read(
        key: AppConstants.refreshTokenKey,
      );
      if (refreshToken == null) {
        _rejectAll(err, handler);
        return;
      }

      // Use explicit Content-Type so FastAPI can parse the JSON body.
      final resp = await _dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {'Content-Type': 'application/json'},
          extra: {'skipAuthRetry': true},
        ),
      );

      final newToken = resp.data['data']['access_token'] as String;
      final newRefresh = resp.data['data']['refresh_token'] as String?;
      await _storage.write(key: AppConstants.accessTokenKey, value: newToken);
      if (newRefresh != null) {
        await _storage.write(
          key: AppConstants.refreshTokenKey,
          value: newRefresh,
        );
      }

      // Retry original request with new token
      err.requestOptions.headers['Authorization'] = 'Bearer $newToken';
      try {
        final retried = await _dio.fetch(err.requestOptions);
        handler.resolve(retried);
      } catch (retryErr) {
        handler.next(err);
      }

      // Retry all queued requests with the new token
      for (final pending in _pendingRequests) {
        pending.error.requestOptions.headers['Authorization'] =
            'Bearer $newToken';
        try {
          final retriedPending = await _dio.fetch(pending.error.requestOptions);
          pending.handler.resolve(retriedPending);
        } catch (_) {
          pending.handler.next(pending.error);
        }
      }
    } catch (_) {
      await _storage.deleteAll();
      _client.onAuthExpired?.call();
      handler.next(err);
      for (final pending in _pendingRequests) {
        pending.handler.next(pending.error);
      }
    } finally {
      _isRefreshing = false;
      _pendingRequests.clear();
    }
  }

  void _rejectAll(DioException err, ErrorInterceptorHandler handler) {
    _isRefreshing = false;
    _storage.deleteAll();
    _client.onAuthExpired?.call();
    handler.next(err);
    for (final pending in _pendingRequests) {
      pending.handler.next(pending.error);
    }
    _pendingRequests.clear();
  }
}
