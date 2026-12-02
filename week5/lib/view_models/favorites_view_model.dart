import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../core/network/api_error.dart';
import '../data/services/favorite_api_service.dart';
import 'auth_view_model.dart';

class FavoritesViewModel extends ChangeNotifier {
  FavoritesViewModel(this._api, this._auth) : _version = _auth.sessionVersion;

  final FavoriteApiService _api;
  final AuthViewModel _auth;
  final int _version;

  bool _disposed = false;
  bool _loaded = false;
  bool busy = false;
  String? error;
  Set<int> _ids = {};

  bool get loaded => _loaded;
  List<int> get movieIds => List.unmodifiable(_ids);

  bool contains(int movieId) => _ids.contains(movieId);

  bool get _active => !_disposed && _auth.isSignedInSession(_version);

  Future<void> load() {
    return _run(() async {
      final ids = await _api.fetchMovieIds();
      if (!_active) return;

      _ids = ids;
      _loaded = true;
    }, '즐겨찾기를 불러오지 못했어요.');
  }

  Future<void> toggle(int movieId) {
    if (!_loaded) return load();

    final add = !contains(movieId);

    return _run(() async {
      try {
        await _api.setFavorite(movieId, add);
      } on DioException catch (exception) {
        final code = apiErrorCode(exception);
        final alreadyInRequestedState =
            (add && code == 'FAVORITE409_1') ||
            (!add && code == 'FAVORITE404_1');

        if (!alreadyInRequestedState) rethrow;
      }

      if (!_active) return;

      if (add) {
        _ids.add(movieId);
      } else {
        _ids.remove(movieId);
      }
    }, '즐겨찾기를 변경하지 못했어요. 다시 시도해 주세요.');
  }

  Future<void> _run(
    Future<void> Function() action,
    String failureMessage,
  ) async {
    if (!_active || busy) return;

    busy = true;
    error = null;
    notifyListeners();

    try {
      await action();
    } on DioException catch (exception) {
      if (_active && isSessionError(exception)) {
        await _auth.expireSession(_version);
      } else if (_active) {
        error = failureMessage;
      }
    } catch (_) {
      if (_active) error = failureMessage;
    } finally {
      if (_active) {
        busy = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}