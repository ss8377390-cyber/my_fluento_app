import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiClient {
  static const String _tokenStorageKey = 'fluento_jwt_token';

  final Dio _dio;
  String? _cachedToken;

  ApiClient({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConstants.apiBaseUrl,
                connectTimeout: AppConstants.apiBaseUrl.startsWith('https://')
                    ? const Duration(seconds: 45)
                    : const Duration(seconds: 6),
                receiveTimeout: const Duration(seconds: 45),
                headers: {'Content-Type': 'application/json'},
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getAuthToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (err, handler) async {
          final isConnIssue = err.type == DioExceptionType.connectionError ||
              err.type == DioExceptionType.connectionTimeout;
          if (isConnIssue &&
              _dio.options.baseUrl.contains('10.0.2.2') &&
              err.requestOptions.extra['_retriedLocalhost'] != true &&
              err.requestOptions.data is! FormData) {
            const fallbackBase = 'http://localhost:8000/api/v1';
            _dio.options.baseUrl = fallbackBase;
            final opts = err.requestOptions;
            opts.baseUrl = fallbackBase;
            opts.extra['_retriedLocalhost'] = true;
            try {
              final response = await _dio.fetch(opts);
              handler.resolve(response);
              return;
            } on DioException catch (e2) {
              handler.next(e2);
              return;
            }
          }
          handler.next(err);
        },
      ),
    );
  }

  Future<String?> getAuthToken() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString(_tokenStorageKey);
    return _cachedToken;
  }

  Future<void> setAuthToken(String? token) async {
    _cachedToken = token;
    final prefs = await SharedPreferences.getInstance();
    if (token == null || token.isEmpty) {
      await prefs.remove(_tokenStorageKey);
    } else {
      await prefs.setString(_tokenStorageKey, token);
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
  }) async {
    try {
      return await _dio.post<T>(path, data: data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> postMultipart<T>(
    String path, {
    required FormData formData,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
  }) async {
    try {
      return await _dio.patch<T>(path, data: data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
  }) async {
    try {
      return await _dio.put<T>(path, data: data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<T>> delete<T>(String path) async {
    try {
      return await _dio.delete<T>(path);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  ApiException _mapError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return const ApiException(
        'Connection timed out. Please check if the FLUENTO backend server is running.',
      );
    }
    if (e.type == DioExceptionType.connectionError) {
      return ApiException(
        'Unable to reach FLUENTO backend at ${AppConstants.apiBaseUrl}. Start the FastAPI server and try again.',
      );
    }
    final status = e.response?.statusCode;
    final detail = e.response?.data is Map
        ? (e.response?.data['detail']?.toString())
        : null;
    if (status == 401) {
      return ApiException(
        detail ?? 'Your session expired. Please sign in again.',
        statusCode: 401,
      );
    }
    return ApiException(
      detail ?? 'Something went wrong. Please try again.',
      statusCode: status,
    );
  }
}

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());
