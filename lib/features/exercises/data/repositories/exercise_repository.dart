import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/exercise.dart';

class ExerciseRepository {
  final SupabaseClient _supabase;

  ExerciseRepository(this._supabase);

  Future<List<Exercise>> getExercises({
    String? searchQuery,
    String? muscleGroup,
  }) async {
    var query = _supabase.from('exercises').select();

    // Search exercises by name.
    if (searchQuery != null && searchQuery.trim().isNotEmpty) {
      query = query.ilike('name', '%${searchQuery.trim()}%');
    }

    // Filter exercises by muscle group.
    if (muscleGroup != null && muscleGroup != 'All') {
      query = query.eq('muscle_group', muscleGroup);
    }

    final response = await query.order('name');

    return response
        .map((exercise) => Exercise.fromMap(exercise))
        .toList();
  }

  Future<List<String>> getMuscleGroups() async {
    final response = await _supabase
        .from('exercises')
        .select('muscle_group')
        .order('muscle_group');

    final groups = response
        .map((exercise) => exercise['muscle_group'] as String)
        .toSet()
        .toList();

    groups.sort();

    return ['All', ...groups];
  }
}
