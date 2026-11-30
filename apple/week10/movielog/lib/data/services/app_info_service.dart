import 'package:package_info_plus/package_info_plus.dart';

/// 설치된 앱의 버전 정보를 읽습니다. (10주차)
///
/// `pubspec.yaml`의 `version: 1.0.0+1`이 빌드 때 Android versionName·versionCode,
/// iOS CFBundleShortVersionString·CFBundleVersion으로 들어가고, 실행 중에는 이 값을 읽어 옵니다.
/// 화면에 버전을 직접 적지 않으므로 version을 바꾸고 다시 빌드하면 표시도 바뀝니다.
class AppInfoService {
  /// `1.0.0 (1)`처럼 버전 이름과 빌드 번호를 합친 문구
  Future<String> getVersionLabel() async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  }
}
