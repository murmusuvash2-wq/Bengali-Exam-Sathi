-- Bengali Exam Sathi — Supabase PostgreSQL Schema & Row Level Security
-- Target Region: ap-south-1 (Mumbai) for lowest latency in West Bengal

create extension if not exists "pgcrypto";

-- 1. Admin allowlist (controls write access across CMS & AI Studio)
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text unique not null,
  role text not null default 'editor' check (role in ('super_admin', 'editor')),
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
as $$
  select exists (
    select 1 from public.admin_users where user_id = auth.uid()
  );
$$;

-- 2. User profiles
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  phone text,
  target_exam_slug text default 'wbcs-prelims',
  preferred_lang text not null default 'bn' check (preferred_lang in ('bn', 'en', 'both')),
  daily_goal_qs integer not null default 20,
  streak_days integer not null default 0,
  last_active_date date,
  total_xp integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. Official West Bengal Exam Presets
create table if not exists public.exams (
  id uuid primary key default gen_random_uuid(),
  slug text unique not null,
  title_en text not null,
  title_bn text not null,
  conducting_body text not null, -- WBPSC, WBPRB, WBBPE, WBSSC
  total_questions integer not null,
  duration_minutes integer not null,
  positive_marks numeric(5,2) not null default 1.00,
  negative_marks numeric(5,2) not null default 0.33,
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 4. Official Exam Sections (enforces real section weightage in Mock Test Builder)
create table if not exists public.exam_sections (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  slug text not null,
  name_en text not null,
  name_bn text not null,
  required_questions integer not null,
  sort_order integer not null default 0,
  unique (exam_id, slug)
);

-- 5. Genuine Bilingual Question Bank
create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  exam_slug text not null references public.exams(slug) on update cascade,
  section_slug text not null,
  topic text not null,
  question_format text not null default 'mcq'
    check (question_format in ('mcq', 'multi_statement', 'match_list', 'assertion_reason', 'numerical', 'pedagogy')),
  difficulty text not null default 'moderate'
    check (difficulty in ('easy', 'moderate', 'hard')),
  question_bn text not null,
  question_en text not null,
  options_bn jsonb not null, -- array of 4 strings
  options_en jsonb not null, -- array of 4 strings
  correct_index smallint not null check (correct_index between 0 and 3),
  explanation_bn text not null,
  explanation_en text not null,
  source_tag text not null default 'WBPSC Standard',
  pyq_year integer,
  status text not null default 'draft' check (status in ('draft', 'verified', 'published')),
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create index if not exists idx_questions_exam_section on public.questions(exam_slug, section_slug, status);

-- 6. Mock Tests & Previous Year Papers
create table if not exists public.mock_tests (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  title_en text not null,
  title_bn text not null,
  test_type text not null check (test_type in ('full_mock', 'pyp', 'sectional', 'live_sunday', 'daily_quiz')),
  pyq_year integer,
  estimated_cutoff numeric(6,2),
  total_questions integer not null,
  duration_minutes integer not null,
  positive_marks numeric(5,2) not null default 1.00,
  negative_marks numeric(5,2) not null default 0.33,
  is_free boolean not null default true,
  is_published boolean not null default false,
  scheduled_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.mock_test_questions (
  mock_test_id uuid not null references public.mock_tests(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete cascade,
  section_slug text not null,
  question_order integer not null,
  primary key (mock_test_id, question_id)
);

-- 7. Student Test Attempts & Analytics
create table if not exists public.test_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  mock_test_id uuid not null references public.mock_tests(id) on delete cascade,
  answers jsonb not null default '{}'::jsonb, -- { "question_id": selected_index }
  marked_for_review jsonb not null default '[]'::jsonb,
  score numeric(7,2) not null default 0,
  correct_count integer not null default 0,
  wrong_count integer not null default 0,
  skipped_count integer not null default 0,
  accuracy_percent numeric(5,2) not null default 0,
  time_spent_seconds integer not null default 0,
  section_breakdown jsonb not null default '{}'::jsonb,
  status text not null default 'in_progress' check (status in ('in_progress', 'submitted')),
  started_at timestamptz not null default now(),
  submitted_at timestamptz
);

create index if not exists idx_attempts_user on public.test_attempts(user_id, mock_test_id);

-- 8. Daily West Bengal Current Affairs
create table if not exists public.current_affairs (
  id uuid primary key default gen_random_uuid(),
  published_date date not null default current_date,
  category text not null default 'West Bengal',
  title_en text not null,
  title_bn text not null,
  bullets_en jsonb not null,
  bullets_bn jsonb not null,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- 9. Official WB Job Alerts & Exam Calendar
create table if not exists public.wb_exam_alerts (
  id uuid primary key default gen_random_uuid(),
  conducting_body text not null, -- WBPSC, WBPRB, WBBPE, WBSSC
  exam_slug text,
  title text not null,
  status_badge text not null check (status_badge in ('Form Out', 'Admit Card', 'Result', 'Upcoming')),
  summary text not null,
  deadline_date date,
  exam_date date,
  official_url text,
  syllabus_pdf_url text,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- 10. Downloadable Study PDFs
create table if not exists public.study_pdfs (
  id uuid primary key default gen_random_uuid(),
  exam_slug text not null,
  title_en text not null,
  title_bn text not null,
  file_url text not null,
  file_size_label text not null,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- 11. Bookmarks & AI Sathi History
create table if not exists public.bookmarks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  item_type text not null check (item_type in ('question', 'current_affair', 'pdf')),
  item_id uuid not null,
  created_at timestamptz not null default now(),
  unique (user_id, item_type, item_id)
);

create table if not exists public.ai_chat_messages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('user', 'assistant')),
  mode text not null default 'doubt' check (mode in ('doubt', 'photo', 'mains_eval', 'study_plan')),
  content text not null,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- 12. App Releases & OTA Version Config (GitHub APK + Play Store AAB)
create table if not exists public.app_releases (
  id uuid primary key default gen_random_uuid(),
  version_name text not null,
  version_code integer not null,
  channel text not null check (channel in ('github', 'playstore')),
  apk_download_url text,
  release_notes text not null,
  force_update boolean not null default false,
  min_supported_code integer not null default 1,
  published_at timestamptz not null default now()
);

-- ========================
-- ROW LEVEL SECURITY (RLS)
-- ========================
alter table public.admin_users enable row level security;
alter table public.profiles enable row level security;
alter table public.exams enable row level security;
alter table public.exam_sections enable row level security;
alter table public.questions enable row level security;
alter table public.mock_tests enable row level security;
alter table public.mock_test_questions enable row level security;
alter table public.test_attempts enable row level security;
alter table public.current_affairs enable row level security;
alter table public.wb_exam_alerts enable row level security;
alter table public.study_pdfs enable row level security;
alter table public.bookmarks enable row level security;
alter table public.ai_chat_messages enable row level security;
alter table public.app_releases enable row level security;

-- Public/Student read policies
create policy "Anyone reads active exams" on public.exams for select using (is_active = true or public.is_admin());
create policy "Anyone reads exam sections" on public.exam_sections for select using (true);
create policy "Anyone reads published questions" on public.questions for select using (status = 'published' or public.is_admin());
create policy "Anyone reads published mock tests" on public.mock_tests for select using (is_published = true or public.is_admin());
create policy "Anyone reads mock test links" on public.mock_test_questions for select using (true);
create policy "Anyone reads published CA" on public.current_affairs for select using (is_published = true or public.is_admin());
create policy "Anyone reads published alerts" on public.wb_exam_alerts for select using (is_published = true or public.is_admin());
create policy "Anyone reads published PDFs" on public.study_pdfs for select using (is_published = true or public.is_admin());
create policy "Anyone reads app releases" on public.app_releases for select using (true);

-- User-owned policies
create policy "Users manage own profile" on public.profiles for all using (auth.uid() = id) with check (auth.uid() = id);
create policy "Users manage own attempts" on public.test_attempts for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users manage own bookmarks" on public.bookmarks for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "Users manage own AI chats" on public.ai_chat_messages for all using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- Admin write policies
create policy "Admins read admin_users" on public.admin_users for select using (auth.uid() = user_id or public.is_admin());
create policy "Admins write exams" on public.exams for all using (public.is_admin()) with check (public.is_admin());
create policy "Admins write exam_sections" on public.exam_sections for all using (public.is_admin()) with check (public.is_admin());
create policy "Admins write questions" on public.questions for all using (public.is_admin()) with check (public.is_admin());
create policy "Admins write mock_tests" on public.mock_tests for all using (public.is_admin()) with check (public.is_admin());
create policy "Admins write mock_test_questions" on public.mock_test_questions for all using (public.is_admin()) with check (public.is_admin());
create policy "Admins write current_affairs" on public.current_affairs for all using (public.is_admin()) with check (public.is_admin());
create policy "Admins write wb_exam_alerts" on public.wb_exam_alerts for all using (public.is_admin()) with check (public.is_admin());
create policy "Admins write study_pdfs" on public.study_pdfs for all using (public.is_admin()) with check (public.is_admin());
create policy "Admins write app_releases" on public.app_releases for all using (public.is_admin()) with check (public.is_admin());

-- Auto-create profile on user signup
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, phone)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', 'WB Aspirant'),
    new.phone
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();
