import 'package:flutter_test/flutter_test.dart';
import 'package:movielog/data/services/app_info_service.dart';
import 'package:movielog/router/app_router.dart';
import 'package:movielog/view_models/about_view_model.dart';
import 'package:movielog/view_models/auth_view_model.dart';

class _FakeAppInfoService implements AppInfoService {
  _FakeAppInfoService({this.label, this.fail = false});

  final String? label;
  final bool fail;

  @override
  Future<String> getVersionLabel() async {
    if (fail) throw Exception('no platform');
    return label!;
  }
}

void main() {
  group('authRedirect', () {
    test('세션 확인 중에는 스플래시(/start)에 머문다', () {
      expect(authRedirect(AuthStatus.initializing, '/home'), '/start');
      expect(authRedirect(AuthStatus.initializing, '/start'), isNull);
    });

    test('로그아웃 상태에서는 보호 화면 접근이 차단된다', () {
      expect(authRedirect(AuthStatus.signedOut, '/my'), '/login');
      expect(authRedirect(AuthStatus.signedOut, '/my/about'), '/login');
      expect(authRedirect(AuthStatus.signedOut, '/login'), isNull);
      expect(authRedirect(AuthStatus.signedOut, '/register'), isNull);
    });

    test('로그인 상태에서 로그인 화면은 홈으로, 앱 정보는 그대로', () {
      expect(authRedirect(AuthStatus.signedIn, '/login'), '/home');
      expect(authRedirect(AuthStatus.signedIn, '/my/about'), isNull);
    });
  });

  group('AboutViewModel', () {
    test('버전 문구를 읽어 온다', () async {
      final vm = AboutViewModel(_FakeAppInfoService(label: '1.0.0 (1)'));
      expect(vm.versionLabel, '확인 중...');
      await vm.load();
      expect(vm.versionLabel, '1.0.0 (1)');
    });

    test('읽기에 실패하면 안내 문구로 바꾼다', () async {
      final vm = AboutViewModel(_FakeAppInfoService(fail: true));
      await vm.load();
      expect(vm.versionLabel, '확인할 수 없음');
    });

    test('dispose 뒤에 load가 끝나도 예외가 나지 않는다', () async {
      final vm = AboutViewModel(_FakeAppInfoService(label: '1.0.0 (1)'));
      final future = vm.load();
      vm.dispose();
      await expectLater(future, completes);
    });
  });
}
