import 'package:flutter/foundation.dart';

import '../data/models/movie_log_models.dart';
import '../data/services/rating_api_service.dart';
import '../data/services/movie_log_error.dart';
import 'sign_up_view_model.dart';

class MovieDetailViewModel extends ChangeNotifier {
  MovieDetailViewModel(this._service, this.memberId, this.movieId);
  final RatingApiService _service;
  final int? memberId;
  final int movieId;
  SubmitStatus submitStatus = SubmitStatus.idle;
  bool _alive = true;
  Future<void> createRating({required int score, String? comment}) async {
    if (submitStatus == SubmitStatus.submitting) {
      throw const ApiFailure('이미 저장 중입니다.');
    }
    if (memberId == null) throw const ApiFailure('먼저 학습용 회원가입을 해 주세요.');
    submitStatus = SubmitStatus.submitting;
    _emit();
    try {
      await _service.createRating(
        memberId!,
        CreateRatingRequest(movieId: movieId, score: score, comment: comment),
      );
      if (!_alive) return;
      submitStatus = SubmitStatus.success;
    } catch (error) {
      if (_alive) submitStatus = SubmitStatus.error;
      throw toApiFailure(error);
    } finally {
      _emit();
    }
  }

  void _emit() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    super.dispose();
  }
}