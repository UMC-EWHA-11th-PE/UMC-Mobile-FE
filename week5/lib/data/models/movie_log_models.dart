class CommonResponse<T> {
  const CommonResponse({
    required this.isSuccess,
    required this.code,
    required this.message,
    this.result,
  });
  final bool isSuccess;
  final String code;
  final String message;
  final T? result;
  factory CommonResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) parse,
  ) => CommonResponse(
    isSuccess: json['isSuccess'] as bool,
    code: json['code'] as String,
    message: json['message'] as String,
    result: json['result'] == null ? null : parse(json['result']),
  );
}

class CreateMemberRequest {
  const CreateMemberRequest({
    required this.email,
    required this.password,
    required this.nickname,
  });
  final String email, password, nickname;
  Map<String, dynamic> toJson() => {
    'email': email.trim(),
    'password': password,
    'nickname': nickname.trim(),
  };
}

class SignUpResult {
  const SignUpResult({
    required this.memberId,
    required this.email,
    required this.nickname,
  });
  final int memberId;
  final String email, nickname;
  factory SignUpResult.fromJson(Map<String, dynamic> json) => SignUpResult(
    memberId: (json['memberId'] as num).toInt(),
    email: json['email'] as String,
    nickname: json['nickname'] as String,
  );
}

int validateServerScore(num score) {
  if (!score.isFinite || score < 1 || score > 5 || score != score.round()) {
    throw ArgumentError('별점은 1~5 사이 정수여야 합니다.');
  }
  return score.toInt();
}

class CreateRatingRequest {
  const CreateRatingRequest({
    required this.movieId,
    required this.score,
    this.comment,
  });
  final int movieId, score;
  final String? comment;
  Map<String, dynamic> toJson() => {
    'movieId': movieId,
    'score': validateServerScore(score),
    if (comment != null && comment!.trim().isNotEmpty)
      'comment': comment!.trim(),
  };
}

class RatingDto {
  const RatingDto({
    required this.ratingId,
    required this.movieId,
    required this.score,
    this.comment,
  });
  final int ratingId, movieId, score;
  final String? comment;
  factory RatingDto.fromJson(Map<String, dynamic> json) => RatingDto(
    ratingId: (json['ratingId'] as num).toInt(),
    movieId: (json['movieId'] as num).toInt(),
    score: (json['score'] as num).toInt(),
    comment: json['comment'] as String?,
  );
}