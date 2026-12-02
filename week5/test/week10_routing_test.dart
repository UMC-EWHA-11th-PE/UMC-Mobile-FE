import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:week2/core/storage/token_storage.dart';
import 'package:week2/data/services/auth_api_service.dart';
import 'package:week2/data/services/favorite_api_service.dart';
import 'package:week2/data/services/member_api_service.dart';
import 'package:week2/router/app_router.dart';
import 'package:week2/view_models/auth_view_model.dart';
import 'package:week2/view_models/learning_member_session.dart';

class _MemoryTokenStorage implements TokenStorage {
  String? token;

  @override
  Future<void> saveAccessToken(String value) async {
    token = value;
  }

  @override
  Future<String?> readAccessToken() async => token;

  @override
  Future<void> deleteAccessToken() async {
    token = null;
  }
}

void main() {
  testWidgets('로그아웃하면 보호 화면 접근 시 로그인으로 이동한다', (tester) async {
    final storage = _MemoryTokenStorage()..token = 'test-token';
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (request, handler) {
            final Object result = switch (request.path) {
              '/v8/members/me' => {
                'email': 'test@example.com',
                'nickname': '테스트',
                'createdAt': '2026-09-06T12:14:03.000Z',
              },
              '/v8/favorites' => <Object>[],
              _ => throw StateError('Unexpected request: ${request.path}'),
            };

            handler.resolve(
              Response(
                requestOptions: request,
                statusCode: 200,
                data: {
                  'isSuccess': true,
                  'code': 'COMMON200',
                  'message': 'ok',
                  'result': result,
                },
              ),
            );
          },
        ),
      );

    final auth = AuthViewModel(
      AuthApiService(dio),
      MemberApiService(dio),
      storage,
    );
    await tester.runAsync(auth.restoreSession);

    final learning = LearningMemberSession();
    final router = AppRouter.createRouter(auth);
    router.go('/my');

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: learning),
          Provider(create: (_) => FavoriteApiService(dio)),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('내 즐겨찾기'), findsOneWidget);
    await tester.tap(find.byTooltip('로그아웃'));
    await tester.pumpAndSettle();
    expect(storage.token, isNull);

    router.go('/my/about');
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/login');
    expect(find.byType(TextFormField), findsNWidgets(2));

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    auth.dispose();
    learning.dispose();
  });
}