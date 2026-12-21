
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/profile_repository.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

// Profile repository provider
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);

  return ProfileRepository(supabase);
});

// Fetch the currently authenticated user's profile
final myProfileProvider =
    FutureProvider.autoDispose<Map<String, dynamic>?>((ref) async {
  final repository = ref.watch(profileRepositoryProvider);

  return repository.getMyProfile();
});
