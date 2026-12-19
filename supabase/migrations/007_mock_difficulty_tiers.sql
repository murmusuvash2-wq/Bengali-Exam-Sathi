-- Migration 007: Add Mock Test Difficulty Tiers (easy, moderate, hard)

alter table public.mock_tests
  add column if not exists difficulty text not null default 'moderate'
  check (difficulty in ('easy', 'moderate', 'hard'));

update public.mock_tests
set difficulty = case
  when test_type = 'daily_quiz' then 'easy'
  when test_type = 'full_mock' and title_en like '%Mock 02%' then 'hard'
  else 'moderate'
end;
