import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../view_models/about_view_model.dart';
import '../widgets/common_app_bar.dart';

/// W10 앱 정보 화면 — 마이페이지 헤더의 ⓘ 버튼에서 push, 하단 NavigationBar 없이 표시합니다.
///
/// - MovieLog 로고·이름, 설치된 앱 버전([AboutViewModel.versionLabel])
/// - TMDB 출처 표기 — 공식 로고(색·비율 그대로)와 워크북 지정 문구
/// - 오픈소스 라이선스 — 폰트·아이콘 에셋 이름, 출처 안내, Flutter/패키지 라이선스 페이지
///
/// 배치는 Figma "W10 앱 정보·출처 안내"를 따릅니다. 시안에 없는 TMDB URL 줄은 넣지 않았습니다.
///
/// 글자 스타일은 TextStyle을 새로 만들지 않고 [AppTextStyles]를 쓰며, 색·굵기만 바꿀 때 copyWith를 씁니다.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const routePath = '/my/about';

  /// TMDB FAQ 안내에 따라 About 영역에 그대로 표시하는 문구
  static const tmdbNotice =
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  Widget build(BuildContext context) {
    final versionLabel = context.watch<AboutViewModel>().versionLabel;
    final colors = Theme.of(context).colorScheme;
    // 라이선스 영역의 회색 본문
    final secondaryBody = AppTextStyles.bodyMedium.copyWith(
      color: colors.onSurfaceVariant,
    );

    return Scaffold(
      appBar: const CommonAppBar(
        title: '앱 정보',
        titleStyle: AppTheme.appBarTitleBold,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 48),
          Center(
            child: Image.asset('assets/logos/movielog_logo.png', width: 84),
          ),
          const SizedBox(height: 32),
          Text(
            'MovieLog',
            textAlign: TextAlign.center,
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '버전 $versionLabel',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
          const SizedBox(height: 36),
          // TMDB 출처 — 사용자가 찾을 수 있는 위치에 두고, 보증처럼 보이지 않게 문구를 그대로 씁니다.
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '영화 정보 · TMDB',
                  style: AppTextStyles.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 12),
                // 공식 로고(blue_short) — 너비만 지정해 원본 비율을 유지합니다.
                Image.asset(
                  'assets/logos/tmdb_logo.png',
                  width: 120,
                  semanticLabel: 'TMDB 로고',
                ),
                const SizedBox(height: 16),
                Text(
                  tmdbNotice,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            '오픈소스 라이선스',
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text('Manrope · Material Symbols', style: secondaryBody),
          const SizedBox(height: 28),
          Text('영화 데이터·이미지 출처를 확인합니다.', style: secondaryBody),
          // showLicensePage는 Flutter·패키지 라이선스만 보여 줍니다.
          // 폰트·아이콘 원본 라이선스는 licenses/ 폴더와 ASSET-NOTICE.md에 있습니다.
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: 'MovieLog',
              ),
              child: const Text('Flutter/패키지 라이선스 보기'),
            ),
          ),
        ],
      ),
    );
  }
}
