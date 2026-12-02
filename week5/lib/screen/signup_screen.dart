import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../view_models/learning_member_session.dart';
import '../view_models/sign_up_view_model.dart';
import '../widget/movielog_button.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _nickname = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _agreed = false;

  String? _validateEmail(String value) {
    final email = value.trim();
    if (email.isEmpty) return '이메일을 입력해 주세요.';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return '올바른 이메일 형식이 아닙니다.';
    }
    return null;
  }

  Future<void> _submit(SignUpViewModel vm) async {
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    await vm.submit();
    if (!mounted) return;

    final memberId = vm.createdMemberId;
    if (vm.submitStatus == SubmitStatus.success && memberId != null) {
      context.read<LearningMemberSession>().setMemberId(memberId, _email.text);
      _password.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('회원가입을 완료했습니다. 로그인해 주세요.')),
      );
      context.go('/login');
    } else if (vm.snackbarMessage case final message?) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  void dispose() {
    _nickname.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SignUpViewModel>();

    return PopScope(
      canPop: !vm.submitting,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('회원가입'),
          centerTitle: true,
          leading: IconButton(
            onPressed: vm.submitting ? null : () => context.go('/login'),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                const SizedBox(height: 36),
                Text(
                  '환영합니다!',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  '간단한 정보만 입력하고 시작해 보세요.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                _checkField(
                  label: '닉네임',
                  controller: _nickname,
                  validate: SignUpViewModel.validateNickname,
                  onChanged: vm.nicknameChanged,
                  onCheck: vm.checkNickname,
                  checking: vm.checkingNickname,
                  available: vm.nicknameAvailable,
                  message: vm.nicknameMessage,
                  submitting: vm.submitting,
                ),
                const SizedBox(height: 20),
                _checkField(
                  label: '이메일',
                  controller: _email,
                  validate: _validateEmail,
                  onChanged: vm.emailChanged,
                  onCheck: vm.checkEmail,
                  checking: vm.checkingEmail,
                  available: vm.emailAvailable,
                  message: vm.emailMessage,
                  submitting: vm.submitting,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _password,
                  enabled: !vm.submitting,
                  obscureText: true,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (value) =>
                      SignUpViewModel.validatePassword(value ?? ''),
                  onChanged: vm.passwordChanged,
                  decoration: InputDecoration(
                    labelText: '비밀번호',
                    errorText: vm.passwordErrorText,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 32),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('필수 약관에 동의합니다'),
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _agreed,
                  onChanged: vm.submitting
                      ? null
                      : (value) {
                          final agreed = value ?? false;
                          setState(() => _agreed = agreed);
                          vm.agreeChanged(agreed);
                        },
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: vm.canSubmit && !vm.submitting
                      ? () => _submit(vm)
                      : null,
                  child: Text(vm.submitting ? '가입 중…' : '가입하기'),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('이미 계정이 있나요?'),
                    TextButton(
                      onPressed:
                          vm.submitting ? null : () => context.go('/login'),
                      child: const Text('로그인'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _checkField({
    required String label,
    required TextEditingController controller,
    required String? Function(String) validate,
    required ValueChanged<String> onChanged,
    required VoidCallback onCheck,
    required bool checking,
    required bool? available,
    required String? message,
    required bool submitting,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: controller,
                enabled: !submitting,
                keyboardType: keyboardType,
                textInputAction: TextInputAction.next,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) => validate(value ?? ''),
                onChanged: onChanged,
                decoration: InputDecoration(
                  labelText: label,
                  border: const OutlineInputBorder(),
                  suffixIcon: available == true
                      ? const Icon(Icons.check_circle, color: Color(0xFF6750A4))
                      : null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            MovieLogButton(
              label: '중복 확인',
              isLoading: checking,
              onPressed: submitting || checking || validate(controller.text) != null
                  ? null
                  : onCheck,
            ),
          ],
        ),
        if (checking)
          Text('$label 사용 가능 여부를 확인 중입니다.')
        else if (message != null)
          Text(
            message,
            style: TextStyle(
              color: available == true ? Colors.green : Colors.red,
            ),
          ),
      ],
    );
  }
}
