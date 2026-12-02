import 'package:flutter/foundation.dart';

import '../data/models/movie_log_models.dart';
import '../data/models/tmdb_movie_dto.dart';
import '../data/services/rating_api_service.dart';
import '../data/services/tmdb_movie_service.dart';
import '../data/services/movie_log_error.dart';

enum MyRatingsLoadStatus { loading, success, empty, error }

class RatingWithMovie {
  const RatingWithMovie(this.rating, this.movie);
  final RatingDto rating;
  final TmdbMovieDto? movie;
}

class MyRatingsViewModel extends ChangeNotifier {
  MyRatingsViewModel(this._service, this._tmdb, this.memberId);
  final RatingApiService _service;
  final TmdbMovieService _tmdb;
  final int memberId;
  List<RatingWithMovie> entries = [];
  MyRatingsLoadStatus status = MyRatingsLoadStatus.loading;
  String? message, refreshWarning;
  bool isWriting = false;
  bool _alive = true;
  int _loadVersion = 0;
  bool _writeRefreshFailed = false;

  Future<void> load() async {
    final version = ++_loadVersion;
    status = MyRatingsLoadStatus.loading;
    message = null;
    _emit();
    try {
      final ratings = await _service.getRatings(memberId);
      final movies = <int, TmdbMovieDto>{};
      // 같은 영화 ID는 한 번만 조회합니다. 영화 보강 실패는 평점 조회 실패가 아닙니다.
      for (final id in ratings.map((r) => r.movieId).toSet()) {
        try {
          movies[id] = await _tmdb.fetchMovie(id);
        } catch (_) {
          /* placeholder */
        }
        if (!_alive || version != _loadVersion) return;
      }
      if (!_alive || version != _loadVersion) return;
      entries = ratings
          .map((r) => RatingWithMovie(r, movies[r.movieId]))
          .toList();
      status = entries.isEmpty
          ? MyRatingsLoadStatus.empty
          : MyRatingsLoadStatus.success;
      refreshWarning = null;
      _writeRefreshFailed = false;
    } catch (error) {
      if (!_alive || version != _loadVersion) return;
      status = MyRatingsLoadStatus.error;
      message = toApiFailure(error).message;
      if (_writeRefreshFailed) {
        refreshWarning = '저장은 완료됐지만 목록을 불러오지 못했습니다. 조회만 다시 시도해 주세요.';
      }
    }
    _emit();
  }

  Future<void> updateRating({
    required int ratingId,
    required int score,
    String? comment,
  }) => _write(() => _service.updateRating(memberId, ratingId, score, comment));
  Future<void> deleteRating(int ratingId) =>
      _write(() => _service.deleteRating(memberId, ratingId));

  Future<void> _write(Future<void> Function() action) async {
    if (isWriting) throw const ApiFailure('이미 처리 중입니다.');
    isWriting = true;
    refreshWarning = null;
    _emit();
    try {
      try {
        await action();
      } catch (error) {
        throw toApiFailure(error);
      }
      // 여기부터는 쓰기 성공입니다. GET 실패를 저장 오류로 던지지 않습니다.
      _writeRefreshFailed = true;
      if (_alive) await load();
    } finally {
      isWriting = false;
      _emit();
    }
  }

  void _emit() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    _loadVersion++;
    super.dispose();
  }
}