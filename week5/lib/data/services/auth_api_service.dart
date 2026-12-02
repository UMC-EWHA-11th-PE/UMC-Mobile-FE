import 'package:dio/dio.dart';

import '../models/login_models.dart';
import '../models/movie_log_models.dart';

class AuthApiService {
  AuthApiService(this._dio);

  final Dio _dio;

  Future<LoginResult> login(LoginRequest request) async {
    final response = await _dio.post(
      '/v8/auth/login',
      data: request.toJson(),
    );
    final data = response.data;

    if (data is! Map<String, dynamic>) {
      throw const FormatException('로그인 응답 형식 오류');
    }

    final result = CommonResponse<LoginResult>.fromJson(
      data,
      (value) => LoginResult.fromJson(value as Map<String, dynamic>),
    ).result;

    if (result == null || result.accessToken.isEmpty) {
      throw const FormatException('로그인 응답에 토큰이 없습니다.');
    }

    return result;
  }
}