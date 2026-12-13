import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/features/account/data/auth_repository.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthNotifier extends ChangeNotifier {

  AuthNotifier(this._repository, {Listenable? sessionExpired})
      : _sessionExpired = sessionExpired {
    _sessionExpired?.addListener(_onExpired);
  }

  final AuthRepository _repository;
  final Listenable? _sessionExpired;

  AuthStatus _status = AuthStatus.unknown;
  String? _username;
  ApiException? _error;
  bool _busy = false;
  bool _disposed = false;

  AuthStatus get status => _status;
  String? get username => _username;
  ApiException? get error => _error;
  bool get busy => _busy;

  Future<void> restore() async {
    final has = await _repository.hasSession();
    _status = has ? AuthStatus.signedIn : AuthStatus.signedOut;
    _notify();
  }

  Future<void> signIn(String username, String password) async {
    if (_busy) return;
    _busy = true;
    _error = null;
    _notify();
    try {
      _username = await _repository.signIn(
        username: username.trim(),
        password: password,
      );
      _status = AuthStatus.signedIn;
    } on ApiException catch (e) {
      _error = e;
    } finally {
      _busy = false;
      _notify();
    }
  }

  Future<void> signOut() async {
    await _repository.signOut();
    _username = null;
    _status = AuthStatus.signedOut;
    _notify();
  }

  void _onExpired() {
    if (_status == AuthStatus.signedIn) unawaited(signOut());
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sessionExpired?.removeListener(_onExpired);
    super.dispose();
  }
}
