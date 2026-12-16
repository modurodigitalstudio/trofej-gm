-- Dopuna za anketu i statistiku poseta. Ne menja postojece ekipe/utakmice.
create extension if not exists pgcrypto;

create table if not exists public.tournament_votes (
  id uuid primary key default gen_random_uuid(),
  voter_id uuid not null unique,
  junior_first uuid not null references public.teams(id) on delete cascade,
  junior_second uuid not null references public.teams(id) on delete cascade,
  junior_third uuid not null references public.teams(id) on delete cascade,
  senior_first uuid not null references public.teams(id) on delete cascade,
  senior_second uuid not null references public.teams(id) on delete cascade,
  senior_third uuid not null references public.teams(id) on delete cascade,
  created_at timestamptz not null default now(),
  check(junior_first<>junior_second and junior_first<>junior_third and junior_second<>junior_third),
  check(senior_first<>senior_second and senior_first<>senior_third and senior_second<>senior_third)
);
alter table public.tournament_votes enable row level security;
-- Deliberately no direct insert policy: submissions go through the validation function below.

create or replace function public.submit_tournament_vote(
  p_voter_id uuid, p_junior_first uuid, p_junior_second uuid, p_junior_third uuid,
  p_senior_first uuid, p_senior_second uuid, p_senior_third uuid
) returns void language plpgsql security definer set search_path=public as $$
begin
  if p_junior_first=p_junior_second or p_junior_first=p_junior_third or p_junior_second=p_junior_third
    or p_senior_first=p_senior_second or p_senior_first=p_senior_third or p_senior_second=p_senior_third then
    raise exception 'Izaberite tri razlicite ekipe u svakoj kategoriji.';
  end if;
  if (select count(*) from public.teams where division='junior' and id in (p_junior_first,p_junior_second,p_junior_third))<>3
    or (select count(*) from public.teams where division='senior' and id in (p_senior_first,p_senior_second,p_senior_third))<>3 then
    raise exception 'Izabrane ekipe nisu dostupne u odgovarajucoj kategoriji.';
  end if;
  insert into public.tournament_votes(voter_id,junior_first,junior_second,junior_third,senior_first,senior_second,senior_third)
  values(p_voter_id,p_junior_first,p_junior_second,p_junior_third,p_senior_first,p_senior_second,p_senior_third);
end $$;
grant execute on function public.submit_tournament_vote(uuid,uuid,uuid,uuid,uuid,uuid,uuid) to anon,authenticated;

create or replace function public.get_tournament_vote_results()
returns table(division text, team_id uuid, first_votes bigint, second_votes bigint, third_votes bigint)
language sql security definer set search_path=public as $$
  select 'junior', t.id,
    count(*) filter(where v.junior_first=t.id), count(*) filter(where v.junior_second=t.id), count(*) filter(where v.junior_third=t.id)
  from public.teams t left join public.tournament_votes v on t.id in (v.junior_first,v.junior_second,v.junior_third)
  where t.division='junior' group by t.id
  union all
  select 'senior', t.id,
    count(*) filter(where v.senior_first=t.id), count(*) filter(where v.senior_second=t.id), count(*) filter(where v.senior_third=t.id)
  from public.teams t left join public.tournament_votes v on t.id in (v.senior_first,v.senior_second,v.senior_third)
  where t.division='senior' group by t.id;
$$;
grant execute on function public.get_tournament_vote_results() to anon,authenticated;

create table if not exists public.site_visitors (
  visitor_id uuid primary key,
  last_seen timestamptz not null default now()
);
alter table public.site_visitors enable row level security;

create or replace function public.record_site_visit(p_visitor_id uuid)
returns void language sql security definer set search_path=public as $$
  insert into public.site_visitors(visitor_id,last_seen) values(p_visitor_id,now())
  on conflict(visitor_id) do update set last_seen=excluded.last_seen;
$$;
grant execute on function public.record_site_visit(uuid) to anon,authenticated;

create or replace function public.get_site_visitor_stats()
returns table(currently_online bigint, visits_24h bigint, visits_3h bigint)
language plpgsql security definer set search_path=public as $$
begin
  if not exists(select 1 from public.tournament_admins where user_id=auth.uid()) then
    raise exception 'Nije dozvoljen pristup.' using errcode='42501';
  end if;
  return query select
    count(*) filter(where last_seen>now()-interval '2 minutes'),
    count(*) filter(where last_seen>now()-interval '24 hours'),
    count(*) filter(where last_seen>now()-interval '3 hours')
  from public.site_visitors;
end $$;
grant execute on function public.get_site_visitor_stats() to authenticated;
-- Glasovi se nikad ne citaju direktno; klijenti dobijaju samo zbirnu statistiku preko RPC-a.
revoke all on public.tournament_votes from anon,authenticated;
