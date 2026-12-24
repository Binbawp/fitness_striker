import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/profile_setup_screen.dart';
import '../../features/exercises/presentation/screens/exercise_list_screen.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/exercises',
        builder: (context, state) => const ExerciseListScreen(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
    ],
  );

  ref.onDispose(router.dispose);

  return router;
});

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    final currentUser = authState.when(
      data: (state) => state.session?.user,
      loading: () => null,
      error: (error, stackTrace) => null,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('FitnessStriker'),
        actions: [
          if (currentUser != null)
            IconButton(
              icon: const Icon(Icons.person),
              tooltip: 'My Profile',
              onPressed: () => context.go('/profile'),
            ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.fitness_center, size: 60),
            const SizedBox(height: 16),
            const Text(
              'Welcome to FitnessStriker!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            if (currentUser == null) ...[
              ElevatedButton(
                onPressed: () => context.go('/login'),
                child: const Text('Login'),
              ),

              ElevatedButton(
                onPressed: () => context.go('/register'),
                child: const Text('Register'),
              ),
            ] else ...[
              ElevatedButton.icon(
                onPressed: () => context.go('/exercises'),
                icon: const Icon(Icons.fitness_center),
                label: const Text('Exercise Library'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
