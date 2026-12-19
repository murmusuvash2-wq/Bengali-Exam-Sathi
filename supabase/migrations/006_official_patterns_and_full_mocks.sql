-- Migration 006: Official WB Exam Marking Schemes (WBP 85M, Food SI -0.33, ANM & GNM 115M Cat-2)

-- 1. Allow 'category_2' (+2 / 0 neg) format for WBJEEB ANM & GNM in questions
alter table public.questions
  drop constraint if exists questions_question_format_check;

alter table public.questions
  add constraint questions_question_format_check
  check (question_format in ('mcq', 'multi_statement', 'match_list', 'assertion_reason', 'numerical', 'pedagogy', 'category_2'));

-- 2. Explicit total_marks column on exams and mock_tests (distinguishes 100Q / 115M ANM-GNM)
alter table public.exams
  add column if not exists total_marks integer;

alter table public.mock_tests
  add column if not exists total_marks integer;

-- 3. Align exams with latest official WBPSC / WBPRB / WBJEEB marking schemes
update public.exams
set total_questions = 200, total_marks = 200, duration_minutes = 150, positive_marks = 1.00, negative_marks = 0.33
where slug = 'wbcs-prelims';

update public.exams
set title_en = 'WBP Constable',
    total_questions = 85,
    total_marks = 85,
    duration_minutes = 60,
    positive_marks = 1.00,
    negative_marks = 0.25
where slug = 'wbp-constable';

update public.exams
set total_questions = 100,
    total_marks = 100,
    duration_minutes = 90,
    positive_marks = 1.00,
    negative_marks = 0.33
where slug = 'wbpsc-food-si';

update public.exams
set total_questions = 150,
    total_marks = 150,
    duration_minutes = 150,
    positive_marks = 1.00,
    negative_marks = 0.00
where slug = 'wb-primary-tet';

update public.exams
set total_questions = 100,
    total_marks = 100,
    duration_minutes = 90,
    positive_marks = 1.00,
    negative_marks = 0.25
where slug = 'wbpsc-clerkship';

update public.exams
set total_questions = 100,
    total_marks = 115,
    duration_minutes = 90,
    positive_marks = 1.00,
    negative_marks = 0.25
where slug = 'anm-gnm';

-- 4. Official WBP Constable 85Q Sections & WBPSC Clerkship Part-I 100Q Sections
delete from public.exam_sections
where exam_id in (select id from public.exams where slug in ('wbp-constable', 'wbpsc-clerkship'));

insert into public.exam_sections (exam_id, slug, name_en, name_bn, required_questions, sort_order)
select e.id, s.slug, s.name_en, s.name_bn, s.req, s.ord
from public.exams e
cross join (values
  ('ga-gk', 'General Awareness & GK', 'সাধারণ জ্ঞান', 25, 1),
  ('elementary-math', 'Elementary Mathematics', 'পাটিগণিত', 25, 2),
  ('reasoning', 'Reasoning & Logical Analysis', 'রিজনিং', 25, 3),
  ('english', 'English Language', 'ইংরেজি', 10, 4)
) as s(slug, name_en, name_bn, req, ord)
where e.slug = 'wbp-constable'
on conflict (exam_id, slug) do update
set name_en = excluded.name_en, name_bn = excluded.name_bn, required_questions = excluded.required_questions, sort_order = excluded.sort_order;

insert into public.exam_sections (exam_id, slug, name_en, name_bn, required_questions, sort_order)
select e.id, s.slug, s.name_en, s.name_bn, s.req, s.ord
from public.exams e
cross join (values
  ('general-studies', 'General Studies', 'সাধারণ জ্ঞান', 40, 1),
  ('english', 'English Language', 'ইংরেজি', 30, 2),
  ('arithmetic', 'Arithmetic', 'পাটিগণিত', 30, 3)
) as s(slug, name_en, name_bn, req, ord)
where e.slug = 'wbpsc-clerkship'
on conflict (exam_id, slug) do update
set name_en = excluded.name_en, name_bn = excluded.name_bn, required_questions = excluded.required_questions, sort_order = excluded.sort_order;

-- 5. Backfill mock_tests total_marks & negative_marks per official exam pattern
update public.mock_tests m
set total_questions = e.total_questions,
    total_marks = e.total_marks,
    duration_minutes = e.duration_minutes,
    negative_marks = e.negative_marks
from public.exams e
where m.exam_id = e.id
  and m.test_type in ('full_mock', 'pyp');

update public.mock_tests
set total_marks = coalesce(total_marks, total_questions)
where total_marks is null;
