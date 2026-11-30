import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Figma Typography를 옮긴 글자 스타일입니다. (1주차 값, 10주차에 클래스로 분리)
///
/// [AppTheme]의 textTheme이 이 값을 그대로 쓰므로, 화면에서는
/// `Theme.of(context).textTheme.titleLarge`와 `AppTextStyles.titleLarge`가 같은 스타일입니다.
/// 위젯에서 `TextStyle`을 새로 만들지 않고, 색·굵기만 바꿀 때 `copyWith`를 씁니다.
///
/// height는 line-height / font-size로 계산합니다.
class AppTextStyles {
  const AppTextStyles._();

  static const String fontFamily = 'Manrope';

  /// 홈 인사말·배너 제목, 영화 상세 제목 — Manrope 500 / 28 / 36 / 0
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    height: 36 / 28,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );

  /// 회원가입 (헤더 제목), 앱 정보 MovieLog — Manrope 500 / 22 / 28 / 0
  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    height: 28 / 22,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );

  /// 라벨, 약관 문구, 버튼, 환영 문구 — Manrope 500 / 16 / 24 / 0
  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );

  /// 영화 상세 장르 칩·하단 버튼 — Manrope 500 / 14 / 20 / 0.1
  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0.1,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurface,
  );

  /// 입력 텍스트 — Manrope 400 / 16 / 24 / 0
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    color: AppColors.inputText,
  );

  /// 영화 상세 연도·장르·러닝타임, 별점 참여 수 — Manrope 400 / 14 / 20 / 0.25
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    height: 20 / 14,
    letterSpacing: 0.25,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );

  /// 오류 안내 문구, 앱 정보 버전 — Manrope 500 / 12 / 16
  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 16 / 12,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
  );

  /// 시작 화면 FLUTTER 1주차 — Manrope 500 / 11 / 16 / 0.55
  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    height: 16 / 11,
    letterSpacing: 0.55,
    fontWeight: FontWeight.w500,
    color: AppColors.onSurfaceVariant,
  );

  /// 가입하기 — Manrope 500 / 16 / 24 / 0 (색은 버튼 테마가 정함)
  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    height: 24 / 16,
    letterSpacing: 0,
    fontWeight: FontWeight.w500,
  );
}
