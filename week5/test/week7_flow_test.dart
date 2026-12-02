import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week2/data/models/movie_log_models.dart';
import 'package:week2/data/services/movie_log_error.dart';
import 'package:week2/data/services/rating_api_service.dart';
import 'package:week2/data/services/sign_up_service.dart';
import 'package:week2/data/services/tmdb_movie_service.dart';
import 'package:week2/view_models/sign_up_view_model.dart';
import 'package:week2/view_models/my_ratings_view_model.dart';
import 'package:week2/widget/rating_dialog.dart';

class FakeSignUp extends SignUpService {
  FakeSignUp() : super(Dio());
  final pending = Completer<bool>();
  ApiFailure? failure;
  @override
  Future<bool> checkNickname(String value) => pending.future;
  @override
  Future<bool> checkEmail(String value) async => true;
  @override
  Future<CommonResponse<SignUpResult>> signUp(
    CreateMemberRequest request,
  ) async {
    if (failure != null) throw failure!;
    return const CommonResponse(
      isSuccess: true,
      code: 'COMMON201',
      message: 'ok',
      result: SignUpResult(memberId: 7, email: 'a@b.com', nickname: '영화광'),
    );
  }
}

class FakeRatings extends RatingApiService {
  FakeRatings() : super(Dio());
  int writes = 0, reads = 0;
  bool failRead = true;
  @override
  Future<void> updateRating(
    int memberId,
    int ratingId,
    int score,
    String? comment,
  ) async {
    writes++;
  }

  @override
  Future<List<RatingDto>> getRatings(int memberId) async {
    reads++;
    if (failRead) throw const ApiFailure('조회 실패');
    return [];
  }
}

void main() {
  test('등록은 빈 코멘트를 생략하고 반 점은 거절한다', () {
    expect(
      const CreateRatingRequest(movieId: 550, score: 4, comment: '  ').toJson(),
      {'movieId': 550, 'score': 4},
    );
    expect(() => validateServerScore(3.5), throwsArgumentError);
  });
  test('수정된 입력에 이전 중복 확인 결과를 반영하지 않는다', () async {
    final service = FakeSignUp();
    final vm = SignUpViewModel(service);
    vm.nicknameChanged('이전닉네임');
    final checking = vm.checkNickname();
    vm.nicknameChanged('새닉네임');
    service.pending.complete(true);
    await checking;
    expect(vm.nicknameAvailable, isNull);
    expect(vm.checkingNickname, isFalse);
    vm.dispose();
  });
  test('409 이후 다시 중복 확인해야 한다', () async {
    final service = FakeSignUp()
      ..failure = const ApiFailure('중복입니다', status: 409);
    final vm = SignUpViewModel(service);
    vm.nicknameChanged('영화광');
    vm.emailChanged('a@b.com');
    vm.passwordChanged('Example1!');
    vm.agreeChanged(true);
    service.pending.complete(true);
    await vm.checkNickname();
    await vm.checkEmail();
    expect(vm.canSubmit, isTrue);
    await vm.submit();
    expect(vm.snackbarMessage, '중복입니다');
    expect(vm.canSubmit, isFalse);
    expect(vm.passwordErrorText, isNull);
    vm.dispose();
  });
  test('저장 후 GET 실패는 쓰기 실패가 아니며 재시도는 GET만 한다', () async {
    final service = FakeRatings();
    final vm = MyRatingsViewModel(service, TmdbMovieService(Dio()), 7);
    await vm.updateRating(ratingId: 25, score: 5);
    expect(service.writes, 1);
    expect(vm.refreshWarning, contains('저장은 완료'));
    service.failRead = false;
    await vm.load();
    expect(service.writes, 1);
    expect(service.reads, 2);
    expect(vm.status, MyRatingsLoadStatus.empty);
    expect(vm.refreshWarning, isNull);
    vm.dispose();
  });
  test('DELETE 204는 JSON 본문이 없어도 성공한다', () async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(Response(requestOptions: options, statusCode: 204));
        },
      ),
    );
    await RatingApiService(dio).deleteRating(7, 25);
  });
  testWidgets('기존 값이 채워지고 실패 시 코멘트를 유지한다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (_) => RatingDialog(
                  initialScore: 4,
                  initialComment: '기존 후기',
                  onSubmit: (_, comment) async =>
                      throw const ApiFailure('입력 오류', status: 400),
                ),
              ),
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    expect(find.text('기존 후기'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '바꾼 후기');
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.text('바꾼 후기'), findsOneWidget);
    expect(find.text('입력 오류'), findsOneWidget);
  });
  testWidgets('저장 성공 시 Dialog가 true로 닫힌다', (tester) async {
    bool? saved;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                saved = await showDialog<bool>(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => RatingDialog(
                    initialScore: 4,
                    onSubmit: (_, comment) async {},
                  ),
                );
              },
              child: const Text('열기'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.byType(RatingDialog), findsNothing);
    expect(saved, isTrue);
  });
}