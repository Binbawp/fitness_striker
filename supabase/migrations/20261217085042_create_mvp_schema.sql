-- FitnessStriker MVP schema
-- Generated from the latest FitnessStriker_ERD.drawio.
-- Tables and columns follow the ERD. UUID defaults and indexes are
-- implementation conveniences; no additional business-rule CHECK
-- constraints or Supabase Auth triggers are added here.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 1. User profiles
CREATE TABLE public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email VARCHAR(255) NOT NULL UNIQUE,
    display_name VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL,
    sex VARCHAR(20) NOT NULL,
    height_cm NUMERIC(5,2) NOT NULL,
    weight_kg NUMERIC(5,2) NOT NULL,
    activity_level VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Food catalog
CREATE TABLE public.foods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(200) NOT NULL,
    brand VARCHAR(100),
    serving_size NUMERIC(8,2) NOT NULL,
    serving_unit VARCHAR(20) NOT NULL,
    calories NUMERIC(8,2) NOT NULL,
    protein_g NUMERIC(8,2) NOT NULL,
    carbs_g NUMERIC(8,2) NOT NULL,
    fat_g NUMERIC(8,2) NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Food diary entries
CREATE TABLE public.food_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE CASCADE,
    food_id UUID NOT NULL
        REFERENCES public.foods(id) ON DELETE RESTRICT,
    meal_type VARCHAR(20) NOT NULL,
    servings NUMERIC(6,2) NOT NULL,
    logged_at TIMESTAMPTZ
);

-- 4. Nutrition targets
CREATE TABLE public.nutrition_targets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE CASCADE,
    calories_kcal INTEGER NOT NULL,
    protein_g NUMERIC(6,2) NOT NULL,
    carbs_g NUMERIC(6,2) NOT NULL,
    fat_g NUMERIC(6,2) NOT NULL,
    effective_from DATE,
    effective_to DATE
);

-- 5. Water diary entries
CREATE TABLE public.water_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE CASCADE,
    amount_ml INTEGER NOT NULL,
    logged_at TIMESTAMPTZ
);

-- 6. Workouts
CREATE TABLE public.workouts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    profile_id UUID NOT NULL
        REFERENCES public.profiles(id) ON DELETE CASCADE,
    name VARCHAR(150) NOT NULL,
    started_at TIMESTAMPTZ NOT NULL,
    ended_at TIMESTAMPTZ,
    notes TEXT
);

-- 7. Exercise catalog
CREATE TABLE public.exercises (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(150) NOT NULL,
    muscle_group VARCHAR(50) NOT NULL,
    equipment VARCHAR(50),
    category VARCHAR(30) NOT NULL
);

-- 8. Exercises included in a workout
CREATE TABLE public.workout_exercises (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workout_id UUID NOT NULL
        REFERENCES public.workouts(id) ON DELETE CASCADE,
    exercise_id UUID NOT NULL
        REFERENCES public.exercises(id) ON DELETE RESTRICT,
    position INTEGER NOT NULL,
    notes TEXT
);

-- 9. Sets performed for a workout exercise
CREATE TABLE public.exercise_sets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workout_exercise_id UUID NOT NULL
        REFERENCES public.workout_exercises(id) ON DELETE CASCADE,
    set_number INTEGER NOT NULL,
    reps INTEGER NOT NULL,
    weight_kg NUMERIC(6,2) NOT NULL,
    duration_sec INTEGER,
    is_warmup BOOLEAN NOT NULL
);

-- Index foreign-key columns to support joins and user-scoped queries.
CREATE INDEX idx_food_logs_profile_id ON public.food_logs(profile_id);
CREATE INDEX idx_food_logs_food_id ON public.food_logs(food_id);
CREATE INDEX idx_nutrition_targets_profile_id ON public.nutrition_targets(profile_id);
CREATE INDEX idx_water_logs_profile_id ON public.water_logs(profile_id);
CREATE INDEX idx_workouts_profile_id ON public.workouts(profile_id);
CREATE INDEX idx_workout_exercises_workout_id ON public.workout_exercises(workout_id);
CREATE INDEX idx_workout_exercises_exercise_id ON public.workout_exercises(exercise_id);
CREATE INDEX idx_exercise_sets_workout_exercise_id
    ON public.exercise_sets(workout_exercise_id);
