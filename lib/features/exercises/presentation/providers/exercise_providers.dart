import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/exercise.dart';
import '../../data/repositories/exercise_repository.dart';

// Provides the exercise repository.
final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);

  return ExerciseRepository(supabase);
});

// Manages exercise search query.
class ExerciseSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void updateQuery(String query) {
    state = query;
  }
}

final exerciseSearchQueryProvider =
    NotifierProvider<ExerciseSearchQueryNotifier, String>(
  ExerciseSearchQueryNotifier.new,
);

// Manages selected muscle group.
class SelectedMuscleGroupNotifier extends Notifier<String> {
  @override
  String build() => 'All';

  void selectMuscleGroup(String muscleGroup) {
    state = muscleGroup;
  }
}

final selectedMuscleGroupProvider =
    NotifierProvider<SelectedMuscleGroupNotifier, String>(
  SelectedMuscleGroupNotifier.new,
);

// Fetches exercises whenever search or filter changes.
final exercisesProvider = FutureProvider<List<Exercise>>((ref) {
  final repository = ref.watch(exerciseRepositoryProvider);
  final searchQuery = ref.watch(exerciseSearchQueryProvider);
  final muscleGroup = ref.watch(selectedMuscleGroupProvider);

  return repository.getExercises(
    searchQuery: searchQuery,
    muscleGroup: muscleGroup,
  );
});

// Fetches available muscle groups.
final muscleGroupsProvider = FutureProvider<List<String>>((ref) {
  final repository = ref.watch(exerciseRepositoryProvider);

  return repository.getMuscleGroups();
});
