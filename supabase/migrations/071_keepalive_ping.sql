-- ============================================================
-- Migration 071: Keepalive ping for free-tier projects
-- ============================================================
-- The dev Supabase project pauses after ~7 days without activity. The
-- GitHub keepalive workflow used to read profiles as anon and accept the
-- 42501 permission error as proof of life, but the project still paused
-- days after such pings. Supabase evidently doesn't count a rejected
-- request as activity, so the workflow now calls this RPC, which does a
-- real write and returns 200.
--
-- Exposure: anon can only bump one timestamp in a one-row table. The
-- table itself has no grants for anon/authenticated (068 default revoke)
-- and RLS on, so it is reachable only through this function.

create table if not exists public.keepalive (
  id        int primary key default 1 check (id = 1),
  last_ping timestamptz not null default now()
);

alter table public.keepalive enable row level security;

insert into public.keepalive (id) values (1) on conflict (id) do nothing;

create or replace function public.keepalive_ping()
returns timestamptz
language sql
security definer
set search_path = ''
as $$
  update public.keepalive set last_ping = now() where id = 1
  returning last_ping;
$$;

revoke execute on function public.keepalive_ping() from public;
grant  execute on function public.keepalive_ping() to anon;
