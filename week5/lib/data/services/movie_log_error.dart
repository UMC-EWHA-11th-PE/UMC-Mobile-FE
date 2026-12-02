import 'package:dio/dio.dart';

class ApiFailure implements Exception {
  const ApiFailure(this.message, {this.status, this.code});
  final String message;
  final int? status;
  final String? code;
  @override
  String toString() => message;
}

ApiFailure toApiFailure(Object error) {
  if (error is ApiFailure) return error;
  if (error is DioException) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    final serverMessage = data is Map ? data['message'] : null;
    final code = data is Map ? data['code'] : null;
    final fallback = switch (status) {
      400 => '입력값을 확인해 주세요.',
      403 => '본인이 작성한 평점만 수정하거나 삭제할 수 있습니다.',
      404 => '요청한 회원 또는 평점이 존재하지 않습니다.',
      409 => '이미 사용 중이거나 등록된 데이터입니다.',
      _ => '서버와 통신하지 못했습니다. 잠시 후 다시 시도해 주세요.',
    };
    return ApiFailure(
      serverMessage is String ? serverMessage : fallback,
      status: status,
      code: code is String ? code : null,
    );
  }
  return const ApiFailure('응답을 처리하지 못했습니다. 재전송 전에 서버 상태를 확인해 주세요.');
}