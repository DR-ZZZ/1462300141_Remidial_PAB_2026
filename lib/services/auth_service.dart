import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class MockUser {
  final String uid;
  final String? email;
  MockUser({required this.uid, this.email});
}

class MockUserCredential {
  final MockUser? user;
  MockUserCredential(this.user);
}

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;

  static Map<String, String>? _mockUser;

  static void setMockUser(String uid, String email) {
    _mockUser = {"uid": uid, "email": email};
  }

  static void clearMockUser() {
    _mockUser = null;
  }

  bool _isOffline() {
    try {
      return auth.app.options.projectId == "dummy-project-id";
    } catch (_) {
      return true;
    }
  }

  String? get currentUserUid {
    if (_isOffline()) {
      return _mockUser?["uid"];
    }
    return auth.currentUser?.uid;
  }

  String? get currentUserEmail {
    if (_isOffline()) {
      return _mockUser?["email"];
    }
    return auth.currentUser?.email;
  }

  Future<dynamic> register(String email, String password) async {
    if (_isOffline()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String? existingUser = prefs.getString("mock_user_$email");
      if (existingUser != null) {
        throw FirebaseAuthException(
          code: "email-already-in-use",
          message: "Email ini sudah digunakan oleh akun lain.",
        );
      }

      String uid = "mock_uid_${DateTime.now().millisecondsSinceEpoch}";

      await prefs.setString("mock_user_$email", jsonEncode({
        "uid": uid,
        "password": password,
      }));

      await prefs.setString("mock_current_user", jsonEncode({
        "uid": uid,
        "email": email,
      }));

      setMockUser(uid, email);

      return MockUserCredential(MockUser(uid: uid, email: email));
    }

    return await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<dynamic> login(String email, String password) async {
    if (_isOffline()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();

      String? userData = prefs.getString("mock_user_$email");
      if (userData == null) {
        throw FirebaseAuthException(
          code: "user-not-found",
          message: "Akun dengan email ini tidak ditemukan.",
        );
      }

      Map<String, dynamic> userMap = jsonDecode(userData);
      if (userMap["password"] != password) {
        throw FirebaseAuthException(
          code: "wrong-password",
          message: "Password yang Anda masukkan salah.",
        );
      }

      String uid = userMap["uid"];
      await prefs.setString("mock_current_user", jsonEncode({
        "uid": uid,
        "email": email,
      }));

      setMockUser(uid, email);

      return MockUserCredential(MockUser(uid: uid, email: email));
    }

    return await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> resetPassword(String email) async {
    if (_isOffline()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? userData = prefs.getString("mock_user_$email");
      if (userData == null) {
        throw FirebaseAuthException(
          code: "user-not-found",
          message: "Akun dengan email ini tidak ditemukan.",
        );
      }
      return;
    }
    await auth.sendPasswordResetEmail(email: email);
  }

  Future<void> logout() async {
    if (_isOffline()) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove("mock_current_user");
      clearMockUser();
      return;
    }
    await auth.signOut();
  }
}
