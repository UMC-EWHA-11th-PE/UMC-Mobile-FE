import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'auth_interceptor.dart';
import '../storage/token_storage.dart';

Dio createMovieLogClient() {
  final base = dotenv.env['MOVIELOG_BASE_URL']?.trim() ?? '';
  if (base.isEmpty) {
    throw StateError('.env에 MOVIELOG_BASE_URL을 설정해 주세요.');
  }
  // 서버 origin만 설정합니다. 예: https://your-server.example
  // TMDB의 Authorization이나 로깅 인터셉터를 공유하지 않습니다.
  return Dio(
    BaseOptions(
      baseUrl: base.replaceFirst(RegExp(r'/+$'), ''),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );
}
Dio createAuthMovieLogClient(TokenStorage storage) {
  final dio = createMovieLogClient();
  dio.interceptors.add(AuthInterceptor(storage));
  return dio;
}