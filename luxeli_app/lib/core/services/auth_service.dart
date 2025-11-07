class AuthService {
  String? _token;

  String? get token => _token;

  Future<bool> login(String email, String password) async {
    // Implement login logic
    return false;
  }

  Future<void> logout() async {
    _token = null;
  }

  bool get isAuthenticated => _token != null;
}

