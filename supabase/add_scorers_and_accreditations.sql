-- Bezbedna dopuna postojećeg projekta: dodaje sastav ekipa i evidenciju strelaca.
-- Ne briše niti menja ekipe, utakmice ili podešavanja turnira.
create table if not exists public.players (
 id uuid primary key default gen_random_uuid(),
 division text not null check (division in ('junior','senior')),
 team_id uuid not null references public.teams(id) on delete cascade,
 name text not null,
 shirt_number integer check (shirt_number is null or shirt_number between 0 and 99),
 created_at timestamptz not null default now()
);

create table if not exists public.player_goals (
 id uuid primary key default gen_random_uuid(),
 division text not null check (division in ('junior','senior')),
 match_id uuid not null references public.matches(id) on delete cascade,
 player_id uuid not null references public.players(id) on delete cascade,
 goal_count integer not null default 1 check (goal_count between 1 and 99),
 created_at timestamptz not null default now(),
 unique (match_id, player_id)
);

create index if not exists players_division_team_idx on public.players(division,team_id);
create index if not exists player_goals_division_idx on public.player_goals(division);
create index if not exists player_goals_match_idx on public.player_goals(match_id);

alter table public.players enable row level security;
alter table public.player_goals enable row level security;

drop policy if exists "Public can read players" on public.players;
create policy "Public can read players" on public.players for select to anon,authenticated using (true);
drop policy if exists "Admins manage players" on public.players;
create policy "Admins manage players" on public.players for all to authenticated
 using (exists(select 1 from public.tournament_admins a where a.user_id=(select auth.uid())))
 with check (exists(select 1 from public.tournament_admins a where a.user_id=(select auth.uid())));

drop policy if exists "Public can read player goals" on public.player_goals;
create policy "Public can read player goals" on public.player_goals for select to anon,authenticated using (true);
drop policy if exists "Admins manage player goals" on public.player_goals;
create policy "Admins manage player goals" on public.player_goals for all to authenticated
 using (exists(select 1 from public.tournament_admins a where a.user_id=(select auth.uid())))
 with check (exists(select 1 from public.tournament_admins a where a.user_id=(select auth.uid())));

grant select on public.players,public.player_goals to anon,authenticated;
grant insert,update,delete on public.players,public.player_goals to authenticated;
do $$ begin alter publication supabase_realtime add table public.players; exception when duplicate_object then null; when undefined_object then null; end $$;
do $$ begin alter publication supabase_realtime add table public.player_goals; exception when duplicate_object then null; when undefined_object then null; end $$;
