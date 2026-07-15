import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

class AuthState {
  final bool isLoading;
  final String? errorMessage;

  /// Keep field name `user` so existing UI can reference it.
  final fb.User? user;

  const AuthState({
    this.isLoading = false,
    this.errorMessage,
    this.user,
  });

  /// Convenience getter to keep existing UI (e.g. DashboardScreen) working
  /// even if Firebase's User doesn't have `name`.
  String get displayName {
    final u = user;
    if (u == null) return 'Ica';

    // Prefer Firebase displayName if set.
    final dn = u.displayName;
    if (dn != null && dn.trim().isNotEmpty) return dn;

    // Fallback: use email local-part.
    final email = u.email;
    if (email != null && email.contains('@')) {
      return email.split('@').first;
    }

    return 'Ica';
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState(user: null));

  Future<bool> register({required String name, required String email, required String password}) async {
    state = const AuthState(isLoading: true);

    try {
      final cred = await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Store display name so UI can show it.
      if (cred.user != null && name.trim().isNotEmpty) {
        await cred.user!.updateDisplayName(name.trim());
      }

      state = AuthState(isLoading: false, user: fb.FirebaseAuth.instance.currentUser);
      return true;
    } on fb.FirebaseAuthException catch (e) {
      state = AuthState(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = const AuthState(isLoading: false, errorMessage: 'Registrasi gagal');
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    state = const AuthState(isLoading: true);

    try {
      final cred = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      state = AuthState(isLoading: false, user: cred.user);
      return true;
    } on fb.FirebaseAuthException catch (e) {
      state = AuthState(isLoading: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = const AuthState(isLoading: false, errorMessage: 'Login gagal');
      return false;
    }
  }

  Future<void> logout() async {
    await fb.FirebaseAuth.instance.signOut();
    state = const AuthState(user: null);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});


