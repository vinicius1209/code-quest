-- Create module_exercises table
create table if not exists public.module_exercises (
  id uuid primary key default gen_random_uuid(),
  module_id uuid references public.modules(id) on delete cascade,
  title text not null,
  description text not null,
  difficulty_level integer not null, -- 1, 2, or 3 (within the module)
  xp_reward integer not null,
  code_template text not null,
  expected_output text not null,
  order_index integer not null, -- Order within the module
  hints jsonb, -- Optional hints: ["Hint 1", "Hint 2"]
  created_at timestamp with time zone default now()
);

-- Create user_exercise_progress table
create table if not exists public.user_exercise_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.users(id) on delete cascade,
  exercise_id uuid references public.module_exercises(id) on delete cascade,
  completed boolean default false,
  attempts integer default 0,
  last_submission text,
  completed_at timestamp with time zone,
  created_at timestamp with time zone default now(),
  unique(user_id, exercise_id)
);

-- Enable Row Level Security
alter table public.module_exercises enable row level security;
alter table public.user_exercise_progress enable row level security;

-- RLS Policies for module_exercises (public read)
create policy "Anyone can view module exercises"
  on public.module_exercises for select
  to authenticated
  using (true);

-- RLS Policies for user_exercise_progress
create policy "Users can view their own exercise progress"
  on public.user_exercise_progress for select
  using (auth.uid() = user_id);

create policy "Users can insert their own exercise progress"
  on public.user_exercise_progress for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own exercise progress"
  on public.user_exercise_progress for update
  using (auth.uid() = user_id);

-- Add index for better query performance
create index if not exists idx_module_exercises_module_id on public.module_exercises(module_id);
create index if not exists idx_module_exercises_order on public.module_exercises(module_id, order_index);
create index if not exists idx_user_exercise_progress_user_id on public.user_exercise_progress(user_id);
create index if not exists idx_user_exercise_progress_exercise_id on public.user_exercise_progress(exercise_id);
