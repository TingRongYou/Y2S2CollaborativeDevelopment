// lib/src/features/user/data/datasources/auth_remote_datasource.dart

import 'package:firebase_auth/firebase_auth.dart' as fb;

class AuthRemoteDataSource {
  final fb.FirebaseAuth _auth;

  AuthRemoteDataSource(this._auth);

  Future<fb.UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<fb.UserCredential> signUpWithEmailAndPassword({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> changePassword(String newPassword) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception("No signed-in user.");
    await user.updatePassword(newPassword);
  }

  Future<void> signOut() => _auth.signOut();

  fb.User? get currentUser => _auth.currentUser;
}
