-- Run this entire script in Supabase Dashboard > SQL Editor.
-- Personal progress is protected by Row Level Security (RLS).
create extension if not exists pgcrypto;

create table if not exists public.problem_progress (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  problem_slug text not null,
  problem_title text not null,
  problem_number text,
  difficulty text not null default 'Unknown',
  topic_tags text[] not null default '{}',
  status text not null default 'Attempted'
    check (status in ('Attempted','Solved','Needs revision','Mastered')),
  confidence integer not null default 3 check (confidence between 1 and 5),
  time_spent_minutes integer not null default 0 check (time_spent_minutes >= 0),
  attempts integer not null default 1 check (attempts >= 1),
  hints_used integer not null default 0 check (hints_used >= 0),
  complexity_explained boolean not null default false,
  notes text not null default '',
  first_solved_at date,
  revision_stage integer not null default 0 check (revision_stage between 0 and 4),
  next_review_at date,
  review_history jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, problem_slug)
);
create index if not exists problem_progress_user_due_idx
  on public.problem_progress(user_id, next_review_at);
create index if not exists problem_progress_user_topic_idx
  on public.problem_progress using gin(topic_tags);

create table if not exists public.user_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  schedule jsonb not null default
    '{"Monday":"practice","Tuesday":"revision","Wednesday":"practice","Thursday":"revision","Friday":"practice","Saturday":"practice","Sunday":"reflect"}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.problem_progress enable row level security;
alter table public.user_settings enable row level security;

drop policy if exists "Users can read own problem progress" on public.problem_progress;
create policy "Users can read own problem progress" on public.problem_progress
  for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own problem progress" on public.problem_progress;
create policy "Users can insert own problem progress" on public.problem_progress
  for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own problem progress" on public.problem_progress;
create policy "Users can update own problem progress" on public.problem_progress
  for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Users can delete own problem progress" on public.problem_progress;
create policy "Users can delete own problem progress" on public.problem_progress
  for delete to authenticated using (auth.uid() = user_id);

drop policy if exists "Users can read own settings" on public.user_settings;
create policy "Users can read own settings" on public.user_settings
  for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own settings" on public.user_settings;
create policy "Users can insert own settings" on public.user_settings
  for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own settings" on public.user_settings;
create policy "Users can update own settings" on public.user_settings
  for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

grant select, insert, update, delete on public.problem_progress to authenticated;
grant select, insert, update on public.user_settings to authenticated;
