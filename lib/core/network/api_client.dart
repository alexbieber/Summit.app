import 'package:dio/dio.dart';

import '../auth/token_storage.dart';
import '../config/env.dart';
import '../demo/demo_auth.dart';
import 'api_error_parser.dart';
import 'api_exception.dart';
import 'api_response.dart';

class ApiClient {
  ApiClient(this._tokenStorage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: Env.apiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              final opts = error.requestOptions;
              opts.headers['Authorization'] = 'Bearer ${await _tokenStorage.getAccessToken()}';
              try {
                final clone = await _dio.fetch(opts);
                return handler.resolve(clone);
              } catch (e) {
                return handler.next(error);
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  final TokenStorage _tokenStorage;
  late final Dio _dio;

  Dio get dio => _dio;

  Future<bool> _tryRefresh() async {
    if (await DemoAuth.isDemoSession(_tokenStorage)) return false;
    final refresh = await _tokenStorage.getRefreshToken();
    if (refresh == null || refresh.isEmpty) return false;
    try {
      final res = await _dio.post(
        '/api/auth/refresh',
        data: {'refreshToken': refresh},
        options: Options(headers: {'Authorization': null}),
      );
      final body = res.data as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>?;
      if (data == null) return false;
      await _tokenStorage.saveTokens(
        access: data['accessToken'] as String,
        refresh: data['refreshToken'] as String,
      );
      return true;
    } catch (_) {
      if (!await DemoAuth.isDemoSession(_tokenStorage)) {
        await _tokenStorage.clear();
      }
      return false;
    }
  }

  Future<T> getData<T>(
    String path, {
    Map<String, dynamic>? query,
    T Function(dynamic raw)? parser,
  }) async {
    return _request(() => _dio.get(path, queryParameters: query), parser);
  }

  Future<T> postData<T>(
    String path, {
    dynamic body,
    T Function(dynamic raw)? parser,
  }) async {
    return _request(() => _dio.post(path, data: body), parser);
  }

  Future<T> patchData<T>(
    String path, {
    dynamic body,
    T Function(dynamic raw)? parser,
  }) async {
    return _request(() => _dio.patch(path, data: body), parser);
  }

  Future<T> deleteData<T>(
    String path, {
    T Function(dynamic raw)? parser,
  }) async {
    return _request(() => _dio.delete(path), parser);
  }

  /// Plain-text or CSV responses (not wrapped in `{ success, data }`).
  Future<String> getPlain(String path, {Map<String, dynamic>? query}) async {
    try {
      final response = await _dio.get<String>(
        path,
        queryParameters: query,
        options: Options(responseType: ResponseType.plain),
      );
      return response.data ?? '';
    } on DioException catch (e) {
      throw ApiException(_dioMessage(e), statusCode: e.response?.statusCode, details: e.response?.data);
    }
  }

  Future<void> putBytes(String url, List<int> bytes, String contentType) async {
    try {
      await Dio().put(
        url,
        data: bytes,
        options: Options(headers: {'Content-Type': contentType}),
      );
    } on DioException catch (e) {
      throw ApiException(_dioMessage(e), statusCode: e.response?.statusCode);
    }
  }

  Future<T> _request<T>(
    Future<Response<dynamic>> Function() call,
    T Function(dynamic raw)? parser,
  ) async {
    try {
      final response = await call();
      final map = response.data;
      if (map is! Map<String, dynamic>) {
        throw ApiException('Invalid response format', statusCode: response.statusCode);
      }
      final wrapped = ApiResponse<T>.fromJson(map, (raw) {
        if (parser != null) return parser(raw);
        return raw as T;
      });
      if (!wrapped.success) {
        throw ApiException(wrapped.message ?? 'Request failed', statusCode: response.statusCode);
      }
      if (wrapped.data == null) {
        throw ApiException('Empty response data', statusCode: response.statusCode);
      }
      return wrapped.data as T;
    } on DioException catch (e) {
      final msg = _dioMessage(e);
      throw ApiException(msg, statusCode: e.response?.statusCode, details: e.response?.data);
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  String _dioMessage(DioException e) {
    final parsed = ApiErrorParser.messageFrom(e.response?.data);
    if (parsed.isNotEmpty) return parsed;
    return e.message ?? 'Network error';
  }
}
