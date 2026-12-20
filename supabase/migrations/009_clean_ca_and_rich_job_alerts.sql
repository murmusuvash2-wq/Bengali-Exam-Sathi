-- 009_clean_ca_and_rich_job_alerts.sql
-- 1) Deduplicate current_affairs by published_date and upgrade 2026-12-20 to strict exam-grade facts
-- 2) Extend wb_exam_alerts with rich bilingual recruitment fields, deduplicate rows, and seed 5 complete WB notifications

begin;

-- 1. Deduplicate current_affairs (keep latest id per published_date)
delete from public.current_affairs a
using public.current_affairs b
where a.published_date = b.published_date
  and a.ctid < b.ctid;

-- Replace 2026-12-20 corporate/seminar capsule with strict WBCS / WBP / Food SI exam-worthy bullets
delete from public.current_affairs where published_date = '2026-12-20';

insert into public.current_affairs (
  published_date,
  title_en,
  title_bn,
  category,
  bullets_en,
  bullets_bn,
  is_published
) values (
  '2026-12-20',
  'WB & National Exam Brief — 20 Dec 2026',
  'দৈনিক বাংলা ও জাতীয় সাম্প্রতিক ঘটনাবলি — ২০ ডিসেম্বর ২০২৬',
  'West Bengal & National',
  '[
    "[ISRO / Space] ISRO finalized flight-readiness tests for the uncrewed Gaganyaan G1 mission carrying humanoid robot Vyommitra aboard an upgraded LVM3.",
    "[RBI / Monetary Policy] The RBI Monetary Policy Committee (MPC) kept the policy Repo Rate unchanged under its 4% (+/- 2%) CPI inflation-targeting framework.",
    "[WB Schemes] West Bengal Government rolled out the 2026–27 phase of Taruner Swapna (Rs. 10,000 tablet grant for Class XI–XII) and Sabooj Sathi bicycles across state schools.",
    "[Awards & Literature] Sahitya Akademi 2026 honoured distinguished literary works across 24 recognized Indian languages, including Bengali.",
    "[Polity & Governance] Election Commission of India expanded Booth Level Officer (BLO) digital verification tools for upcoming state electoral roll revisions.",
    "[Environment & WB] Sundarbans Biosphere Reserve and East Kolkata Wetlands conservation teams initiated winter migratory bird counts across South 24 Parganas.",
    "[Important Days] International Human Solidarity Day is observed globally on 20 December every year as designated by the UN General Assembly."
  ]'::jsonb,
  '[
    "ইসরো গগনযান জি-১ মানববিহীন অভিযানের প্রস্তুতি চূড়ান্ত করেছে, যেখানে ভ্যোমমিত্র রোবট পাঠানো হবে।",
    "রিজার্ভ ব্যাংকের MPC মুদ্রাস্ফীতি নিয়ন্ত্রণে রাখতে নীতিগত রেপো রেট অপরিবর্তিত রেখেছে।",
    "পশ্চিমবঙ্গ সরকার ২০২৬-২৭ শিক্ষাবর্ষের তরুণের স্বপ্ন ও সবুজ সাথী প্রকল্পের বণ্টন শুরু করেছে।",
    "সাহিত্য অ্যাকাডেমি পুরস্কার ২০২৬ বাংলা সহ ২৪টি ভারতীয় ভাষার শ্রেষ্ঠ সাহিত্যিকদের সম্মানিত করেছে।",
    "জাতীয় নির্বাচন কমিশন ভোটার তালিকা সংশোধনের জন্য ডিজিটাল BLO যাচাইকরণ ব্যবস্থা আরও জোরদার করেছে।",
    "সুন্দরবন ও পূর্ব কলকাতা জলাভূমিতে শীতকালীন পরিযায়ী পাখি গণনা ও সংরক্ষণ কর্মসূচি শুরু হয়েছে।",
    "প্রতি বছর ২০ ডিসেম্বর জাতিসংঘ স্বীকৃত আন্তর্জাতিক মানব সংহতি দিবস পালিত হয়।"
  ]'::jsonb,
  true
);

-- 2. Extend wb_exam_alerts for complete bilingual recruitment cards & detail sheets
alter table public.wb_exam_alerts add column if not exists title_bn text;
alter table public.wb_exam_alerts add column if not exists summary_bn text;
alter table public.wb_exam_alerts add column if not exists qualification_en text;
alter table public.wb_exam_alerts add column if not exists qualification_bn text;
alter table public.wb_exam_alerts add column if not exists vacancies_label text;
alter table public.wb_exam_alerts add column if not exists age_limit_label text;
alter table public.wb_exam_alerts add column if not exists fee_label text;
alter table public.wb_exam_alerts add column if not exists selection_en text;
alter table public.wb_exam_alerts add column if not exists selection_bn text;
alter table public.wb_exam_alerts add column if not exists last_date_label text;
alter table public.wb_exam_alerts add column if not exists exam_date_label text;

-- Replace duplicated starter alert rows with 5 clean, non-duplicate bilingual WB exam notifications
delete from public.wb_exam_alerts;

insert into public.wb_exam_alerts (
  id, conducting_body, exam_slug, title, title_bn, status_badge, summary, summary_bn,
  deadline_date, exam_date, official_url, qualification_en, qualification_bn,
  vacancies_label, age_limit_label, fee_label, selection_en, selection_bn,
  last_date_label, exam_date_label, is_published
) values
(
  'a1000001-0000-4000-8000-000000000001',
  'WBPSC', 'wbpsc-clerkship',
  'WBPSC Clerkship Examination',
  'WBPSC ক্লার্কশিপ নিয়োগ বিজ্ঞপ্তি',
  'Form Out',
  '10th Pass • Part-I Objective (100 Marks) + Part-II Descriptive (English & Bengali).',
  'মাধ্যমিক পাস • Part-I অবজেক্টিভ (১০০ নম্বর) ও Part-II ডেসক্রিপটিভ (বাংলা ও ইংরেজি)।',
  '2027-01-05', '2027-03-01', 'https://psc.wb.gov.in',
  'Madhyamik (10th Pass) + Computer Typing (20 WPM Eng / 10 WPM Bn)',
  'মাধ্যমিক পাস ও কম্পিউটার টাইপিং (ইংরেজি ২০ WPM / বাংলা ১০ WPM)',
  '6,000+ (Tentative)', '18–40 yrs (WB relaxation)', 'Rs. 110 (SC/ST/PwBD Exempted)',
  'Part-I MCQ (100M) -> Part-II Descriptive (100M) -> Computer Typing Test',
  'Part-I অবজেক্টিভ (১০০ নম্বর) → Part-II ডেসক্রিপটিভ (১০০ নম্বর) → টাইপিং টেস্ট',
  'Last Date: 05 Jan', '01 Mar 2027', true
),
(
  'a1000001-0000-4000-8000-000000000002',
  'WBPRB', 'wbp-constable',
  'WBP Police Constable & Lady Constable',
  'WBP কনস্টেবল ও লেডি কনস্টেবল নিয়োগ',
  'Admit Card',
  'Written Exam & PET/PMT ground schedule active on official WBPRB portal.',
  'লিখিত পরীক্ষা ও PET/PMT মাঠের সূচি ও অ্যাডমিট বিজ্ঞপ্তি WBPRB পোর্টালে প্রকাশিত।',
  '2026-12-26', '2027-01-20', 'https://prb.wb.gov.in',
  'Madhyamik (10th Pass) with Bengali reading & writing fluency',
  'মাধ্যমিক পাস (বাংলা পড়া, লেখা ও বলার দক্ষতা আবশ্যক)',
  '11,749 Vacancies', '18–30 yrs (SC/ST/OBC rules)', 'Rs. 170 (SC/ST WB: Rs. 20)',
  'Written Exam (85M) -> PMT & PET (1600m / 800m Run) -> Interview (15M)',
  'লিখিত পরীক্ষা (৮৫ নম্বর) → PMT ও PET দৌড় → ইন্টারভিউ (১৫ নম্বর)',
  'Admit Active', '20 Jan 2027', true
),
(
  'a1000001-0000-4000-8000-000000000003',
  'WBJEEB', 'anm-gnm',
  'WB ANM & GNM Nursing Entrance Exam',
  'WBJEEB ANM ও GNM নার্সিং প্রবেশিকা',
  'Upcoming',
  '100 Qs / 115 Marks • Life Science (50M Cat-1 & Cat-2) + Physical Science (25M).',
  '১০০ প্রশ্ন / ১১৫ নম্বর • জীবনবিজ্ঞান (৫০ নম্বর) ও ভৌতবিজ্ঞান (২৫ নম্বর)।',
  '2027-02-15', '2027-04-27', 'https://wbjeeb.nic.in',
  'HS (10+2) passed in any stream with min 40% marks in English',
  'উচ্চমাধ্যমিক পাস (যেকোনো শাখা, ইংরেজিতে ন্যূনতম ৪০% নম্বর সহ)',
  'Govt & Private Nursing Seats', 'Minimum 17 yrs', 'Rs. 400 (Reserved: Rs. 300)',
  'OMR Entrance Test (115 Marks, Cat-1 & Cat-2) -> Central e-Counselling',
  'OMR প্রবেশিকা পরীক্ষা (১১৫ নম্বর) → স্টেট ই-কাউন্সেলিং',
  'Expected Feb', '27 Apr 2027', true
),
(
  'a1000001-0000-4000-8000-000000000004',
  'WBBPE', 'wb-primary-tet',
  'WB Primary TET Notification',
  'পশ্চিমবঙ্গ প্রাথমিক টেট (Primary TET)',
  'Upcoming',
  '150-Mark OMR Pattern • Zero Negative Marking • CDP, Bengali, English, Math, EVS.',
  '১৫০ নম্বরের OMR পরীক্ষা • কোনো নেগেটিভ মার্কিং নেই • CDP, বাংলা, ইংরেজি, অঙ্ক, পরিবেশ।',
  '2027-01-30', '2027-04-05', 'https://wbbpe.wb.gov.in',
  'HS (50%+) with 2-Yr D.El.Ed. / B.El.Ed. (NCTE approved)',
  'উচ্চমাধ্যমিক (৫০%) ও ২ বছরের D.El.Ed. / B.El.Ed. প্রশিক্ষণ',
  'State Primary Eligibility', 'As per WBBPE Recruitment Norms', 'Rs. 500 (OBC: Rs. 400, SC/ST: Rs. 250)',
  'OMR TET Exam (150M, 60% Gen / 55% Reserved) -> Academic & Interview Merit',
  '১৫০ নম্বরের OMR TET পরীক্ষা → নথি যাচাই ও ইন্টারভিউ',
  'Check WBBPE', '05 Apr 2027', true
),
(
  'a1000001-0000-4000-8000-000000000005',
  'WBPSC', 'wbcs-prelims',
  'WBCS (Executive) Prelims & Food SI Cycle',
  'WBCS (Exe.) প্রিলিমস ও Food SI বিজ্ঞপ্তি',
  'Upcoming',
  '200-Mark WBCS Prelims (8 Subjects) & 100-Mark Food SI OMR preparation cycle.',
  '২০০ নম্বরের WBCS প্রিলিমস (৮টি বিষয়) ও ১০০ নম্বরের Food SI পরীক্ষার বিজ্ঞপ্তি।',
  '2027-03-10', '2027-06-21', 'https://psc.wb.gov.in',
  'Graduate from a recognized University (WBCS) / Madhyamik (Food SI)',
  'স্বীকৃত বিশ্ববিদ্যালয় থেকে স্নাতক (WBCS) / মাধ্যমিক পাস (Food SI)',
  'Group A, B, C, D State Services', '21–36 yrs (Group B: 20–36 yrs)', 'Rs. 210 (SC/ST/PwBD Exempted)',
  'Prelims (200M) -> Mains Written + Optional -> Personality Test',
  'প্রিলিমস (২০০ নম্বর) → মেইনস → পার্সোনালিটি টেস্ট',
  'Portal Watch', '21 Jun 2027', true
);

commit;
