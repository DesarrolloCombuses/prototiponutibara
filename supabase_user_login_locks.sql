-- Ejecutar en Supabase SQL Editor
-- Controla una sola sesion activa por usuario en COMBUSES

create table if not exists public.user_login_locks (
  user_id uuid primary key references auth.users(id) on delete cascade,
  session_token text not null,
  active boolean not null default true,
  last_seen_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_user_login_locks_active_last_seen
on public.user_login_locks (active, last_seen_at desc);

create or replace function public.set_user_login_locks_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_user_login_locks_updated_at on public.user_login_locks;
create trigger trg_user_login_locks_updated_at
before update on public.user_login_locks
for each row execute function public.set_user_login_locks_updated_at();

alter table public.user_login_locks enable row level security;

drop policy if exists user_login_locks_select_own on public.user_login_locks;
create policy user_login_locks_select_own
on public.user_login_locks
for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists user_login_locks_upsert_own on public.user_login_locks;
create policy user_login_locks_upsert_own
on public.user_login_locks
for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists user_login_locks_update_own on public.user_login_locks;
create policy user_login_locks_update_own
on public.user_login_locks
for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);