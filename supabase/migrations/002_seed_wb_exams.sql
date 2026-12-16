-- Authentic West Bengal State Government Exam Presets, Sections & Genuine Bilingual Sample Questions

insert into public.exams (slug, title_en, title_bn, conducting_body, total_questions, duration_minutes, positive_marks, negative_marks, sort_order)
values
  ('wbcs-prelims', 'WBCS (Exe.) Prelims', 'ডব্লিউবিসিএস প্রিলিমস', 'WBPSC', 200, 150, 1.00, 0.33, 1),
  ('wbp-constable', 'WBP Constable', 'পশ্চিমবঙ্গ পুলিশ কনস্টেবল', 'WBPRB', 100, 60, 1.00, 0.25, 2),
  ('wbpsc-food-si', 'WBPSC Food SI', 'ফুড সাব-ইন্সপেক্টর', 'WBPSC', 100, 90, 1.00, 0.25, 3),
  ('wb-primary-tet', 'WB Primary TET', 'প্রাইমারি টেট', 'WBBPE', 150, 150, 1.00, 0.00, 4),
  ('wbpsc-clerkship', 'WBPSC Clerkship Part-I', 'ক্লার্কশিপ পার্ট-১', 'WBPSC', 100, 90, 1.00, 0.25, 5)
on conflict (slug) do nothing;

-- Official WBCS Prelims 8 Sections (25 Qs each = 200 Qs)
insert into public.exam_sections (exam_id, slug, name_en, name_bn, required_questions, sort_order)
select e.id, s.slug, s.name_en, s.name_bn, s.req, s.ord
from public.exams e
cross join (values
  ('english', 'English Composition', 'ইংরেজি', 25, 1),
  ('science', 'General Science', 'সাধারণ বিজ্ঞান', 25, 2),
  ('current-events', 'Current Events', 'সাম্প্রতিক ঘটনাবলি', 25, 3),
  ('history', 'Indian History', 'ভারতের ইতিহাস', 25, 4),
  ('inm', 'Indian National Movement', 'ভারতের জাতীয় আন্দোলন', 25, 5),
  ('wb-geography', 'Geography & WB Geo', 'ভূগোল ও পশ্চিমবঙ্গের ভূগোল', 25, 6),
  ('polity-economy', 'Polity & Economy', 'সংবিধান ও অর্থনীতি', 25, 7),
  ('mental-ability', 'General Mental Ability', 'বুদ্ধিমত্তা ও গণিত', 25, 8)
) as s(slug, name_en, name_bn, req, ord)
where e.slug = 'wbcs-prelims'
on conflict (exam_id, slug) do nothing;

-- Official WBPSC Food SI Sections (50 + 50 = 100 Qs)
insert into public.exam_sections (exam_id, slug, name_en, name_bn, required_questions, sort_order)
select e.id, s.slug, s.name_en, s.name_bn, s.req, s.ord
from public.exams e
cross join (values
  ('general-studies', 'General Studies', 'সাধারণ জ্ঞান', 50, 1),
  ('arithmetic', 'Arithmetic', 'পাটিগণিত', 50, 2)
) as s(slug, name_en, name_bn, req, ord)
where e.slug = 'wbpsc-food-si'
on conflict (exam_id, slug) do nothing;

-- Official Primary TET Sections (5 x 30 = 150 Qs)
insert into public.exam_sections (exam_id, slug, name_en, name_bn, required_questions, sort_order)
select e.id, s.slug, s.name_en, s.name_bn, s.req, s.ord
from public.exams e
cross join (values
  ('cdp', 'Child Development & Pedagogy', 'শিশু মনস্তত্ত্ব ও শিক্ষাবিজ্ঞান', 30, 1),
  ('bengali-l1', 'Bengali (Language I)', 'বাংলা (প্রথম ভাষা)', 30, 2),
  ('english-l2', 'English (Language II)', 'ইংরেজি (দ্বিতীয় ভাষা)', 30, 3),
  ('mathematics', 'Mathematics', 'গণিত', 30, 4),
  ('evs', 'Environmental Studies', 'পরিবেশ বিদ্যা', 30, 5)
) as s(slug, name_en, name_bn, req, ord)
where e.slug = 'wb-primary-tet'
on conflict (exam_id, slug) do nothing;

-- Genuine WB Exam-Level Bilingual Sample Questions
insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
) values
(
  'wbcs-prelims', 'inm', 'Bengal Renaissance', 'multi_statement', 'moderate',
  E'বাংলার নবজাগরণ সম্পর্কে নিচের বিবৃতিগুলি বিবেচনা করুন:\n১. ১৮৩৯ সালে দেবেন্দ্রনাথ ঠাকুর তত্ত্ববোধিনী সভা প্রতিষ্ঠা করেন।\n২. ''সংবাদ প্রভাকর'' ঈশ্বরচন্দ্র গুপ্ত কর্তৃক সম্পাদিত হতো।\nউপরের কোন বিবৃতিটি/বিবৃতিগুলি সঠিক?',
  E'Consider the following statements regarding the Bengal Renaissance:\n1. Tattwabodhini Sabha was founded by Debendranath Tagore in 1839.\n2. ''Sambad Prabhakar'' was edited by Ishwar Chandra Gupta.\nWhich of the statements given above is/are correct?',
  '["কেবল ১", "কেবল ২", "১ এবং ২ উভয়ই", "১ বা ২ কোনোটিই নয়"]'::jsonb,
  '["1 only", "2 only", "Both 1 and 2", "Neither 1 nor 2"]'::jsonb,
  2,
  '১৮৩৯ সালের ৬ অক্টোবর দেবেন্দ্রনাথ ঠাকুর কলকাতায় তত্ত্ববোধিনী সভা প্রতিষ্ঠা করেন। অন্যদিকে, ১৮৩১ সালে কবি ঈশ্বরচন্দ্র গুপ্ত ''সংবাদ প্রভাকর'' পত্রিকা প্রকাশ ও সম্পাদনা করেন, যা পরে বাংলার প্রথম দৈনিক সংবাদপত্রে পরিণত হয়।',
  'Debendranath Tagore founded the Tattwabodhini Sabha in Calcutta on 6 October 1839. Ishwar Chandra Gupta founded and edited ''Sambad Prabhakar'' in 1831, which later became the first Bengali daily newspaper.',
  'WBCS Mains / NCERT Standard', null, 'published'
),
(
  'wbcs-prelims', 'wb-geography', 'Rivers & Irrigation of West Bengal', 'multi_statement', 'moderate',
  E'তিস্তা ব্যারেজ প্রকল্প সম্পর্কে নিচের কোন বিবৃতিটি সঠিক?\n১. এটি জলপাইগুড়ি জেলার গজলডোবায় অবস্থিত।\n২. তিস্তা নদীর উৎপত্তি সিকিমের জেমু হিমবাহ থেকে।',
  E'Which of the following statements about the Teesta Barrage Project is/are correct?\n1. It is located at Gajoldoba in Jalpaiguri district.\n2. The Teesta river originates from the Zemu Glacier in Sikkim.',
  '["কেবল ১", "কেবল ২", "১ এবং ২ উভয়ই", "কোনোটিই নয়"]'::jsonb,
  '["1 only", "2 only", "Both 1 and 2", "Neither 1 nor 2"]'::jsonb,
  2,
  'উত্তরবঙ্গের বৃহত্তম সেচ প্রকল্প তিস্তা ব্যারেজ জলপাইগুড়ি জেলার গজলডোবায় নির্মিত। তিস্তা নদী সিকিম হিমালয়ের জেমু হিমবাহ (প্রায় ৭,০৬৮ মিটার) থেকে উৎপন্ন হয়েছে।',
  'The Teesta Barrage, North Bengal''s largest irrigation project, is situated at Gajoldoba in Jalpaiguri district. The Teesta river originates from the Zemu Glacier in Sikkim.',
  'WBCS Prelims Geography Standard', null, 'published'
),
(
  'wbcs-prelims', 'polity-economy', 'Constitutional Amendments', 'mcq', 'moderate',
  'ভারতীয় সংবিধানের কোন সংশোধনীর মাধ্যমে পঞ্চায়েতি রাজ ব্যবস্থাকে সাংবিধানিক স্বীকৃতি দেওয়া হয়?',
  'Which Constitutional Amendment granted constitutional status to the Panchayati Raj system in India?',
  '["৪২তম সংশোধনী", "৪৪তম সংশোধনী", "৭৩তম সংশোধনী", "৭৪তম সংশোধনী"]'::jsonb,
  '["42nd Amendment", "44th Amendment", "73rd Amendment", "74th Amendment"]'::jsonb,
  2,
  '১৯৯২ সালের ৭৩তম সংবিধান সংশোধনী আইনের মাধ্যমে সংবিধানে একাদশ তফসিল (11th Schedule) এবং ধারা ২৪৩ থেকে ২৪৩-ও যুক্ত করে পঞ্চায়েতি রাজ ব্যবস্থাকে সাংবিধানিক মর্যাদা দেওয়া হয়।',
  'The 73rd Constitutional Amendment Act, 1992 added Part IX (Articles 243 to 243O) and the 11th Schedule, granting constitutional status to Panchayati Raj institutions.',
  'WBPSC Official PYP Pattern', 2023, 'published'
),
(
  'wbpsc-food-si', 'arithmetic', 'Time & Distance', 'numerical', 'moderate',
  'একটি ট্রেন ১৫ সেকেন্ডে ১২০ মিটার দীর্ঘ একটি প্ল্যাটফর্ম এবং ৯ সেকেন্ডে একটি খুঁটি অতিক্রম করে। ট্রেনটির গতিবেগ ঘণ্টায় কত কিমি?',
  'A train crosses a 120 m long platform in 15 seconds and a telegraph pole in 9 seconds. Find the speed of the train in km/hr.',
  '["৬০ কিমি/ঘণ্টা", "৭২ কিমি/ঘণ্টা", "৮০ কিমি/ঘণ্টা", "৬৪ কিমি/ঘণ্টা"]'::jsonb,
  '["60 km/hr", "72 km/hr", "80 km/hr", "64 km/hr"]'::jsonb,
  1,
  'খুঁটি অতিক্রম করতে ৯ সেকেন্ড এবং প্ল্যাটফর্ম সহ ১৫ সেকেন্ড লাগে। অর্থাৎ শুধুমাত্র ১২০ মিটার প্ল্যাটফর্ম অতিক্রম করতে সময় লাগে (১৫ - ৯) = ৬ সেকেন্ড। গতিবেগ = ১২০/৬ = ২০ মি/সে = ২০ × (১৮/৫) = ৭২ কিমি/ঘণ্টা।',
  'Extra time to cross the 120 m platform = 15 - 9 = 6 sec. Speed = 120 / 6 = 20 m/s. Converting to km/hr: 20 × (18/5) = 72 km/hr.',
  'WBPSC Food SI Arithmetic Standard', 2024, 'published'
),
(
  'wb-primary-tet', 'cdp', 'Constructivism & Vygotsky', 'pedagogy', 'moderate',
  'ভাইগটস্কির (Vygotsky) সামাজিক নির্মিতিবাদ তত্ত্ব অনুযায়ী, একজন শিক্ষক যখন শিক্ষার্থীকে সামান্য সাহায্য করে জটিল সমস্যা সমাধানে সহায়তা করেন, তখন তাকে কী বলা হয়?',
  'According to Vygotsky''s socio-cultural theory, when a teacher provides temporary structured support to help a learner solve a task, it is called:',
  '["অ্যাসিমিলেশন (Assimilation)", "স্ক্যাফোল্ডিং (Scaffolding)", "কন্ডিশনিং (Conditioning)", "রিইনফোর্সমেন্ট (Reinforcement)"]'::jsonb,
  '["Assimilation", "Scaffolding", "Conditioning", "Reinforcement"]'::jsonb,
  1,
  'লেভ ভাইগটস্কির মতে, শিক্ষার্থীর প্রকৃত বিকাশের স্তর ও সম্ভাব্য বিকাশের স্তরের (ZPD) মধ্যে সেতুবন্ধন করার জন্য শিক্ষক বা অভিজ্ঞ ব্যক্তির সাময়িক সাহায্যকে স্ক্যাফোল্ডিং (Scaffolding) বলে।',
  'In Vygotsky''s theory, temporary tailored assistance given within a learner''s Zone of Proximal Development (ZPD) is termed Scaffolding.',
  'WBBPE Primary TET Standard', 2023, 'published'
);

-- Seed Current Affairs Capsule
insert into public.current_affairs (published_date, category, title_en, title_bn, bullets_en, bullets_bn)
values (
  current_date,
  'West Bengal & National',
  'WB & National Daily Capsule',
  'পশ্চিমবঙ্গ ও জাতীয় সাম্প্রতিক ঘটনাবলি',
  '["WB Duare Sarkar: New phase camps across 23 districts covering Lakshmir Bhandar & Krishak Bandhu.", "Bengal GI Tags: Tangail, Garad & Korial sarees recognized under Geographical Indication.", "RBI Monetary Policy: Repo rate held steady at 6.50% in latest MPC review."]'::jsonb,
  '["দুয়ারে সরকার: রাজ্যের ২৩টি জেলায় লক্ষ্মীর ভাণ্ডার ও কৃষক বন্ধু প্রকল্পের নতুন পর্যায়ের শিবির।", "বাংলার জিআই স্বীকৃতি: টাঙ্গাইল, গরদ ও কোরিয়াল শাড়ি জাতীয় জিআই (GI) স্বীকৃতি পেয়েছে।", "রিজার্ভ ব্যাঙ্ক: সাম্প্রতিক মুদ্রানীতি পর্যালোচনায় রেপো রেট ৬.৫০%-এ অপরিবর্তিত রাখা হয়েছে।"]'::jsonb
);

-- Seed Official WB Job Alerts
insert into public.wb_exam_alerts (conducting_body, exam_slug, title, status_badge, summary, deadline_date, exam_date, official_url)
values
  ('WBPSC', 'wbpsc-clerkship', 'WBPSC Clerkship Examination', 'Form Out', '10th Pass • Part-I Objective (100 Marks) + Part-II Descriptive (English & Bengali).', current_date + 20, current_date + 75, 'https://psc.wb.gov.in'),
  ('WBPRB', 'wbp-constable', 'WBP Police Constable & Lady Constable', 'Admit Card', 'Written & PET/PMT schedule updated on official WBPRB portal.', current_date + 10, current_date + 35, 'https://prb.wb.gov.in'),
  ('WBBPE', 'wb-primary-tet', 'WB Primary TET Notification', 'Upcoming', '150-Mark OMR Pattern • Zero Negative Marking • CDP, Bengali, English, Math, EVS.', current_date + 45, current_date + 110, 'https://wbbpe.wb.gov.in');
