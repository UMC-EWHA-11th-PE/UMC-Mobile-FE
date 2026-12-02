import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../view_models/auth_view_model.dart';
import '../widget/movielog_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _credentialsError = '이메일 또는 비밀번호를 확인해 주세요.';

  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _editedSinceSubmit = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      if (context.read<AuthViewModel>().consumeSessionExpired()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('로그인이 만료됐어요. 다시 로그인해 주세요.')),
        );
      }
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _onInputChanged(String _) {
    if (!_editedSinceSubmit) {
      setState(() => _editedSinceSubmit = true);
    }
  }

  Future<void> _submit(AuthViewModel auth) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _editedSinceSubmit = false);
    await auth.login(_email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final authenticating = auth.status == AuthStatus.authenticating;
    final busy = authenticating || auth.clearingSession;
    final message = _editedSinceSubmit ? null : auth.message;
    final invalidCredentials = message == _credentialsError;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          '로그인',
          style: AppTextStyles.titleMedium.copyWith(color: AppColors.violet),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              const SizedBox(height: 48),
              Center(
                child: Image.asset(
                  'assets/logos/movielog_logo.png',
                  width: 72,
                  height: 72,
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text('MovieLog에 로그인', style: AppTextStyles.titleLarge),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _email,
                enabled: !busy,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: '이메일',
                  border: OutlineInputBorder(),
                ),
                onChanged: _onInputChanged,
                validator: (value) => (value ?? '').trim().isEmpty
                    ? '이메일을 입력해 주세요.'
                    : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _password,
                enabled: !busy,
                obscureText: true,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: '비밀번호',
                  border: const OutlineInputBorder(),
                  errorText: invalidCredentials ? message : null,
                ),
                onChanged: _onInputChanged,
                onFieldSubmitted: (_) {
                  if (!busy) _submit(auth);
                },
                validator: (value) => (value ?? '').isEmpty
                    ? '비밀번호를 입력해 주세요.'
                    : null,
              ),
              if (message != null && !invalidCredentials) ...[
                const SizedBox(height: 12),
                Text(
                  message,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 48),
              SizedBox(
                height: 48,
                child: MovieLogButton(
                  label: '로그인',
                  isLoading: authenticating,
                  onPressed: busy ? null : () => _submit(auth),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('계정이 없나요?'),
                  TextButton(
                    onPressed: busy ? null : () => context.push('/signup'),
                    child: const Text('회원가입'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}