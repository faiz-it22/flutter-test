import 'package:flutter/material.dart';
import 'package:flutter_application_1/util/token_storage.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }


class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.unknown;
  AuthStatus get status => _status;

  AuthProvider() {
checkAuthStatus();

  }

void login() {
  _status = AuthStatus.authenticated;
  notifyListeners();
}


void logout() async {
  _status = AuthStatus.unauthenticated;
  await TokenStorage.deleteToken();
  notifyListeners();
}
  // This runs when the app first starts
  Future<void> checkAuthStatus() async {
    String? token = await TokenStorage.getToken();
    print('$token token');
    if (token != null) {
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners(); // Tells the UI to rebuild
  }
}


