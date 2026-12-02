import 'package:dio/dio.dart';

import '../models/movie_log_models.dart';
import 'movie_log_error.dart';

class SignUpService {
  SignUpService(this._dio);

  final Dio _dio;

  Future<bool> checkNickname(String value) => _check('nickname', value);

  Future<bool> checkEmail(String value) => _check('email', value);

  Future<bool> _check(String kind, String value) async {
    final encoded = Uri.encodeComponent(value.trim());
    final response = await _dio.get('/v8/members/$kind/$encoded');
    final data = response.data as Map<String, dynamic>;
    return data['available'] as bool;
  }

  Future<CommonResponse<SignUpResult>> signUp(
    CreateMemberRequest request,
  ) async {
    final response = await _dio.post('/v8/members', data: request.toJson());

    if (response.statusCode != 201) {
      throw const ApiFailure('가입 결과를 확인하지 못했습니다. 서버 상태를 확인해 주세요.');
    }

    final result = CommonResponse<SignUpResult>.fromJson(
      response.data as Map<String, dynamic>,
      (value) => SignUpResult.fromJson(value as Map<String, dynamic>),
    );

    if (!result.isSuccess || result.result == null) {
      throw ApiFailure(result.message);
    }

    return result;
  }
}