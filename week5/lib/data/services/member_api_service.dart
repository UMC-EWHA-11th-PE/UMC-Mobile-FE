import 'package:dio/dio.dart';

import '../models/member_info.dart';
import '../models/movie_log_models.dart';

class MemberApiService {
  MemberApiService(this._dio);

  final Dio _dio;

  Future<MemberInfo> fetchMe() async {
    final response = await _dio.get('/v8/members/me');
    return _parse(response.data);
  }

  Future<MemberInfo> updateNickname(String nickname) async {
    final response = await _dio.patch(
      '/v8/members/me',
      data: {'nickname': nickname},
    );
    return _parse(response.data);
  }

  MemberInfo _parse(Object? data) {
    if (data is! Map<String, dynamic>) {
      throw const FormatException('내 정보 응답 형식 오류');
    }

    final result = CommonResponse<MemberInfo>.fromJson(
      data,
      (value) => MemberInfo.fromJson(value as Map<String, dynamic>),
    ).result;

    if (result == null) {
      throw const FormatException('내 정보 result가 없습니다.');
    }

    return result;
  }
}