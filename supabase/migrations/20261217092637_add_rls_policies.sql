
-- =========================================
-- FitnessStriker: Row Level Security
-- =========================================

-- 1. Enable RLS on all nine tables
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.foods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.food_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.nutrition_targets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.water_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workouts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workout_exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exercise_sets ENABLE ROW LEVEL SECURITY;


-- 2. Profiles
-- A user can access only their own profile.
CREATE POLICY "Users can manage their own profile"
ON public.profiles
FOR ALL
TO authenticated
USING (id = (SELECT auth.uid()))
WITH CHECK (id = (SELECT auth.uid()));


-- 3. Foods
-- Authenticated users can read the shared food catalog.
-- No write policies: catalog changes are reserved for trusted admin processes.
CREATE POLICY "Authenticated users can view foods"
ON public.foods
FOR SELECT
TO authenticated
USING (true);


-- 4. Food logs
CREATE POLICY "Users can manage their own food logs"
ON public.food_logs
FOR ALL
TO authenticated
USING (profile_id = (SELECT auth.uid()))
WITH CHECK (profile_id = (SELECT auth.uid()));


-- 5. Nutrition targets
CREATE POLICY "Users can manage their own nutrition targets"
ON public.nutrition_targets
FOR ALL
TO authenticated
USING (profile_id = (SELECT auth.uid()))
WITH CHECK (profile_id = (SELECT auth.uid()));


-- 6. Water logs
CREATE POLICY "Users can manage their own water logs"
ON public.water_logs
FOR ALL
TO authenticated
USING (profile_id = (SELECT auth.uid()))
WITH CHECK (profile_id = (SELECT auth.uid()));


-- 7. Workouts
CREATE POLICY "Users can manage their own workouts"
ON public.workouts
FOR ALL
TO authenticated
USING (profile_id = (SELECT auth.uid()))
WITH CHECK (profile_id = (SELECT auth.uid()));


-- 8. Exercises
-- Authenticated users can read the shared exercise catalog.
CREATE POLICY "Authenticated users can view exercises"
ON public.exercises
FOR SELECT
TO authenticated
USING (true);


-- 9. Workout exercises
-- Access is allowed only when the parent workout belongs to the user.
CREATE POLICY "Users can manage exercises in their own workouts"
ON public.workout_exercises
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.workouts
        WHERE workouts.id = workout_exercises.workout_id
          AND workouts.profile_id = (SELECT auth.uid())
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.workouts
        WHERE workouts.id = workout_exercises.workout_id
          AND workouts.profile_id = (SELECT auth.uid())
    )
);


-- 10. Exercise sets
-- Access is allowed only when the parent workout belongs to the user.
CREATE POLICY "Users can manage sets in their own workouts"
ON public.exercise_sets
FOR ALL
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.workout_exercises
        JOIN public.workouts
          ON workouts.id = workout_exercises.workout_id
        WHERE workout_exercises.id = exercise_sets.workout_exercise_id
          AND workouts.profile_id = (SELECT auth.uid())
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1
        FROM public.workout_exercises
        JOIN public.workouts
          ON workouts.id = workout_exercises.workout_id
        WHERE workout_exercises.id = exercise_sets.workout_exercise_id
          AND workouts.profile_id = (SELECT auth.uid())
    )
);
