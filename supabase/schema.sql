-- Run this in Supabase SQL Editor.
create table if not exists public.question_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id text not null,
  selected jsonb not null default '[]'::jsonb,
  status text not null check (status in ('unanswered','correct','wrong','skipped')),
  updated_at timestamptz not null default now(),
  primary key (user_id, question_id)
);
alter table public.question_progress enable row level security;
create policy "Users can read their own progress" on public.question_progress
for select using (auth.uid() = user_id);
create policy "Users can insert their own progress" on public.question_progress
for insert with check (auth.uid() = user_id);
create policy "Users can update their own progress" on public.question_progress
for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
