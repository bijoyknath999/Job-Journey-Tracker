import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static Future<void> init() async {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
  }

  static User? get currentUser => client.auth.currentUser;

  static String? get currentUserId => client.auth.currentUser?.id;

  static bool get isAuthenticated => client.auth.currentUser != null;

  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  static Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
  }) async {
    return client.auth.signUp(
      email: email,
      password: password,
      data: fullName != null ? {'full_name': fullName} : null,
    );
  }

  static Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<bool> signInWithGoogle() async {
    return client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'com.rootdev.job.journey://login-callback',
    );
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static Future<void> sendPasswordResetEmail(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  // Generic CRUD helpers
  static Future<List<Map<String, dynamic>>> fetchAll(
    String table, {
    String? userId,
    String? orderBy,
    bool ascending = false,
  }) async {
    var query = client.from(table).select();
    if (userId != null) {
      query = query.eq('user_id', userId) as dynamic;
    }
    if (orderBy != null) {
      query = query.order(orderBy, ascending: ascending) as dynamic;
    }
    final response = await query;
    return List<Map<String, dynamic>>.from(response as List);
  }

  static Future<Map<String, dynamic>?> fetchById(
    String table,
    String id,
  ) async {
    final response =
        await client.from(table).select().eq('id', id).maybeSingle();
    return response;
  }

  static Future<Map<String, dynamic>> upsert(
    String table,
    Map<String, dynamic> data,
  ) async {
    final response =
        await client.from(table).upsert(data).select().single();
    return response;
  }

  static Future<void> delete(String table, String id) async {
    await client.from(table).delete().eq('id', id);
  }

  // Storage helpers
  static Future<String> uploadFile({
    required String bucket,
    required String path,
    required List<int> bytes,
    String contentType = 'application/pdf',
  }) async {
    await client.storage.from(bucket).uploadBinary(
          path,
          bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return client.storage.from(bucket).getPublicUrl(path);
  }

  static Future<void> deleteFile({
    required String bucket,
    required String path,
  }) async {
    await client.storage.from(bucket).remove([path]);
  }
}
