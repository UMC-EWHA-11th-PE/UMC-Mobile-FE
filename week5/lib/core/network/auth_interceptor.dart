import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._storage);

  final TokenStorage _storage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final uri = options.uri;
    final protectedPath =
        uri.path == '/v8/members/me' ||
        uri.path == '/v8/favorites' ||
        uri.path.startsWith('/v8/favorites/');

    if (uri.scheme != 'https' ||
        uri.host != 'workbook.devnoco.com' ||
        !protectedPath) {
      handler.next(options);
      return;
    }

    options.headers.removeWhere(
      (key, _) => key.toLowerCase() == 'authorization',
    );

    try {
      final token = await _storage.readAccessToken();

      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }

      handler.next(options);
    } catch (error) {
      handler.reject(
        DioException(requestOptions: options, error: error),
      );
    }
  }
}