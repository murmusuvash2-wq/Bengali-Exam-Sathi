-- Migration 003: Add WBJEEB ANM & GNM Exam Preset, Official 6 Sections, Bilingual Sample Questions & Job Alert

insert into public.exams (slug, title_en, title_bn, conducting_body, total_questions, duration_minutes, positive_marks, negative_marks, sort_order)
values
  ('anm-gnm', 'WB ANM & GNM Entrance', 'এএনএম ও জিএনএম নার্সিং', 'WBJEEB', 100, 90, 1.00, 0.25, 6)
on conflict (slug) do nothing;

-- Official WBJEEB ANM & GNM 6 Sections (100 Qs / 115 Marks)
insert into public.exam_sections (exam_id, slug, name_en, name_bn, required_questions, sort_order)
select e.id, s.slug, s.name_en, s.name_bn, s.req, s.ord
from public.exams e
cross join (values
  ('life-science', 'Life Science (50 Marks)', 'জীবন বিজ্ঞান (৫০ নম্বর)', 40, 1),
  ('physical-science', 'Physical Science (25 Marks)', 'ভৌত বিজ্ঞান (২৫ নম্বর)', 20, 2),
  ('basic-english', 'Basic English', 'ইংরেজি', 15, 3),
  ('mathematics', 'Mathematics', 'গণিত', 10, 4),
  ('general-knowledge', 'General Knowledge', 'সাধারণ জ্ঞান', 10, 5),
  ('logical-reasoning', 'Logical Reasoning', 'লজিক্যাল রিজনিং', 5, 6)
) as s(slug, name_en, name_bn, req, ord)
where e.slug = 'anm-gnm'
on conflict (exam_id, slug) do nothing;

-- Genuine WBJEEB ANM & GNM Level Bilingual Questions (Life Science & Physical Science)
insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
) values
(
  'anm-gnm', 'life-science', 'Endocrine Hormones & Plant Physiology', 'mcq', 'moderate',
  'উদ্ভিদের কোন হরমোনটি বার্ধক্য বিলম্বিত করে এবং ক্লোরোফিল বিনষ্ট হওয়া রোধ করে (রিচমন্ড-ল্যাং প্রভাব)?',
  'Which plant hormone delays senescence and prevents chlorophyll degradation (Richmond-Lang effect)?',
  '["অক্সিন (Auxin)", "জিব্বেরেলিন (Gibberellin)", "সাইটোকাইনিন (Cytokinin)", "অ্যাবসিসিক অ্যাসিড (ABA)"]'::jsonb,
  '["Auxin", "Gibberellin", "Cytokinin", "Abscisic Acid (ABA)"]'::jsonb,
  2,
  'সাইটোকাইনিন পাতার ক্লোরোফিল বিনষ্ট হওয়া রোধ করে উদ্ভিদের বার্ধক্য বিলম্বিত করে, একে রিচমন্ড-ল্যাং প্রভাব (Richmond-Lang effect) বলে।',
  'Cytokinin delays leaf senescence by preventing chlorophyll breakdown, known as the Richmond-Lang effect.',
  'WBJEEB ANM/GNM Life Science Standard', 2024, 'published'
),
(
  'anm-gnm', 'physical-science', 'Optics & Human Eye', 'mcq', 'moderate',
  'স্বল্পদৃষ্টি বা মায়োপিয়া (Myopia) ত্রুটি দূর করতে চশমায় কোন ধরনের লেন্স ব্যবহার করা হয়?',
  'Which type of lens is used in spectacles to correct short-sightedness (Myopia)?',
  '["উত্তল লেন্স (Convex Lens)", "অবতল লেন্স (Concave Lens)", "বাইফোকাল লেন্স", "সিলিন্ড্রিক্যাল লেন্স"]'::jsonb,
  '["Convex Lens", "Concave Lens", "Bifocal Lens", "Cylindrical Lens"]'::jsonb,
  1,
  'মায়োপিয়া বা নিকটদৃষ্টি ত্রুটিতে দূরের বস্তু ঝাপসা দেখায় এবং প্রতিবিম্ব রেটিনার সামনে গঠিত হয়; এটি সংশোধনে অবতল (Concave) লেন্স ব্যবহৃত হয়।',
  'In Myopia, the image of distant objects forms in front of the retina; a diverging (Concave) lens corrects it.',
  'WBJEEB ANM/GNM Physical Science Standard', 2024, 'published'
);

-- ANM/GNM Exam Alert
insert into public.wb_exam_alerts (conducting_body, exam_slug, title, status_badge, summary, deadline_date, exam_date, official_url)
values
  ('WBJEEB', 'anm-gnm', 'WBJEEB ANM & GNM Entrance Exam', 'Upcoming', '100 Questions • 115 Marks • 90 mins • Life Science (50M) & Physical Science (25M).', current_date + 35, current_date + 90, 'https://wbjeeb.nic.in');
