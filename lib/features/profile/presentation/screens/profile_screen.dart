import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/profile_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(myProfileProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('My Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Home',
          onPressed: () => context.go('/'),
        ),
      ),
      body: profileAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Unable to load profile',
                  style: TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 8),
                Text(error.toString()),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.invalidate(myProfileProvider),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
        data: (profile) {
          return _buildProfileContent(
            context,
            ref,
            profile ?? {},
            email: user?.email,
            displayName: user?.userMetadata?['display_name']?.toString(),
            userId: user?.id,
            authCreatedAt: user?.createdAt,
          );
        },
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> profile, {
    String? email,
    String? displayName,
    String? userId,
    String? authCreatedAt,
  }) {
    final name = profile['display_name'] ?? displayName ?? '—';
    final userEmail = profile['email'] ?? email ?? '—';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 20),

          // Profile header
          const CircleAvatar(
            radius: 48,
            child: Icon(Icons.person, size: 55),
          ),

          const SizedBox(height: 16),

          Text(
            name.toString(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            userEmail.toString(),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 32),

          const Text(
            'Personal Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _profileCard([
            _profileItem('Date of Birth', profile['birth_date']),
            _profileItem('Sex', profile['sex']),
          ]),

          const SizedBox(height: 24),

          const Text(
            'Fitness Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _profileCard([
            _profileItem('Height', profile['height_cm'] == null
                ? null
                : '${profile['height_cm']} cm'),
            _profileItem('Weight', profile['weight_kg'] == null
                ? null
                : '${profile['weight_kg']} kg'),
            _profileItem('Activity Level', profile['activity_level']),
          ]),

          const SizedBox(height: 24),

          const Text(
            'Account Information',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          _profileCard([
            _profileItem(
              'Created At',
              _formatDate(profile['created_at'] ?? authCreatedAt),
            ),
            _profileItem(
              'User ID',
              profile['id'] ?? userId,
            ),
          ]),

          const SizedBox(height: 32),

          ElevatedButton.icon(
            onPressed: () => context.go('/edit-profile'),
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profile'),
          ),

          const SizedBox(height: 12),

          OutlinedButton.icon(
            onPressed: () => _logout(context, ref),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profileCard(List<Widget> children) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        child: Column(children: children),
      ),
    );
  }

  Widget _profileItem(String label, dynamic value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 13,
        ),
      ),
      subtitle: Text(
        value?.toString() ?? '—',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatDate(dynamic value) {
    if (value == null) return '—';

    final date = DateTime.tryParse(value.toString());

    if (date == null) return value.toString();

    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authRepositoryProvider).logout();

      ref.invalidate(myProfileProvider);

      if (context.mounted) {
        context.go('/login');
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: $error'),
          ),
        );
      }
    }
  }
}
