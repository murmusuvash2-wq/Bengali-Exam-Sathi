-- Dedicated student question error reporting queue + admin resolution workflow
create table if not exists public.question_reports (
  id uuid primary key default gen_random_uuid(),
  question_id text not null,
  user_id uuid references auth.users(id) on delete set null,
  exam_slug text not null default '',
  section_name text not null default '',
  topic text not null default '',
  reason text not null,
  question_snapshot text not null default '',
  status text not null default 'open' check (status in ('open', 'fixed', 'dismissed')),
  admin_note text not null default '',
  resolved_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  resolved_at timestamptz
);

create index if not exists idx_question_reports_status_created
  on public.question_reports (status, created_at desc);

create index if not exists idx_question_reports_question_id
  on public.question_reports (question_id);

alter table public.question_reports enable row level security;

drop policy if exists "Anyone submits question reports" on public.question_reports;
create policy "Anyone submits question reports"
  on public.question_reports
  for insert
  to anon, authenticated
  with check (user_id is null or auth.uid() = user_id);

drop policy if exists "Users read own question reports" on public.question_reports;
create policy "Users read own question reports"
  on public.question_reports
  for select
  to authenticated
  using (auth.uid() = user_id or public.is_admin());

drop policy if exists "Admins manage question reports" on public.question_reports;
create policy "Admins manage question reports"
  on public.question_reports
  for all
  to authenticated
  using (public.is_admin())
  with check (public.is_admin());
