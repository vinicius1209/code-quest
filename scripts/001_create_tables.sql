-- Create users table (extends auth.users)
create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  xp integer default 0,
  level integer default 1,
  created_at timestamp with time zone default now()
);

-- Create modules table
create table if not exists public.modules (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text not null,
  difficulty_level integer not null,
  xp_reward integer not null,
  code_template text not null,
  expected_output text not null,
  order_index integer not null,
  created_at timestamp with time zone default now()
);

-- Create achievements table
create table if not exists public.achievements (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text not null,
  icon text not null,
  xp_required integer not null,
  created_at timestamp with time zone default now()
);

-- Create user_progress table
create table if not exists public.user_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.users(id) on delete cascade,
  module_id uuid references public.modules(id) on delete cascade,
  completed boolean default false,
  last_submission text,
  completed_at timestamp with time zone,
  created_at timestamp with time zone default now(),
  unique(user_id, module_id)
);

-- Create user_achievements table
create table if not exists public.user_achievements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.users(id) on delete cascade,
  achievement_id uuid references public.achievements(id) on delete cascade,
  unlocked_at timestamp with time zone default now(),
  unique(user_id, achievement_id)
);

-- Enable Row Level Security
alter table public.users enable row level security;
alter table public.modules enable row level security;
alter table public.achievements enable row level security;
alter table public.user_progress enable row level security;
alter table public.user_achievements enable row level security;

-- RLS Policies for users table
create policy "Users can view their own data"
  on public.users for select
  using (auth.uid() = id);

create policy "Users can update their own data"
  on public.users for update
  using (auth.uid() = id);

-- RLS Policies for modules table (public read)
create policy "Anyone can view modules"
  on public.modules for select
  to authenticated
  using (true);

-- RLS Policies for achievements table (public read)
create policy "Anyone can view achievements"
  on public.achievements for select
  to authenticated
  using (true);

-- RLS Policies for user_progress table
create policy "Users can view their own progress"
  on public.user_progress for select
  using (auth.uid() = user_id);

create policy "Users can insert their own progress"
  on public.user_progress for insert
  with check (auth.uid() = user_id);

create policy "Users can update their own progress"
  on public.user_progress for update
  using (auth.uid() = user_id);

-- RLS Policies for user_achievements table
create policy "Users can view their own achievements"
  on public.user_achievements for select
  using (auth.uid() = user_id);

create policy "Users can insert their own achievements"
  on public.user_achievements for insert
  with check (auth.uid() = user_id);
