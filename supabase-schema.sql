-- Run this script once in Supabase Dashboard > SQL Editor.
-- Each signed-in user can read and modify only their own study state.

create table if not exists public.user_question_state (
  user_id uuid not null references auth.users(id) on delete cascade,
  question_id text not null,
  selected text[] not null default '{}',
  status text not null default 'unanswered'
    check (status in ('unanswered', 'correct', 'wrong', 'skipped')),
  bookmarked boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, question_id)
);

alter table public.user_question_state enable row level security;

drop policy if exists "Users can read their own question state" on public.user_question_state;
create policy "Users can read their own question state"
  on public.user_question_state for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert their own question state" on public.user_question_state;
create policy "Users can insert their own question state"
  on public.user_question_state for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own question state" on public.user_question_state;
create policy "Users can update their own question state"
  on public.user_question_state for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete their own question state" on public.user_question_state;
create policy "Users can delete their own question state"
  on public.user_question_state for delete
  using (auth.uid() = user_id);


-- Username-only account layer.
-- Supabase Auth manages password hashing and sessions. The app maps each
-- username to a private synthetic address; users never enter a real email.
create table if not exists public.studydeck_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  username text not null,
  created_at timestamptz not null default now()
);

create unique index if not exists studydeck_profiles_username_lower_uidx
  on public.studydeck_profiles (lower(username));

alter table public.studydeck_profiles enable row level security;

drop policy if exists "Users can read their own StudyDeck profile" on public.studydeck_profiles;
create policy "Users can read their own StudyDeck profile"
  on public.studydeck_profiles for select
  using (auth.uid() = user_id);

create or replace function public.studydeck_create_profile()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  requested_username text;
begin
  requested_username := lower(coalesce(new.raw_user_meta_data->>'username', ''));
  if requested_username !~ '^[a-z0-9_]{3,20}$' then
    raise exception 'Tên đăng nhập không hợp lệ';
  end if;
  insert into public.studydeck_profiles(user_id, username)
  values (new.id, requested_username);
  return new;
end;
$$;

drop trigger if exists on_studydeck_auth_user_created on auth.users;
create trigger on_studydeck_auth_user_created
  after insert on auth.users
  for each row execute procedure public.studydeck_create_profile();

 
-- Store only the latest completed result for each subject/exam combination.
-- The primary key ensures a new completion replaces the previous result.
create table if not exists public.user_exam_progress (
  user_id uuid not null references auth.users(id) on delete cascade,
  exam_key text not null,
  result jsonb not null default '{}'::jsonb,
  completed_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, exam_key)
);

alter table public.user_exam_progress enable row level security;

drop policy if exists "Users can read their own exam progress" on public.user_exam_progress;
create policy "Users can read their own exam progress"
  on public.user_exam_progress for select
  using (auth.uid() = user_id);

drop policy if exists "Users can insert their own exam progress" on public.user_exam_progress;
create policy "Users can insert their own exam progress"
  on public.user_exam_progress for insert
  with check (auth.uid() = user_id);

drop policy if exists "Users can update their own exam progress" on public.user_exam_progress;
create policy "Users can update their own exam progress"
  on public.user_exam_progress for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- The Data API requires SQL privileges in addition to RLS policies.
-- These grants allow signed-in users to access their own rows; RLS above
-- continues to enforce user_id = auth.uid().
grant usage on schema public to authenticated;
grant select, insert, update, delete on table public.user_question_state to authenticated;
grant select, insert, update, delete on table public.user_exam_progress to authenticated;
