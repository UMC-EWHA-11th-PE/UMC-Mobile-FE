import 'package:dio/dio.dart';

import '../models/movie_log_models.dart';
import 'movie_log_error.dart';

class RatingApiService {
  RatingApiService(this._dio);
  final Dio _dio;
  String _path(int memberId) => '/v6/members/$memberId/ratings';
  Future<List<RatingDto>> getRatings(int memberId) async {
    final response = await _dio.get(_path(memberId));
    // 조회 성공은 wrapper가 아니라 직접 배열입니다.
    return (response.data as List)
        .map((item) => RatingDto.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> createRating(int memberId, CreateRatingRequest request) async {
    final response = await _dio.post(_path(memberId), data: request.toJson());
    _checkWrite(response, 201);
    // result의 숫자/null 계약이 불일치하므로 강제 변환하지 않습니다.
  }

  Future<void> updateRating(
    int memberId,
    int ratingId,
    int score,
    String? comment,
  ) async {
    final response = await _dio.patch(
      '${_path(memberId)}/$ratingId',
      data: {'score': validateServerScore(score), 'comment': comment},
    );
    _checkWrite(response, 200);
  }

  Future<void> deleteRating(int memberId, int ratingId) async {
    final response = await _dio.delete('${_path(memberId)}/$ratingId');
    if (response.statusCode != 204) {
      throw const ApiFailure('예상하지 못한 삭제 응답입니다. 목록을 확인해 주세요.');
    }
    // 204: JSON 파싱을 하지 않습니다.
  }

  void _checkWrite(Response<dynamic> response, int expected) {
    if (response.statusCode != expected) {
      throw const ApiFailure('예상하지 못한 저장 응답입니다. 목록을 확인해 주세요.');
    }
    final common = CommonResponse<Object?>.fromJson(
      response.data as Map<String, dynamic>,
      (value) => value,
    );
    if (!common.isSuccess) throw ApiFailure(common.message);
  }
}