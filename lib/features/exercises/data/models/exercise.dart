class Exercise {
  final String id;
  final String name;
  final String muscleGroup;
  final String? equipment;
  final String category;
  final String instructions;

  const Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    this.equipment,
    required this.category,
    required this.instructions,
  });

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as String,
      name: map['name'] as String,
      muscleGroup: map['muscle_group'] as String,
      equipment: map['equipment'] as String?,
      category: map['category'] as String,
      instructions: map['instructions'] as String,
    );
  }
}
