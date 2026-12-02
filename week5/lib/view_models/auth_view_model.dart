import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/network/api_error.dart';
import '../core/storage/token_storage.dart';
import '../data/models/login_models.dart';
import '../data/models/member_info.dart';
import '../data/services/auth_api_service.dart';
import '../data/services/member_api_service.dart';

enum AuthStatus { initializing, signedOut, authenticating, signedIn, retryRequired }

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._authApi, this._memberApi, this._storage);

  final AuthApiService _authApi;
  final MemberApiService _memberApi;
  final TokenStorage _storage;

  AuthStatus status = AuthStatus.initializing;
  MemberInfo? member;
  String? message;
  String? memberError;
  bool loadingMember = false;
  bool clearingSession = false;

  bool _sessionExpired = false;
  bool _disposed = false;
  int _sessionVersion = 0;
  int get sessionVersion => _sessionVersion;

  bool _isCurrent(int version) => !_disposed && version == _sessionVersion;

  bool isSignedInSession(int version) =>
      _isCurrent(version) && status == AuthStatus.signedIn;

  Future<void> login(String email, String password) async {
    if (clearingSession || status != AuthStatus.signedOut) return;

    final version = ++_sessionVersion;
    status = AuthStatus.authenticating;
    message = null;
    notifyListeners();

    var savingToken = false;
    try {
      final result = await _authApi.login(
        LoginRequest(email: email, password: password),
      );
      if (!_isCurrent(version)) return;

      savingToken = true;
      await _storage.saveAccessToken(result.accessToken);
      if (!_isCurrent(version)) return;

      status = AuthStatus.signedIn;
    } on DioException catch (error) {
      if (!_isCurrent(version)) return;
      status = AuthStatus.signedOut;
      message = apiErrorCode(error) == 'AUTH401_1'
          ? '이메일 또는 비밀번호를 확인해 주세요.'
          : '로그인 요청에 실패했어요. 다시 시도해 주세요.';
    } catch (_) {
      if (!_isCurrent(version)) return;
      status = AuthStatus.signedOut;
      message = savingToken
          ? '로그인 정보를 안전하게 저장하지 못했어요.'
          : '로그인 응답을 처리하지 못했어요.';
    }

    notifyListeners();
  }

  Future<void> restoreSession() async {
    if (_disposed ||
        clearingSession ||
        (status != AuthStatus.initializing &&
            status != AuthStatus.retryRequired)) {
      return;
    }

    final version = ++_sessionVersion;
    status = AuthStatus.initializing;
    message = null;
    member = null;
    memberError = null;
    notifyListeners();

    try {
      final token = await _storage.readAccessToken();
      if (!_isCurrent(version)) return;

      if (token == null || token.isEmpty) {
        status = AuthStatus.signedOut;
      } else {
        final me = await _memberApi.fetchMe();
        if (!_isCurrent(version)) return;
        member = me;
        status = AuthStatus.signedIn;
      }
    } on DioException catch (error) {
      if (!_isCurrent(version)) return;
      if (isSessionError(error)) {
        await _clearSession(expired: true);
        return;
      }
      status = AuthStatus.retryRequired;
      message = '로그인 상태를 확인하지 못했어요. 다시 시도해 주세요.';
    } catch (_) {
      if (!_isCurrent(version)) return;
      status = AuthStatus.retryRequired;
      message = '저장된 로그인 정보를 확인하지 못했어요.';
    }

    notifyListeners();
  }

  Future<void> loadMember() async {
    if (status != AuthStatus.signedIn || loadingMember || member != null) {
      return;
    }

    final version = sessionVersion;
    loadingMember = true;
    memberError = null;
    notifyListeners();

    try {
      final me = await _memberApi.fetchMe();
      if (isSignedInSession(version)) member = me;
    } on DioException catch (error) {
      if (!isSignedInSession(version)) return;
      if (isSessionError(error)) {
        await expireSession(version);
        return;
      }
      memberError = '내 정보를 불러오지 못했어요.';
    } catch (_) {
      if (isSignedInSession(version)) {
        memberError = '내 정보 응답을 처리하지 못했어요.';
      }
    } finally {
      if (isSignedInSession(version)) {
        loadingMember = false;
        notifyListeners();
      }
    }
  }

  void updateMember(MemberInfo updated) {
    if (status != AuthStatus.signedIn) return;
    member = updated;
    notifyListeners();
  }

  Future<void> expireSession(int version) async {
    if (isSignedInSession(version)) await _clearSession(expired: true);
  }

  Future<void> logout() async {
    if (status == AuthStatus.signedIn) await _clearSession(expired: false);
  }

  Future<void> _clearSession({required bool expired}) async {
    if (_disposed || clearingSession) return;

    final version = ++_sessionVersion;
    clearingSession = true;
    member = null;
    memberError = null;
    loadingMember = false;
    status = AuthStatus.signedOut;
    message = null;
    _sessionExpired = expired;
    notifyListeners();

    try {
      await _storage.deleteAccessToken();
    } catch (_) {
      if (_isCurrent(version)) {
        message = '저장된 로그인 정보를 삭제하지 못했어요.';
      }
    } finally {
      clearingSession = false;
      if (_isCurrent(version)) notifyListeners();
    }
  }

  bool consumeSessionExpired() {
    final expired = _sessionExpired;
    _sessionExpired = false;
    return expired;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}