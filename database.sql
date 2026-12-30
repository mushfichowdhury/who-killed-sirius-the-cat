-- The database behind "Faster than 84% of players" and the chart of cat titles (on Supabase).
-- Already applied. Kept here so it can be rebuilt.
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

-- Saves a first result (later ones for the same case are ignored) and says how its time compares.
-- secs already includes 30 seconds for each wrong accusation.
-- cats: how many players got each title, fastest first, then Alley cat (two or more wrong accusations).
--       The steps must match TITLES in index.html.
-- bins: how many players finished in each half minute. The page no longer uses it.
-- accused: how many players accused each suspect first.
create function public.submit_result(p_case text, p_player uuid, p_lives int, p_secs int, p_wrong int, p_accused int default null)
returns json language plpgsql security definer set search_path = '' as $$
declare me public.results; n int; faster int; slower int; mid int; b json; a json; t json;
begin
  insert into public.results (case_key, player, lives, secs, wrong, accused)
  values (p_case, p_player, p_lives, least(p_secs, 86400), least(p_wrong, 99), p_accused)
  on conflict (case_key, player) do nothing;
  select * into me from public.results where case_key = p_case and player = p_player;
  select count(*), count(*) filter (where secs < me.secs), count(*) filter (where secs > me.secs),
         percentile_disc(0.5) within group (order by secs)
    into n, faster, slower, mid from public.results where case_key = p_case;
  select json_agg(c order by i) into b from (
    select i, (select count(*) from public.results r where r.case_key = p_case and least(r.secs / 30, 9) = i) as c
    from generate_series(0, 9) i) x;
  select json_agg(c order by i) into a from (
    select i, (select count(*) from public.results r where r.case_key = p_case and r.accused = i) as c
    from generate_series(0, 3) i) y;
  select json_agg(c order by i) into t from (
    select i, (select count(*) from public.results r where r.case_key = p_case
      and case when r.wrong > 1 then 6 else width_bucket(r.secs, array[30, 60, 120, 210, 360]) end = i) as c
    from generate_series(0, 6) i) z;
  return json_build_object('players', n, 'rank', faster + 1, 'beat', case when n > 1 then floor(100.0 * slower / (n - 1)) end,
                           'secs', me.secs, 'mid', mid, 'bins', b, 'accused', a, 'cats', t);
end $$;
revoke all on function public.submit_result(text, uuid, int, int, int, int) from public;
grant execute on function public.submit_result(text, uuid, int, int, int, int) to anon, authenticated;

-- How each case is going, for checking how well it was written. Only visible in the Supabase dashboard, never to the game.
-- Regulars have solved at least one case before. Verdicts use regulars only, because a first-timer is also learning the game.
create schema reports;
revoke all on schema reports from public, anon, authenticated;
create view reports.cases with (security_invoker = true) as
with solves as (
  select case_key, secs, wrong, accused,
         row_number() over (partition by player order by created_at, case_key) > 1 as regular,
         case when wrong > 1 then 6 else width_bucket(secs, array[30, 60, 120, 210, 360]) end as cat
  from public.results
), usual as (
  select percentile_disc(0.5) within group (order by secs) as secs from solves where regular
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
       case when regulars < 20 then 'Too few regulars to say'
            when first_try < 70 or lost > 15 then 'Check the clues: many wrong accusations'
            when mid > usual.secs * 1.5 then 'Slow: maybe a clue is unclear'
            when mid < usual.secs * 0.6 then 'Quick: maybe the answer is too obvious'
            else 'Good' end as verdict,
       players, regulars,
       to_char(make_interval(secs => mid_all), 'FMHH24:MI:SS') as typical_time_everyone,
       to_char(make_interval(secs => mid), 'FMHH24:MI:SS') as typical_time_regulars,
       round(first_try) as regulars_right_first_try_pct,
       accused as first_accusations,
       round(c0) as cat_burglar_pct, round(c1) as top_cat_pct, round(c2) as curious_cat_pct, round(c3) as cool_cat_pct,
       round(c4) as cat_nap_pct, round(c5) as house_cat_pct, round(c6) as alley_cat_pct
from per_case cross join usual
order by 1;
comment on view reports.cases is 'How each case is going, for checking how well it was written. Regulars have solved at least one case before. first_accusations follows the suspect order in cases.js.';
revoke all on reports.cases from public, anon, authenticated;
