import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/supabase_service.dart';
import '../services/secure_storage_service.dart';
import '../models/user_model.dart';
import '../services/hive_service.dart';

class AuthRepository {
  final _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

  User? get currentUser => SupabaseService.currentUser;
  bool get isAuthenticated => SupabaseService.isAuthenticated;
  Stream<AuthState> get authStateStream => SupabaseService.authStateChanges;

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await SupabaseService.signUpWithEmail(
      email: email,
      password: password,
      fullName: fullName,
    );

    if (response.user != null) {
      await _saveUserToHive(response.user!, fullName: fullName);
    }

    return response;
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final response = await SupabaseService.signInWithEmail(
      email: email,
      password: password,
    );

    if (response.user != null) {
      await SecureStorageService.saveUserId(response.user!.id);
    }

    return response;
  }

  Future<void> signInWithGoogle() async {
    await SupabaseService.signInWithGoogle();
  }

  Future<void> signOut() async {
    await SupabaseService.signOut();
    await SecureStorageService.clearAuthData();
    await HiveService.clearAll();
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await SupabaseService.sendPasswordResetEmail(email);
  }

  Future<void> _saveUserToHive(User user, {String? fullName}) async {
    final userModel = UserModel(
      id: user.id,
      email: user.email ?? '',
      fullName: fullName ?? user.userMetadata?['full_name'] as String?,
      memberSince: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await HiveService.usersBox.put(user.id, userModel);
    await SecureStorageService.saveUserId(user.id);
  }

  UserModel? getCachedUser(String userId) {
    return HiveService.usersBox.get(userId);
  }
}
