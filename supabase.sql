-- Таблица общего прогресса. Вставить в Supabase → SQL Editor → Run.
-- Каждый аккаунт видит и меняет только свою строку (Row Level Security).
create table if not exists public.progress (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  state      jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.progress enable row level security;

-- доступ через API только вошедшим; гостям (anon) — ничего
revoke all on public.progress from anon;
grant select, insert, update on public.progress to authenticated;

create policy "own select" on public.progress
  for select using (auth.uid() = user_id);
create policy "own insert" on public.progress
  for insert with check (auth.uid() = user_id);
create policy "own update" on public.progress
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
