import 'package:dio/dio.dart';

String? apiErrorCode(DioException error) {
  final data = error.response?.data;
  final code = data is Map ? data['code'] : null;
  return code is String ? code : null;
}

String? apiErrorMessage(DioException error) {
  final data = error.response?.data;
  final message = data is Map ? data['message'] : null;
  return message is String ? message : null;
}

bool isSessionError(DioException error) {
  return error.response?.statusCode == 401 &&
      const {'AUTH401_2', 'AUTH401_3', 'AUTH401_4'}
          .contains(apiErrorCode(error));
}