import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:movielog/app/movie_log_app.dart';
import 'package:movielog/data/services/app_info_service.dart';
import 'package:movielog/screens/about_screen.dart';
import 'package:movielog/view_models/about_view_model.dart';

import 'fake_auth.dart';
import 'fake_favorites.dart';
import 'fake_tmdb.dart';

/// 버전 읽기 결과를 테스트가 정하는 AppInfoService
class _FakeAppInfoService implements AppInfoService {
  _FakeAppInfoService(this._read);

  final Future<String> Function() _read;

  @override
  Future<String> getVersionLabel() => _read();
}

void main() {
  group('AboutViewModel', () {
    test('처음에는 확인 중, 읽으면 버전 문구로 바꾸고 알린다', () async {
      final viewModel = AboutViewModel(
        _FakeAppInfoService(() async => '1.0.0 (1)'),
      );
      var notified = 0;
      viewModel.addListener(() => notified++);

      expect(viewModel.versionLabel, '확인 중...');
      await viewModel.load();

      expect(viewModel.versionLabel, '1.0.0 (1)');
      expect(notified, 1);
    });

    test('읽기에 실패하면 화면 전체 오류 대신 확인할 수 없음', () async {
      final viewModel = AboutViewModel(
        _FakeAppInfoService(() async => throw Exception('platform')),
      );

      await viewModel.load();

      expect(viewModel.versionLabel, '확인할 수 없음');
    });

    test('읽는 중에 dispose되면 늦게 온 결과로 알리지 않는다', () async {
      final gate = Completer<String>();
      final viewModel = AboutViewModel(_FakeAppInfoService(() => gate.future));

      final loading = viewModel.load();
      viewModel.dispose();
      gate.complete('1.0.0 (1)');

      // dispose된 ChangeNotifier에 notifyListeners를 부르면 오류가 납니다.
      await expectLater(loading, completes);
    });
  });

  group('W10 앱 정보 화면', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      PackageInfo.setMockInitialValues(
        appName: 'MovieLog',
        packageName: 'com.makeus.movielog.app',
        version: '1.0.0',
        buildNumber: '1',
        buildSignature: '',
      );
    });

    Future<void> pumpMy(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MovieLogApp(
          favoriteApiService: FakeFavoriteServer().service,
          authViewModel: await signedInAuth(),
          tmdbMovieService: fakeTmdbService(),
        ),
      );
      await tester.pumpAndSettle();
      appRouter(tester).go('/my');
      await tester.pumpAndSettle();
    }

    String location(WidgetTester tester) =>
        appRouter(tester)
            .routerDelegate
            .currentConfiguration
            .last
            .matchedLocation;

    Future<void> openAbout(WidgetTester tester) async {
      await tester.tap(find.byTooltip('앱 정보'));
      await tester.pumpAndSettle();
    }

    testWidgets('마이페이지 헤더에 앱 정보 버튼이 로그아웃 왼쪽에 있다', (tester) async {
      await pumpMy(tester);

      final about = tester.getCenter(find.byTooltip('앱 정보'));
      final logout = tester.getCenter(find.text('로그아웃'));
      expect(about.dx, lessThan(logout.dx));
    });

    testWidgets('ⓘ를 누르면 /my/about으로 가고 하단 탭 없이 버전·TMDB 출처를 보여준다', (
      tester,
    ) async {
      await pumpMy(tester);
      await openAbout(tester);

      expect(location(tester), AboutScreen.routePath);
      expect(find.byType(AboutScreen), findsOneWidget);
      expect(find.text('마이'), findsNothing); // 하단 NavigationBar 없음

      expect(find.text('MovieLog'), findsOneWidget);
      expect(find.text('버전 1.0.0 (1)'), findsOneWidget);
      expect(find.text('영화 정보 · TMDB'), findsOneWidget);
      expect(find.text(AboutScreen.tmdbNotice), findsOneWidget);
      expect(find.bySemanticsLabel('TMDB 로고'), findsOneWidget);
      expect(find.text('영화 데이터·이미지 출처를 확인합니다.'), findsOneWidget);
    });

    testWidgets('라이선스 버튼은 Flutter 라이선스 페이지를 연다', (tester) async {
      await pumpMy(tester);
      await openAbout(tester);

      await tester.ensureVisible(find.text('Flutter/패키지 라이선스 보기'));
      await tester.tap(find.text('Flutter/패키지 라이선스 보기'));
      await tester.pumpAndSettle();

      expect(find.byType(LicensePage), findsOneWidget);
    });

    testWidgets('뒤로가기를 누르면 마이페이지로 돌아온다', (tester) async {
      await pumpMy(tester);
      await openAbout(tester);

      await tester.tap(find.byTooltip('뒤로가기'));
      await tester.pumpAndSettle();

      expect(location(tester), '/my');
      expect(find.text('내 프로필'), findsOneWidget);
    });
  });
}
