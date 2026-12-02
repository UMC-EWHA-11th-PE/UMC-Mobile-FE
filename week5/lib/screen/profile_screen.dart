import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../theme/app_text_styles.dart';
import '../view_models/auth_view_model.dart';
import '../view_models/learning_member_session.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthViewModel>().loadMember();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final learning = context.watch<LearningMemberSession>();
    final member = auth.member;

    return Scaffold(
      appBar: AppBar(
        title: const Text('내 프로필'),
        actions: [
          IconButton(
            tooltip: '앱 정보',
            onPressed: () => context.push('/my/about'),
            icon: const Icon(Icons.info_outline),
          ),
          IconButton(
            tooltip: '로그아웃',
            onPressed: auth.clearingSession ? null : auth.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const CircleAvatar(
            radius: 42,
            child: Icon(Icons.person_outline, size: 42),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              member?.nickname ?? 'MovieLog 회원',
              style: AppTextStyles.titleLarge,
            ),
          ),
          if (auth.loadingMember) const LinearProgressIndicator(),
          if (auth.memberError case final error?)
            TextButton(onPressed: auth.loadMember, child: Text('$error 다시 시도')),
          const SizedBox(height: 24),
          if (learning.memberIdFor(member?.email) != null)
            Card(
              child: ListTile(
                title: const Text('내가 등록한 평점'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/my/ratings'),
              ),
            ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bookmark_border),
              title: const Text('내 즐겨찾기'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/my/favorites'),
            ),
          ),
        ],
      ),
    );
  }
}