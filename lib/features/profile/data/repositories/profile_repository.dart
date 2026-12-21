
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _supabase;

  ProfileRepository(this._supabase);

  // Get the currently authenticated user's profile
  Future<Map<String, dynamic>?> getMyProfile() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return response;
  }

  // Create a profile for the currently authenticated user
  Future<void> createMyProfile({
    required String displayName,
    required String birthDate,
    required String sex,
    required double heightCm,
    required double weightKg,
    required String activityLevel,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    await _supabase.from('profiles').insert({
      'id': user.id,
      'email': user.email,
      'display_name': displayName,
      'birth_date': birthDate,
      'sex': sex,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'activity_level': activityLevel,
    });
  }

  // Update the currently authenticated user's profile
  Future<void> updateMyProfile({
    String? displayName,
    String? birthDate,
    String? sex,
    double? heightCm,
    double? weightKg,
    String? activityLevel,
  }) async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    final updates = <String, dynamic>{};

    if (displayName != null) {
      updates['display_name'] = displayName;
    }

    if (birthDate != null) {
      updates['birth_date'] = birthDate;
    }

    if (sex != null) {
      updates['sex'] = sex;
    }

    if (heightCm != null) {
      updates['height_cm'] = heightCm;
    }

    if (weightKg != null) {
      updates['weight_kg'] = weightKg;
    }

    if (activityLevel != null) {
      updates['activity_level'] = activityLevel;
    }

    if (updates.isEmpty) return;

    await _supabase
        .from('profiles')
        .update(updates)
        .eq('id', user.id);
  }
}
