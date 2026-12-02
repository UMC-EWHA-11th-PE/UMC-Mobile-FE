import 'package:dio/dio.dart';

class FavoriteApiService {
  FavoriteApiService(this._dio);

  final Dio _dio;
  static const _path = '/v8/favorites';

  Future<Set<int>> fetchMovieIds() async {
    final response = await _dio.get(_path);
    final result = _readResult(response) as List<dynamic>;

    return result.map((entry) {
      final item = entry as Map<String, dynamic>;
      return (item['movieId'] as num).toInt();
    }).toSet();
  }

  Future<void> setFavorite(int movieId, bool favorite) async {
    final response = favorite
        ? await _dio.post(_path, data: {'movieId': movieId})
        : await _dio.delete('$_path/$movieId');

    _readResult(response);
  }

  Object? _readResult(Response<dynamic> response) {
    final data = response.data;
    if (data is! Map<String, dynamic> || data['isSuccess'] != true) {
      throw const FormatException('즐겨찾기 응답 형식 오류');
    }
    return data['result'];
  }
}