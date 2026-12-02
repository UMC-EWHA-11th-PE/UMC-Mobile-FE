import 'package:flutter/foundation.dart';

import '../data/models/movie_log_models.dart';
import '../data/services/movie_log_error.dart';
import '../data/services/sign_up_service.dart';

enum SubmitStatus { idle, submitting, success, error }

class SignUpViewModel extends ChangeNotifier {
  SignUpViewModel(this._service);

  final SignUpService _service;

  String nickname = '';
  String email = '';
  String password = '';

  bool agreed = false;
  bool checkingNickname = false;
  bool checkingEmail = false;

  bool? nicknameAvailable;
  bool? emailAvailable;

  String? nicknameMessage;
  String? emailMessage;
  String? passwordErrorText;
  String? snackbarMessage;

  SubmitStatus submitStatus = SubmitStatus.idle;
  int? createdMemberId;

  int _nicknameVersion = 0;
  int _emailVersion = 0;
  bool _alive = true;

  bool get submitting => submitStatus == SubmitStatus.submitting;

  static String? validateNickname(String value) {
    final length = value.trim().length;
    return length < 2 || length > 12 ? '닉네임은 2~12자여야 합니다.' : null;
  }

  static String? validateEmail(String value) {
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
    return valid ? null : '올바른 이메일을 입력해 주세요.';
  }

  static String? validatePassword(String value) {
    if (value.length < 8 ||
        !RegExp(r'[a-z]').hasMatch(value) ||
        !RegExp(r'[A-Z]').hasMatch(value) ||
        !RegExp(r'[0-9]').hasMatch(value) ||
        !RegExp(r'[!@#$%^&*]').hasMatch(value)) {
      return '8자 이상, 대문자·소문자·숫자·특수문자(!@#\$%^&*)를 포함해 주세요.';
    }
    return null;
  }

  bool get canSubmit =>
      !submitting &&
      !checkingNickname &&
      !checkingEmail &&
      agreed &&
      nicknameAvailable == true &&
      emailAvailable == true &&
      validateNickname(nickname) == null &&
      validateEmail(email) == null &&
      validatePassword(password) == null;

  void nicknameChanged(String value) {
    nickname = value;
    _nicknameVersion++;
    checkingNickname = false;
    nicknameAvailable = null;
    nicknameMessage = null;
    passwordErrorText = null;
    snackbarMessage = null;
    _emit();
  }

  void emailChanged(String value) {
    email = value;
    _emailVersion++;
    checkingEmail = false;
    emailAvailable = null;
    emailMessage = null;
    passwordErrorText = null;
    snackbarMessage = null;
    _emit();
  }

  void passwordChanged(String value) {
    password = value;
    passwordErrorText = null;
    snackbarMessage = null;
    _emit();
  }

  void agreeChanged(bool value) {
    agreed = value;
    _emit();
  }

  Future<void> checkNickname() async {
    if (submitting || checkingNickname || validateNickname(nickname) != null) {
      return;
    }

    final version = ++_nicknameVersion;
    final value = nickname.trim();

    checkingNickname = true;
    nicknameAvailable = null;
    nicknameMessage = null;
    _emit();

    try {
      final available = await _service.checkNickname(value);
      if (!_alive || version != _nicknameVersion) return;

      nicknameAvailable = available;
      nicknameMessage = available
          ? '사용 가능한 닉네임입니다.'
          : '이미 사용 중인 닉네임입니다.';
    } catch (error) {
      if (!_alive || version != _nicknameVersion) return;
      nicknameMessage = toApiFailure(error).message;
    } finally {
      if (_alive && version == _nicknameVersion) {
        checkingNickname = false;
        _emit();
      }
    }
  }

  Future<void> checkEmail() async {
    if (submitting || checkingEmail || validateEmail(email) != null) {
      return;
    }

    final version = ++_emailVersion;
    final value = email.trim();

    checkingEmail = true;
    emailAvailable = null;
    emailMessage = null;
    _emit();

    try {
      final available = await _service.checkEmail(value);
      if (!_alive || version != _emailVersion) return;

      emailAvailable = available;
      emailMessage = available
          ? '사용 가능한 이메일입니다.'
          : '이미 사용 중인 이메일입니다.';
    } catch (error) {
      if (!_alive || version != _emailVersion) return;
      emailMessage = toApiFailure(error).message;
    } finally {
      if (_alive && version == _emailVersion) {
        checkingEmail = false;
        _emit();
      }
    }
  }

  Future<void> submit() async {
    if (!canSubmit) return;

    submitStatus = SubmitStatus.submitting;
    createdMemberId = null;
    passwordErrorText = null;
    snackbarMessage = null;
    _emit();

    try {
      final response = await _service.signUp(
        CreateMemberRequest(
          email: email,
          password: password,
          nickname: nickname,
        ),
      );
      if (!_alive) return;

      createdMemberId = response.result!.memberId;
      password = '';
      submitStatus = SubmitStatus.success;
    } catch (error) {
      if (!_alive) return;

      final failure = toApiFailure(error);
      submitStatus = SubmitStatus.error;

      if (failure.status == 400 && failure.message.contains('비밀번호')) {
        passwordErrorText = failure.message;
      } else {
        snackbarMessage = failure.message;
      }

      if (failure.status == 409) {
        nicknameAvailable = null;
        emailAvailable = null;
        nicknameMessage = null;
        emailMessage = null;
      }
    }

    _emit();
  }

  void _emit() {
    if (_alive) notifyListeners();
  }

  @override
  void dispose() {
    _alive = false;
    password = '';
    super.dispose();
  }
}