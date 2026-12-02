import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../theme/app_text_styles.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _packageInfo;

  @override
  void initState() {
    super.initState();
    _packageInfo = PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('앱 정보', style: AppTextStyles.titleLarge),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: Image.asset(
                'assets/logos/movielog_logo.png',
                width: 128,
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text('MovieLog', style: AppTextStyles.titleLarge),
            ),
            FutureBuilder<PackageInfo>(
              future: _packageInfo,
              builder: (context, snapshot) {
                final info = snapshot.data;
                final String label;

                if (info != null) {
                  label = '버전 ${info.version}+${info.buildNumber}';
                } else if (snapshot.hasError) {
                  label = '버전을 확인할 수 없습니다.';
                } else {
                  label = '버전 확인 중…';
                }

                return Center(
                  child: Text(label, style: AppTextStyles.bodyMedium),
                );
              },
            ),
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      '영화 데이터 출처',
                      style: AppTextStyles.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Image.asset('assets/logos/tmdb_logo.png', width: 112),
                    const SizedBox(height: 12),
                    const Text(
                      'This product uses the TMDB API but is not endorsed or certified by TMDB.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}