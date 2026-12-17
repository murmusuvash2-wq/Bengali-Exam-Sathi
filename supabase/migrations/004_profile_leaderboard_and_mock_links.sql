-- Migration 004: User District, Weekly Leaderboard RPC & Public Leaderboard Read Support

alter table public.profiles
  add column if not exists district text not null default 'Kolkata';

-- Security-definer RPC returning anonymized All-Bengal Leaderboard (never exposes phone/email)
create or replace function public.get_weekly_leaderboard(p_exam_slug text default null)
returns table (
  user_id uuid,
  display_name text,
  district text,
  target_exam_slug text,
  total_xp integer,
  streak_days integer,
  tests_taken bigint,
  avg_accuracy numeric
)
language sql
stable
security definer
set search_path = public
as $$
  select
    p.id as user_id,
    coalesce(nullif(trim(p.full_name), ''), 'WB Aspirant') as display_name,
    coalesce(nullif(trim(p.district), ''), 'Kolkata') as district,
    coalesce(p.target_exam_slug, 'wbcs-prelims') as target_exam_slug,
    p.total_xp,
    p.streak_days,
    count(t.id) as tests_taken,
    coalesce(round(avg(t.accuracy_percent), 1), 0) as avg_accuracy
  from public.profiles p
  left join public.test_attempts t
    on t.user_id = p.id
   and t.status = 'submitted'
  where (p_exam_slug is null or p_exam_slug = 'all' or p.target_exam_slug = p_exam_slug)
  group by p.id, p.full_name, p.district, p.target_exam_slug, p.total_xp, p.streak_days
  order by p.total_xp desc, avg_accuracy desc
  limit 50;
$$;

grant execute on function public.get_weekly_leaderboard(text) to anon, authenticated;
