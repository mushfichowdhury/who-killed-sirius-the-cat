-- The database behind "Faster than 84% of players" and the chart of cat titles (on Supabase).
-- Also keeps upcoming cases private, blocks fake scores and takes backups.
-- Already applied. Kept here so it can be rebuilt. The cases themselves are only in the database and its backups.
create table public.results (
  case_key text not null check (case_key ~ '^[a-z0-9-]{1,20}$'),
  player uuid not null,
  lives smallint not null check (lives between 1 and 9),
  secs integer not null check (secs between 0 and 86400),
  wrong smallint not null check (wrong between 0 and 99),
  accused smallint check (accused between 0 and 9), -- which suspect they accused first; 0 is the first on the case list
  created_at timestamptz not null default now(),
  primary key (case_key, player)
);
comment on table public.results is 'One row per player per case: their first result. Players are random ids made by the browser. No direct access; the game goes through submit_result.';
create index results_time on public.results (case_key, secs);
alter table public.results enable row level security;
revoke all on public.results from public, anon, authenticated;

-- Everything the public should never reach lives in this schema: upcoming cases, the speed limit and backups.
create schema private;
revoke all on schema private from public, anon, authenticated;

-- Every daily case, in order. data is written the same way as a case in cases.js, as JSON.
create table private.cases (
  n int primary key check (n > 0),
  data jsonb not null check (data ?& array['w','t','p','sol','kill','mix','c'])
);
-- How many scores each network has sent. who is a scrambled address: the scrambling key changes daily and both are deleted each night.
create table private.salts (day date primary key, salt text not null default gen_random_uuid()::text);
create table private.traffic (who text not null, hour timestamptz not null, saves int not null default 0, calls int not null default 0, primary key (who, hour));
create table private.backups (taken_at timestamptz primary key default now(), results jsonb not null, cases jsonb not null, starts jsonb not null default '[]');
-- Who started each case, to see how many give up. Random IDs only.
create table private.starts (case_key text not null, player uuid not null, started_at timestamptz not null default now(), primary key (case_key, player));
alter table private.cases enable row level security;
alter table private.salts enable row level security;
alter table private.traffic enable row level security;
alter table private.backups enable row level security;
alter table private.starts enable row level security;

-- How many cases are out: a new one each time a day starts in the earliest time zone (UTC+14).
create function private.out_so_far() returns int language sql stable set search_path = '' as
$$ select (now() at time zone 'UTC' + interval '14 hours')::date - date '2026-12-23' + 1 $$;

-- The cases that are out, from p_from on. The daily site build uses it, and so does a page that is older than today's case.
create function public.released_cases(p_from int default 1) returns json language sql stable security definer set search_path = '' as
$$ select coalesce(json_agg(data order by n), '[]'::json) from private.cases where n >= p_from and n <= private.out_so_far() $$;
revoke all on function public.released_cases(int) from public;
grant execute on function public.released_cases(int) to anon, authenticated;

-- The speed limit, per network: 60 new scores an hour, 200 a day, and 600 requests an hour.
create function private.count_visit(p_new boolean) returns void language plpgsql set search_path = '' as $$
declare ip inet; today date := (now() at time zone 'UTC')::date; s text; id text; h int; d int; c int;
begin
  begin ip := (current_setting('request.headers', true)::json ->> 'cf-connecting-ip')::inet;
  exception when others then ip := null; end;
  if ip is null then return; end if;
  insert into private.salts (day) values (today) on conflict do nothing;
  select salt into s from private.salts where day = today;
  id := encode(sha256(convert_to(s || host(network(set_masklen(ip, case family(ip) when 6 then 64 else 32 end))), 'UTF8')), 'hex');
  insert into private.traffic as t (who, hour, saves, calls) values (id, date_trunc('hour', now()), p_new::int, 1)
    on conflict (who, hour) do update set saves = t.saves + excluded.saves, calls = t.calls + 1
    returning t.saves, t.calls into h, c;
  select sum(saves) into d from private.traffic where who = id;
  if c > 600 or (p_new and (h > 60 or d > 200)) then
    raise exception 'Too many scores from here. Try again later.' using errcode = 'PT429';
  end if;
end $$;

-- Saves a first result (later ones for the same case are ignored) and says how its time compares.
-- A new result must be for a case that is out, take at least 5 seconds plus 30 for each wrong accusation,
-- and have accused the real killer first if it says there were no wrong accusations.
-- secs already includes 30 seconds for each wrong accusation.
-- cats: how many players got each title, fastest first, then Alley cat (two or more wrong accusations).
--       The steps must match TITLES in index.html.
-- bins: how many players finished in each half minute. The page no longer uses it.
-- accused: how many players accused each suspect first.
create function public.submit_result(p_case text, p_player uuid, p_lives int, p_secs int, p_wrong int, p_accused int default null)
returns json language plpgsql security definer set search_path = '' as $$
declare me public.results; n int; faster int; slower int; mid int; b json; a json; t json; c jsonb; fresh boolean;
begin
  select not exists (select from public.results where case_key = p_case and player = p_player) into fresh;
  perform private.count_visit(fresh);
  if fresh then
    if p_case ~ '^case-[1-9][0-9]{0,4}$' then
      select data into c from private.cases k where k.n = substr(p_case, 6)::int and k.n <= private.out_so_far();
    end if;
    if c is null or p_secs is null or p_wrong is null or p_wrong < 0 or p_secs < 5 + 30 * p_wrong
       or p_accused >= jsonb_array_length(c -> 'w') or (p_wrong = 0 and p_accused <> (c ->> 'kill')::int) then
      raise exception 'That result can''t be right.' using errcode = 'PT400';
    end if;
  end if;
  insert into public.results (case_key, player, lives, secs, wrong, accused)
  values (p_case, p_player, p_lives, least(p_secs, 86400), least(p_wrong, 99), p_accused)
  on conflict (case_key, player) do nothing;
  select * into me from public.results where case_key = p_case and player = p_player;
  select count(*), count(*) filter (where secs < me.secs), count(*) filter (where secs > me.secs),
         percentile_disc(0.5) within group (order by secs)
    into n, faster, slower, mid from public.results where case_key = p_case;
  select json_agg(x.c order by i) into b from (
    select i, (select count(*) from public.results r where r.case_key = p_case and least(r.secs / 30, 9) = i) as c
    from generate_series(0, 9) i) x;
  select json_agg(y.c order by i) into a from (
    select i, (select count(*) from public.results r where r.case_key = p_case and r.accused = i) as c
    from generate_series(0, 3) i) y;
  select json_agg(z.c order by i) into t from (
    select i, (select count(*) from public.results r where r.case_key = p_case
      and case when r.wrong > 1 then 6 else width_bucket(r.secs, array[30, 60, 120, 210, 360]) end = i) as c
    from generate_series(0, 6) i) z;
  return json_build_object('players', n, 'rank', faster + 1, 'beat', case when n > 1 then floor(100.0 * slower / (n - 1)) end,
                           'secs', me.secs, 'mid', mid, 'bins', b, 'accused', a, 'cats', t);
end $$;
revoke all on function public.submit_result(text, uuid, int, int, int, int) from public;
grant execute on function public.submit_result(text, uuid, int, int, int, int) to anon, authenticated;

-- Called when someone presses Start on a daily case they haven't solved.
create function public.start_case(p_case text, p_player uuid) returns void language plpgsql security definer set search_path = '' as $$
begin
  perform private.count_visit(false);
  if p_player is null or p_case is null or p_case !~ '^case-[1-9][0-9]{0,4}$'
     or not exists (select from private.cases k where k.n = substr(p_case, 6)::int and k.n <= private.out_so_far()) then
    raise exception 'No such case.' using errcode = 'PT400';
  end if;
  insert into private.starts (case_key, player)
  select p_case, p_player where not exists (select from public.results where case_key = p_case and player = p_player)
  on conflict do nothing;
end $$;
revoke all on function public.start_case(text, uuid) from public;
grant execute on function public.start_case(text, uuid) to anon, authenticated;

-- Weekly backup of the scores and every case. Keeps the last eight.
create function private.take_backup() returns void language sql set search_path = '' as $$
  insert into private.backups (results, cases, starts) values (
    coalesce((select jsonb_agg(to_jsonb(r) order by r.created_at) from public.results r), '[]'),
    coalesce((select jsonb_agg(to_jsonb(k) order by k.n) from private.cases k), '[]'),
    coalesce((select jsonb_agg(to_jsonb(s) order by s.started_at) from private.starts s), '[]'));
  delete from private.backups where taken_at not in (select taken_at from private.backups order by taken_at desc limit 8);
$$;
create extension if not exists pg_cron;
select cron.schedule('weekly-backup', '20 9 * * 1', 'select private.take_backup()');
select cron.schedule('forget-networks', '10 0 * * *', $$
  delete from private.traffic where hour < date_trunc('day', now(), 'UTC');
  delete from private.salts where day < (now() at time zone 'UTC')::date $$);
revoke all on all tables in schema private from public, anon, authenticated;
revoke all on all functions in schema private from public, anon, authenticated;

-- How each case is going, for checking how well it was written. Only visible in the Supabase dashboard, never to the game.
-- Regulars have solved at least one case before. Verdicts use regulars only, because a first-timer is also learning the game.
create schema reports;
revoke all on schema reports from public, anon, authenticated;
create view reports.cases with (security_invoker = true) as
with solves as (
  select case_key, secs, wrong, accused, substring(case_key from '[0-9]+$')::int as n,
         row_number() over (partition by player order by created_at, case_key) > 1 as regular,
         case when wrong > 1 then 6 else width_bucket(secs, array[30, 60, 120, 210, 360]) end as cat
  from public.results
), usual as (
  -- cases got harder from case 12 on, so compare with those once there are any
  select coalesce(percentile_disc(0.5) within group (order by secs) filter (where n >= 12),
                  percentile_disc(0.5) within group (order by secs)) as secs from solves where regular
), begun as (
  select s.case_key, count(*) as started, count(r.player) as finished
  from private.starts s left join public.results r using (case_key, player)
  where r.player is not null or s.started_at < now() - interval '1 hour' group by 1
), per_case as (
  select case_key, count(*) as players, count(*) filter (where regular) as regulars,
         percentile_disc(0.5) within group (order by secs) as mid_all,
         percentile_disc(0.5) within group (order by secs) filter (where regular) as mid,
         100.0 * avg((wrong = 0)::int) filter (where regular) as first_try,
         100.0 * avg((wrong > 1)::int) filter (where regular) as lost,
         100.0 * avg((cat = 0)::int) as c0, 100.0 * avg((cat = 1)::int) as c1, 100.0 * avg((cat = 2)::int) as c2,
         100.0 * avg((cat = 3)::int) as c3, 100.0 * avg((cat = 4)::int) as c4, 100.0 * avg((cat = 5)::int) as c5,
         100.0 * avg((cat = 6)::int) as c6,
         concat_ws(' / ', count(*) filter (where accused = 0), count(*) filter (where accused = 1), count(*) filter (where accused = 2)) as accused
  from solves group by case_key
)
select substring(case_key from '[0-9]+$')::int as "case",
       case when started >= 20 and 100.0 * finished / started < 70 then 'Many gave up: too hard or confusing'
            when coalesce(regulars, 0) < 20 then 'Too few regulars to say'
            when first_try < 70 or lost > 15 then 'Check the clues: many wrong accusations'
            when mid > usual.secs * 1.5 then 'Slow: maybe a clue is unclear'
            when mid < usual.secs * 0.6 then 'Quick: maybe the answer is too obvious'
            else 'Good' end as verdict,
       coalesce(players, 0) as players, coalesce(regulars, 0) as regulars,
       started, started - finished as gave_up, round(100.0 * finished / started) as finished_pct,
       to_char(make_interval(secs => mid_all), 'FMHH24:MI:SS') as typical_time_everyone,
       to_char(make_interval(secs => mid), 'FMHH24:MI:SS') as typical_time_regulars,
       round(first_try) as regulars_right_first_try_pct,
       accused as first_accusations,
       round(c0) as cat_burglar_pct, round(c1) as top_cat_pct, round(c2) as curious_cat_pct, round(c3) as cool_cat_pct,
       round(c4) as cat_nap_pct, round(c5) as house_cat_pct, round(c6) as alley_cat_pct
from per_case full join begun using (case_key) cross join usual
order by 1;
comment on view reports.cases is 'How each case is going. Regulars have solved at least one case before. started and gave_up count from January 1, 2027, after an hour without finishing. first_accusations follows the suspect order in the case.';
revoke all on reports.cases from public, anon, authenticated;
