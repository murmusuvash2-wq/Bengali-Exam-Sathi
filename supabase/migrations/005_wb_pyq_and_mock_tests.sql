-- Migration 005: Verified WB Exam PYQ Archive (WBCS, WBP, Food SI, Clerkship, Primary TET, ANM/GNM) + Live Mock Tests

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'history', 'Ancient India • Inscriptions', 'mcq', 'moderate',
  'নানাঘাট শিলালিপিতে (Nanaghat Inscription) কোন রাজার কৃতিত্বের বিবরণ পাওয়া যায়?', 'Name the king whose achievements were described in the Nanaghat inscription.', '["প্রথম সাতকর্ণী (Satakarni I)", "গৌতমীপুত্র সাতকর্ণী", "বশিষ্ঠীপুত্র পুলুমায়ি", "যজ্ঞশ্রী সাতকর্ণী"]'::jsonb, '["Satakarni I", "Gautamiputra Satakarni", "Vashishta Putra Pulamayi", "Yajnasri Satakarni"]'::jsonb, 0,
  'সাতবাহন রানি নয়নিকার নানাঘাট শিলালিপিতে তাঁর স্বামী প্রথম সাতকর্ণীর কৃতিত্ব ও অশ্বমেধ যজ্ঞের বিবরণ রয়েছে।', 'Queen Nayanika''s Nanaghat inscription records the achievements and Vedic sacrifices of Satavahana ruler Satakarni I.', 'WBCS Prelims PYQ 2023', 2023, 'published'
where not exists (select 1 from public.questions where question_en = 'Name the king whose achievements were described in the Nanaghat inscription.');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'history', 'Gupta Empire', 'mcq', 'moderate',
  'কোন সম্রাটের শাসনকালে নালন্দা বিশ্ববিদ্যালয় প্রতিষ্ঠিত হয়েছিল?', 'Under the rule of which emperor was Nalanda University founded?', '["সমুদ্রগুপ্ত", "দ্বিতীয় চন্দ্রগুপ্ত", "স্কন্দগুপ্ত", "প্রথম কুমারগুপ্ত"]'::jsonb, '["Samudragupta", "Chandragupta II", "Skandagupta", "Kumaragupta I"]'::jsonb, 3,
  'খ্রিস্টীয় পঞ্চম শতাব্দীতে গুপ্ত সম্রাট প্রথম কুমারগুপ্ত (শক্রাদিত্য) বিহারে নালন্দা মহাবিহার প্রতিষ্ঠা করেন।', 'Nalanda Mahavihara in Bihar was founded in the 5th century CE by Gupta Emperor Kumaragupta I.', 'WBCS Prelims PYQ 2023', 2023, 'published'
where not exists (select 1 from public.questions where question_en = 'Under the rule of which emperor was Nalanda University founded?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'inm', 'Social Reform Movements', 'mcq', 'moderate',
  'আত্মসম্মান আন্দোলন (Self-Respect Movement) কে প্রতিষ্ঠা করেন?', 'The Self-Respect Movement was founded by:', '["বি. আর. আম্বেদকর", "পেরিয়ার ই. ভি. রামস্বামী নাইকার", "দিনকররাও জাভলকর", "কেশবরাও জেধে"]'::jsonb, '["B. R. Ambedkar", "Periyar E. V. Ramasamy Naicker", "Dinkarrao Javalkar", "Keshavrao Jedhe"]'::jsonb, 1,
  '১৯২৫ সালে তামিলনাড়ুতে যুক্তিবাদ ও সামাজিক সাম্য প্রতিষ্ঠার লক্ষ্যে পেরিয়ার ই. ভি. রামস্বামী নাইকার আত্মসম্মান আন্দোলন শুরু করেন।', 'Periyar E. V. Ramasamy Naicker launched the Self-Respect Movement in Tamil Nadu in 1925.', 'WBCS Prelims PYQ 2022', 2022, 'published'
where not exists (select 1 from public.questions where question_en = 'The Self-Respect Movement was founded by:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'inm', 'Swadeshi & Bengal Revolutionaries', 'mcq', 'moderate',
  '১৯০২ সালে বাংলায় বিপ্লবী ''অনুশীলন সমিতি''-র প্রতিষ্ঠাতা কে ছিলেন?', 'Who was the founder of the revolutionary ''Anushilan Samity'' in 1902?', '["অশ্বিনীকুমার দত্ত", "বিপিনচন্দ্র পাল", "অরবিন্দ ঘোষ", "প্রমথনাথ মিত্র"]'::jsonb, '["Ashwini Kumar Dutta", "Bipin Chandra Pal", "Aurobindo Ghosh", "Pramathanath Mitra"]'::jsonb, 3,
  'কলকাতার ব্যারিস্টার প্রমথনাথ মিত্র (পি. মিত্র) ১৯০২ সালে বাংলায় অনুশীলন সমিতি প্রতিষ্ঠা করেন।', 'Calcutta barrister Pramathanath Mitra (P. Mitra) founded the Anushilan Samiti in 1902.', 'WBCS Prelims PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'Who was the founder of the revolutionary ''Anushilan Samity'' in 1902?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'wb-geo', 'West Bengal Geography', 'mcq', 'moderate',
  'নিচের কোন শহরটি কর্কটক্রান্তি রেখার (Tropic of Cancer) সবচেয়ে কাছে অবস্থিত?', 'Which of the following cities is located closest to the Tropic of Cancer?', '["দুর্গাপুর", "বহরমপুর", "কৃষ্ণনগর", "চন্দননগর"]'::jsonb, '["Durgapur", "Baharampur", "Krishnanagar", "Chandannagore"]'::jsonb, 2,
  'নদিয়া জেলার কৃষ্ণনগর (প্রায় ২৩°২৪′ উত্তর অক্ষাংশ) কর্কটক্রান্তি রেখার (২৩°৩০′ উত্তর) একদম নিকটবর্তী।', 'Krishnanagar in Nadia district (23°24′ N) lies closest to the Tropic of Cancer (23°30′ N).', 'WBCS Prelims PYQ 2024', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'Which of the following cities is located closest to the Tropic of Cancer?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'wb-geo', 'Rivers of West Bengal', 'mcq', 'moderate',
  'কাঁসাই (কংসাবতী) ও কেলেঘাই নদী মিলিত হয়ে কোন নদী গঠন করেছে?', 'The Kasai (Kangsabati) and Keleghai rivers join to form which river?', '["রূপনারায়ণ নদী", "হলদি নদী", "সুবর্ণরেখা নদী", "দামোদর নদী"]'::jsonb, '["Rupnarayan River", "Haldi River", "Subarnarekha River", "Damodar River"]'::jsonb, 1,
  'কাঁসাই ও কেলেঘাই নদী পূর্ব মেদিনীপুরে মিলিত হয়ে হলদি নদী গঠন করে এবং হলদিয়ার কাছে হুগলি নদীতে মেশে।', 'Kangsabati and Keleghai unite to form the Haldi river, which meets the Hooghly near Haldia.', 'WBCS Prelims PYQ 2022', 2022, 'published'
where not exists (select 1 from public.questions where question_en = 'The Kasai (Kangsabati) and Keleghai rivers join to form which river?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'wb-geo', 'North Bengal Plains', 'mcq', 'moderate',
  'পশ্চিমবঙ্গে তিস্তা নদীর পশ্চিম দিকের সমভূমি অংশ কী নামে পরিচিত?', 'The western part of the Teesta river plains in West Bengal is called:', '["তরাই (Terai)", "ডুয়ার্স (Duars)", "বাগার (Bagar)", "ভাবর (Bhabar)"]'::jsonb, '["Terai", "Duars", "Bagar", "Bhabar"]'::jsonb, 0,
  'তিস্তা নদীর পশ্চিম অংশ ''তরাই'' এবং পূর্ব অংশ ''ডুয়ার্স'' নামে পরিচিত।', 'In West Bengal, the foothills west of the Teesta are called Terai, while the eastern stretch is Duars.', 'WBCS Prelims PYQ 2022', 2022, 'published'
where not exists (select 1 from public.questions where question_en = 'The western part of the Teesta river plains in West Bengal is called:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'polity', 'Union Executive & Emergency', 'mcq', 'moderate',
  'জাতীয় জরুরি অবস্থার সময় ৩৫৯ নম্বর ধারা অনুযায়ী কোন মৌলিক অধিকারগুলি স্থগিত (Suspend) করা যায় না?', 'Which Fundamental Rights cannot be suspended during a National Emergency under Article 359?', '["ধারা ১৯ এবং ৩২", "ধারা ১৪ এবং ১৫", "ধারা ২০ এবং ২১", "সবগুলিই স্থগিত হয়"]'::jsonb, '["Articles 19 and 32", "Articles 14 and 15", "Articles 20 and 21", "All are suspended"]'::jsonb, 2,
  '৪৪তম সংবিধান সংশোধনী (১৯৭৮) অনুযায়ী জরুরি অবস্থায়ও ধারা ২০ ও ধারা ২১ (জীবন ও ব্যক্তিগত স্বাধীনতার অধিকার) স্থগিত করা যায় না।', 'Under the 44th Amendment (1978), Articles 20 and 21 can never be suspended even during a National Emergency.', 'WBCS Prelims PYQ 2024', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'Which Fundamental Rights cannot be suspended during a National Emergency under Article 359?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'polity', 'States Reorganisation Act 1956', 'mcq', 'moderate',
  '১৯৫৬ সালের রাজ্য পুনর্গঠন আইনের (Part III) অধীনে কোন সংস্থাটি গঠিত হয়েছিল?', 'Which among the following was set up under Part III of the States Re-organization Act, 1956?', '["আন্তঃরাজ্য পরিষদ (Inter-State Council)", "আঞ্চলিক পরিষদ (Zonal Council)", "ভাষা কমিশন", "সরকারিয়া কমিশন"]'::jsonb, '["Inter-State Council", "Zonal Council", "Language Commission", "Sarkaria Commission"]'::jsonb, 1,
  '১৯৫৬ সালের রাজ্য পুনর্গঠন আইনের Part III অনুযায়ী ভারতে ৫টি (পরে উত্তর-পূর্বসহ ৬টি) আঞ্চলিক পরিষদ বা Zonal Council গঠিত হয়।', 'Zonal Councils are statutory bodies created under Part III of the States Re-organisation Act, 1956.', 'WBCS Prelims PYQ 2023', 2023, 'published'
where not exists (select 1 from public.questions where question_en = 'Which among the following was set up under Part III of the States Re-organization Act, 1956?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'economy', 'WB Industrial & Central Institutions', 'mcq', 'moderate',
  'পশ্চিমবঙ্গ শিল্পোন্নয়ন নিগম লিমিটেড (WBIDC) কোন সালে প্রতিষ্ঠিত হয়েছিল?', 'West Bengal Industrial Development Corporation Ltd. (WBIDC) was established in:', '["১৯৬৭", "১৯৮১", "১৯৭৭", "১৯৮৩"]'::jsonb, '["1967", "1981", "1977", "1983"]'::jsonb, 0,
  'পশ্চিমবঙ্গ শিল্পোন্নয়ন নিগম (WBIDC) রাজ্যের প্রধান শিল্প-উন্নয়ন সংস্থা হিসেবে ১৯৬৭ সালে প্রতিষ্ঠিত হয়।', 'WBIDC was established in 1967 as West Bengal''s nodal industrial promotion agency.', 'WBCS Prelims PYQ 2022', 2022, 'published'
where not exists (select 1 from public.questions where question_en = 'West Bengal Industrial Development Corporation Ltd. (WBIDC) was established in:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'reasoning', 'Blood Relations', 'mcq', 'moderate',
  'একটি পরিবারে ৬ জন সদস্য A, B, C, D, E, F আছে। A ও B বিবাহিত দম্পতি। D হল C-এর একমাত্র পুত্র। A হল E-এর পিতা, যে F-এর নাতনি (যাঁর স্বামী মারা গেছেন), এবং C হল A-এর ভাই। পরিবারে মোট কতজন পুরুষ সদস্য আছে?', 'In a family of six members A, B, C, D, E, F: A and B are a married couple. D is the only son of C. A is father of E, who is granddaughter of F (whose husband has died), and C is brother of A. How many male members are in the family?', '["৩ জন", "৪ জন", "৫ জন", "২ জন"]'::jsonb, '["3", "4", "5", "2"]'::jsonb, 0,
  'A (E-এর পিতা), C (A-এর ভাই) এবং D (C-এর একমাত্র পুত্র) — এই ৩ জন পুরুষ; B, E ও F মহিলা।', 'Male members are A (father of E), C (brother of A), and D (only son of C) = 3 males.', 'WBCS Prelims Reasoning PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'In a family of six members A, B, C, D, E, F: A and B are a married couple. D is the only son of C. A is father of E, who is granddaughter of F (whose husband has died), and C is brother of A. How many male members are in the family?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbcs-prelims', 'reasoning', 'Wrong Term in Number Series', 'mcq', 'moderate',
  'সংখ্যা শ্রেণিটিতে ভুল পদটি চিহ্নিত করুন: ৫৩, ৫৯, ৬৩, ৬৭, ৭১', 'Identify the wrong term in the number series: 53, 59, 63, 67, 71', '["৫৩", "৬৩", "৬৭", "৭১"]'::jsonb, '["53", "63", "67", "71"]'::jsonb, 1,
  'এটি পরপর মৌলিক সংখ্যার (Prime numbers: 53, 59, 61, 67, 71) শ্রেণি; ৬৩ যৌগিক সংখ্যা (৭×৯), তাই ৬৩ ভুল পদ।', 'The sequence lists consecutive primes (53, 59, 61, 67, 71); 63 is composite (7×9), hence wrong.', 'WBCS Prelims Reasoning PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'Identify the wrong term in the number series: 53, 59, 63, 67, 71');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbp-constable', 'mathematics', 'Simple & Compound Interest', 'numerical', 'moderate',
  'কোনো আসলের ২০% বার্ষিক চক্রবৃদ্ধি সুদের হারে ২ বছরের সুদ ৫,৬৩২ টাকা হলে, ওই একই আসলের ১২% সরল সুদের হারে ৩ বছরের সুদ কত হবে?', 'The compound interest on a sum for 2 years at 20% p.a. is Rs. 5,632. What is the simple interest on the same sum for 3 years at 12% p.a.?', '["৪,৬০৮ টাকা", "৪,৬০৪ টাকা", "৬,০৪৮ টাকা", "৪,৬১০ টাকা"]'::jsonb, '["Rs. 4,608", "Rs. 4,604", "Rs. 6,048", "Rs. 4,610"]'::jsonb, 0,
  '২০% হারে ২ বছরের কার্যকরী CI = ২০ + ২০ + (২০×২০)/১০০ = ৪৪%। অর্থাৎ ৪৪% = ৫৬৩২ → আসল (P) = ১২,৮০০ টাকা। ১২% হারে ৩ বছরের SI = (১২৮০০ × ১২ × ৩)/১০০ = ৪,৬০৮ টাকা।', '2-year effective CI at 20% = 44%. 44% of P = 5632 => P = Rs. 12,800. SI for 3 yrs at 12% = 12800 × 36 / 100 = Rs. 4,608.', 'WBP SI / Constable PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'The compound interest on a sum for 2 years at 20% p.a. is Rs. 5,632. What is the simple interest on the same sum for 3 years at 12% p.a.?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbp-constable', 'mathematics', 'Train & Speed', 'numerical', 'moderate',
  '৩০ কিমি/ঘণ্টা বেগে ধাবমান ১০০ মিটার দীর্ঘ একটি ট্রেন স্টেশনে দাঁড়ানো এক ব্যক্তিকে কত সেকেন্ডে অতিক্রম করবে?', 'How long will a 100-metre long train, moving at 30 km/hr, take to pass a man standing at a station?', '["১৪ সেকেন্ড", "১২ সেকেন্ড", "১০ সেকেন্ড", "১৬ সেকেন্ড"]'::jsonb, '["14 sec", "12 sec", "10 sec", "16 sec"]'::jsonb, 1,
  'গতিবেগ মি/সে-তে = ৩০ × (৫/১৮) = ২৫/৩ মি/সে। সময় = ১০০ / (২৫/৩) = ৩০০ / ২৫ = ১২ সেকেন্ড।', 'Speed = 30 × (5/18) = 25/3 m/s. Time = 100 / (25/3) = 12 seconds.', 'WBP Constable PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'How long will a 100-metre long train, moving at 30 km/hr, take to pass a man standing at a station?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbp-constable', 'mathematics', 'Simple Interest', 'numerical', 'moderate',
  'একটি নির্দিষ্ট পরিমাণ টাকা ৩ বছরের জন্য সরল সুদে রাখা হয়েছিল। সুদের হার ১% বেশি হলে ৫,১০০ টাকা বেশি পাওয়া যেত। আসল কত ছিল?', 'A sum was put at simple interest for 3 years. Had it been put at 1% higher rate, it would have fetched Rs. 5,100 more. Find the sum.', '["১,২৫,০০০ টাকা", "১,৭০,০০০ টাকা", "১,২০,০০০ টাকা", "১,৫০,০০০ টাকা"]'::jsonb, '["Rs. 1,25,000", "Rs. 1,70,000", "Rs. 1,20,000", "Rs. 1,50,000"]'::jsonb, 1,
  '৩ বছরে ১% বেশি হারে মোট ৩% বেশি সুদ পাওয়া যায়। ৩% = ৫,১০০ → ১% = ১,৭০০ → ১০০% = ১,৭০,০০০ টাকা।', 'Extra interest over 3 years = 3 × 1% = 3%. 3% = 5,100 => Sum = Rs. 1,70,000.', 'WBP SI PYQ 2021', 2021, 'published'
where not exists (select 1 from public.questions where question_en = 'A sum was put at simple interest for 3 years. Had it been put at 1% higher rate, it would have fetched Rs. 5,100 more. Find the sum.');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbp-constable', 'mathematics', 'Time & Work (Man-Days)', 'numerical', 'moderate',
  '৪৫ জন লোক ১২ দিনে ১০,০০০টি বৈদ্যুতিক বাল্ব তৈরি করতে পারে। ৯ দিনে ওই বাল্ব তৈরি করতে আরও কতজন অতিরিক্ত লোকের প্রয়োজন?', '45 men can produce 10,000 electric bulbs in 12 days. How many more men are needed to produce them in 9 days?', '["৫৫ জন", "৬০ জন", "১০ জন", "১৫ জন"]'::jsonb, '["55", "60", "10", "15"]'::jsonb, 3,
  'M₁D₁ = M₂D₂ → ৪৫ × ১২ = M₂ × ৯ → M₂ = ৬০ জন। অতিরিক্ত লোক = ৬০ - ৪৫ = ১৫ জন।', 'Total men needed = (45 × 12) / 9 = 60. Additional men required = 60 - 45 = 15.', 'WBP SI PYQ 2021', 2021, 'published'
where not exists (select 1 from public.questions where question_en = '45 men can produce 10,000 electric bulbs in 12 days. How many more men are needed to produce them in 9 days?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbp-constable', 'reasoning', 'Coding-Decoding', 'mcq', 'moderate',
  'একটি সাংকেতিক ভাষায় 724 মানে "leaf is green", 371 মানে "green and blue" এবং 438 মানে "sky is blue"। তবে কোন সংখ্যাগুলি "leaf" এবং "is" বোঝায়?', 'In a code language, 724 means "leaf is green", 371 means "green and blue" and 438 means "sky is blue". Which numbers represent "leaf" and "is"?', '["7 এবং 4", "2 এবং 7", "2 এবং 8", "2 এবং 4"]'::jsonb, '["7 and 4", "2 and 7", "2 and 8", "2 and 4"]'::jsonb, 3,
  '724 ও 371-এ কমন "green" = 7; 724 ও 438-এ কমন "is" = 4। ফলে বাকি "leaf" = 2। উত্তর: 2 এবং 4।', 'Common between 724 & 371: green = 7. Common between 724 & 438: is = 4. Remaining: leaf = 2.', 'WBP SI Reasoning PYQ 2021', 2021, 'published'
where not exists (select 1 from public.questions where question_en = 'In a code language, 724 means "leaf is green", 371 means "green and blue" and 438 means "sky is blue". Which numbers represent "leaf" and "is"?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbp-constable', 'reasoning', 'Logical Sequence', 'mcq', 'easy',
  'নিচের শব্দগুলিকে অর্থপূর্ণ ক্রমে সাজান:
১. পরামর্শ (Consultation)  ২. অসুস্থতা (Illness)  ৩. ডাক্তার (Doctor)  ৪. চিকিৎসা (Treatment)  ৫. আরোগ্য (Recovery)', 'Arrange the events in a meaningful logical sequence:
1. Consultation  2. Illness  3. Doctor  4. Treatment  5. Recovery', '["1, 3, 4, 5, 2", "3, 2, 1, 4, 5", "2, 3, 1, 4, 5", "2, 3, 4, 1, 5"]'::jsonb, '["1, 3, 4, 5, 2", "3, 2, 1, 4, 5", "2, 3, 1, 4, 5", "2, 3, 4, 1, 5"]'::jsonb, 2,
  'প্রথমে অসুস্থতা (2) -> ডাক্তার (3) -> পরামর্শ (1) -> চিকিৎসা (4) -> আরোগ্য (5)।', 'Sequence: Illness (2) -> Doctor (3) -> Consultation (1) -> Treatment (4) -> Recovery (5).', 'WBP Constable Reasoning PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'Arrange the events in a meaningful logical sequence:
1. Consultation  2. Illness  3. Doctor  4. Treatment  5. Recovery');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbp-constable', 'general-awareness', 'Geography & Heritage', 'mcq', 'moderate',
  'পশ্চিমবঙ্গের সুন্দরবনকে কোন সালে UNESCO বিশ্ব ঐতিহ্যবাহী স্থান (World Heritage Site) ঘোষণা করা হয়?', 'In which year was the Sundarbans in West Bengal declared a UNESCO World Heritage Site?', '["১৯৬৯", "১৯৯৯", "১৯৮৭", "১৯৭৯"]'::jsonb, '["1969", "1999", "1987", "1979"]'::jsonb, 2,
  'সুন্দরবন জাতীয় উদ্যান ১৯৮৭ সালে UNESCO ওয়ার্ল্ড হেরিটেজ সাইট হিসেবে স্বীকৃতি পায়।', 'Sundarbans National Park was inscribed as a UNESCO World Heritage Site in 1987.', 'WBP SI PYQ 2021', 2021, 'published'
where not exists (select 1 from public.questions where question_en = 'In which year was the Sundarbans in West Bengal declared a UNESCO World Heritage Site?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbp-constable', 'general-awareness', 'Indian Geography & Rivers', 'mcq', 'moderate',
  'তুঙ্গভদ্রা (Tungabhadra) কোন নদীর প্রধান উপনদী?', 'Tungabhadra is a tributary of which river?', '["গোদাবরী", "কৃষ্ণা", "কাবেরী", "ব্রহ্মপুত্র"]'::jsonb, '["Godavari", "Krishna", "Kaveri", "Brahmaputra"]'::jsonb, 1,
  'তুঙ্গভদ্রা (তুঙ্গা ও ভদ্রা নদীর মিলিত প্রবাহ) দক্ষিণ ভারতের কৃষ্ণা নদীর বৃহত্তম উপনদী।', 'The Tungabhadra is the largest tributary of the Krishna River.', 'WBP SI PYQ 2021', 2021, 'published'
where not exists (select 1 from public.questions where question_en = 'Tungabhadra is a tributary of which river?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-food-si', 'arithmetic', 'Time & Distance', 'numerical', 'moderate',
  'রাজু উত্তর দিকে ২০ কিমি/ঘণ্টা এবং পরম দক্ষিণ দিকে ৩০ কিমি/ঘণ্টা বেগে যাত্রা শুরু করল। ৬০ মিনিট পর তাদের দুজনের মধ্যে দূরত্ব কত হবে?', 'Raju moves northwards at 20 km/hr and Param southwards at 30 km/hr. How far apart will they be after 60 minutes?', '["২৪ কিমি", "৫০ কিমি", "৪২ কিমি", "৩০ কিমি"]'::jsonb, '["24 km", "50 km", "42 km", "30 km"]'::jsonb, 1,
  'বিপরীত দিকে যাত্রা করায় আপেক্ষিক গতি = ২০ + ৩০ = ৫০ কিমি/ঘণ্টা। ১ ঘণ্টায় দূরত্ব = ৫০ কিমি।', 'Moving in opposite directions, relative speed = 20 + 30 = 50 km/hr => distance in 1 hr = 50 km.', 'WBPSC Food SI PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'Raju moves northwards at 20 km/hr and Param southwards at 30 km/hr. How far apart will they be after 60 minutes?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-food-si', 'arithmetic', 'Averages', 'numerical', 'moderate',
  '৫০টি সংখ্যার গড় ২৮। যদি ২৫ এবং ৩৫ — এই দুটি সংখ্যা বাদ দেওয়া হয়, তবে বাকি সংখ্যাগুলির গড় প্রায় কত হবে?', 'The average of 50 numbers is 28. If two numbers 25 and 35 are discarded, the average of the remaining numbers is nearly:', '["২৭.২৯", "২৭.৯২", "২৯.২৭", "২৯.৭২"]'::jsonb, '["27.29", "27.92", "29.27", "29.72"]'::jsonb, 1,
  '৫০টির সমষ্টি = ৫০ × ২৮ = ১৪০০। বাকি ৪৮টির সমষ্টি = ১৪০০ - (২৫+৩৫) = ১৩৪০। নতুন গড় = ১৩৪০ / ৪৮ = ২৭.৯২।', 'Total of 50 = 1400. Remaining 48 sum = 1400 - 60 = 1340. Average = 1340 / 48 ≈ 27.92.', 'WBPSC Food SI PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'The average of 50 numbers is 28. If two numbers 25 and 35 are discarded, the average of the remaining numbers is nearly:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-food-si', 'arithmetic', 'Profit & Loss Shortcut', 'numerical', 'moderate',
  '১০০টি পেন্সিল বিক্রি করে একজন দোকানদার ২০টি পেন্সিলের বিক্রয়মূল্যের সমান লাভ করেন। তাঁর শতকরা লাভ কত?', 'By selling 100 pencils, a shopkeeper gains the selling price of 20 pencils. His gain percent is:', '["২৫%", "২০%", "১৫%", "১২%"]'::jsonb, '["25%", "20%", "15%", "12%"]'::jsonb, 0,
  'লাভ % = [লাভের সংখ্যা / (বিক্রির সংখ্যা - লাভের সংখ্যা)] × ১০০ = [২০ / (১০০ - ২০)] × ১০০ = ২৫%।', 'Gain % = [20 / (100 - 20)] × 100 = (20/80) × 100 = 25%.', 'WBPSC Food SI PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'By selling 100 pencils, a shopkeeper gains the selling price of 20 pencils. His gain percent is:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-food-si', 'arithmetic', 'Time & Work (Pairs)', 'numerical', 'moderate',
  'A ও B একসাথে ১২ দিনে, B ও C ১৫ দিনে এবং C ও A ২০ দিনে একটি কাজ করতে পারে। A একা কাজটি কত দিনে করবে?', 'A & B can do a work in 12 days, B & C in 15 days, and C & A in 20 days. A alone can do it in:', '["১৫⅔ দিন", "২৪ দিন", "৩০ দিন", "৪০ দিন"]'::jsonb, '["15⅔ days", "24 days", "30 days", "40 days"]'::jsonb, 2,
  'LCM(12,15,20) = 60। A+B=5, B+C=4, C+A=3। সব যোগ করলে 2(A+B+C)=12 => A+B+C=6। A = 6 - (B+C) = 2 unit/day => 60/2 = 30 দিন।', 'LCM = 60. Daily rates: A+B=5, B+C=4, C+A=3 => A+B+C=6 => A=6-4=2/day => 60/2 = 30 days.', 'WBPSC Food SI PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'A & B can do a work in 12 days, B & C in 15 days, and C & A in 20 days. A alone can do it in:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-food-si', 'arithmetic', 'Average Speed', 'numerical', 'moderate',
  'একটি বাস অর্ধেক দূরত্ব ৪০ কিমি/ঘণ্টা এবং বাকি অর্ধেক দূরত্ব ৬০ কিমি/ঘণ্টা বেগে যায়। বাসটির গড় গতিবেগ কত?', 'A bus travels half distance at 40 km/hr and the remaining half at 60 km/hr. The average speed of the bus is:', '["৪২ কিমি/ঘণ্টা", "৫০ কিমি/ঘণ্টা", "৪৬ কিমি/ঘণ্টা", "৪৮ কিমি/ঘণ্টা"]'::jsonb, '["42 km/hr", "50 km/hr", "46 km/hr", "48 km/hr"]'::jsonb, 3,
  'সমান দূরত্বের গড় বেগ = (2xy)/(x+y) = (২ × ৪০ × ৬০)/(৪০ + ৬০) = ৪৮০০/১০০ = ৪৮ কিমি/ঘণ্টা।', 'Average speed for equal halves = 2xy/(x+y) = (2×40×60)/100 = 48 km/hr.', 'WBPSC Food SI PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'A bus travels half distance at 40 km/hr and the remaining half at 60 km/hr. The average speed of the bus is:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-food-si', 'arithmetic', 'CI - SI 3 Year Difference', 'numerical', 'hard',
  'বার্ষিক ৫% হারে ৮,০০০ টাকার ৩ বছরের চক্রবৃদ্ধি সুদ ও সরল সুদের পার্থক্য কত টাকা?', 'The difference between compound interest and simple interest on Rs. 8,000 at 5% p.a. for 3 years is:', '["৫০ টাকা", "৬০ টাকা", "৬১ টাকা", "৬০০ টাকা"]'::jsonb, '["Rs. 50", "Rs. 60", "Rs. 61", "Rs. 600"]'::jsonb, 2,
  '৩ বছরের পার্থক্য = P(r/100)²(3 + r/100) = ৮০০০ × (১/৪০০) × ৩.০৫ = ২০ × ৩.০৫ = ৬১ টাকা।', '3-year CI - SI = P(r/100)²(3 + r/100) = 8000 × (1/400) × 3.05 = Rs. 61.', 'WBPSC Food SI PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'The difference between compound interest and simple interest on Rs. 8,000 at 5% p.a. for 3 years is:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-food-si', 'general-studies', 'Modern History Books', 'mcq', 'moderate',
  '"Poverty and Un-British Rule in India" বইটির রচয়িতা কে?', 'Who wrote the book "Poverty and Un-British Rule in India"?', '["রমেশচন্দ্র দত্ত", "দাদাভাই নৌরোজি", "গোপালকৃষ্ণ গোখলে", "মহাত্মা গান্ধী"]'::jsonb, '["R. C. Dutt", "Dadabhai Naoroji", "G. K. Gokhale", "Mahatma Gandhi"]'::jsonb, 1,
  'ভারতের গ্র্যান্ড ওল্ড ম্যান দাদাভাই নৌরোজি এই গ্রন্থে ব্রিটিশ শাসনের ''সম্পদ নির্গমন তত্ত্ব'' (Drain Theory) ব্যাখ্যা করেন।', 'Dadabhai Naoroji presented the famous ''Drain of Wealth'' theory in this book.', 'WBPSC Food SI 2019 PYQ', 2019, 'published'
where not exists (select 1 from public.questions where question_en = 'Who wrote the book "Poverty and Un-British Rule in India"?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-food-si', 'general-studies', 'Indian Constitution', 'mcq', 'moderate',
  'ড. বি. আর. আম্বেদকর সংবিধানের কোন ধারাকে "সংবিধানের হৃদয় ও আত্মা" (Heart and Soul) বলেছিলেন?', 'Which Article was called the "Heart and Soul of the Constitution" by Dr. B. R. Ambedkar?', '["ধারা ১৯", "ধারা ২১", "ধারা ৩২", "ধারা ৩৫৬"]'::jsonb, '["Article 19", "Article 21", "Article 32", "Article 356"]'::jsonb, 2,
  'ধারা ৩২ (সাংবিধানিক প্রতিবিধানের অধিকার / Right to Constitutional Remedies)-কে আম্বেদকর সংবিধানের আত্মা বলেছেন।', 'Article 32 (Right to Constitutional Remedies) empowers citizens to move the Supreme Court for Fundamental Rights.', 'WBPSC Food SI & WBP PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'Which Article was called the "Heart and Soul of the Constitution" by Dr. B. R. Ambedkar?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-clerkship', 'english', 'Appropriate Preposition', 'mcq', 'easy',
  'সঠিক Preposition বসান: "The customs were searching ______ drugs at the airport."', 'Complete the sentence with the correct preposition: "The customs were searching ______ drugs at the airport."', '["for", "on", "in", "at"]'::jsonb, '["for", "on", "in", "at"]'::jsonb, 0,
  'কোনো কিছু খোঁজা অর্থে "search" ক্রিয়ার পর "for" বসে (searching for drugs)।', 'We "search for" something we are trying to find.', 'WBPSC Clerkship 2024 PYQ', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'Complete the sentence with the correct preposition: "The customs were searching ______ drugs at the airport."');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-clerkship', 'english', 'Fixed Preposition', 'mcq', 'easy',
  'সঠিক Preposition বসান: "He acceded ______ my request."', 'Insert the correct preposition: "He acceded ______ my request."', '["for", "of", "on", "to"]'::jsonb, '["for", "of", "on", "to"]'::jsonb, 3,
  '"Accede" (সম্মত হওয়া) শব্দের পর সর্বদা নির্দিষ্ট Preposition "to" ব্যবহৃত হয়।', 'The verb "accede" always takes the preposition "to" (acceded to my request).', 'WBPSC Clerkship 2024 PYQ', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'Insert the correct preposition: "He acceded ______ my request."');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-clerkship', 'english', 'Synonyms & Antonyms', 'mcq', 'moderate',
  '''Equivocal'' শব্দটির সঠিক সমার্থক শব্দ (Synonym) কোনটি?', 'A synonym of the word ''Equivocal'' is:', '["Ambiguous", "Equal", "Clear", "Vocal"]'::jsonb, '["Ambiguous", "Equal", "Clear", "Vocal"]'::jsonb, 0,
  '''Equivocal'' মানে অস্পষ্ট বা দ্ব্যর্থবোধক; এর সমার্থক শব্দ ''Ambiguous''।', '''Equivocal'' means open to more than one interpretation or unclear; its synonym is ''Ambiguous''.', 'WBPSC Clerkship 2024 PYQ', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'A synonym of the word ''Equivocal'' is:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-clerkship', 'arithmetic', 'HCF & Remainder', 'numerical', 'moderate',
  'কোন বৃহত্তম সংখ্যা দিয়ে ১৩৫৬, ১৮৬৮ এবং ২৭৬৪-কে ভাগ করলে প্রতি ক্ষেত্রেই ১২ ভাগশেষ থাকবে?', 'The greatest number which can divide 1356, 1868 and 2764 leaving the same remainder 12 in each case is:', '["৬৪", "১২৪", "১৫৬", "২৬০"]'::jsonb, '["64", "124", "156", "260"]'::jsonb, 0,
  'প্রতিটি সংখ্যা থেকে ১২ বিয়োগ করলে পাই ১৩৪৪, ১৮৫৬, ২৭৫২। এদের গ.সা.গু (HCF) = ৬৪।', 'Subtract 12: 1344, 1856, 2752. Their HCF = 64.', 'WBPSC Clerkship 2024 PYQ', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'The greatest number which can divide 1356, 1868 and 2764 leaving the same remainder 12 in each case is:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-clerkship', 'arithmetic', 'HCF & LCM Property', 'numerical', 'easy',
  'দুটি সংখ্যার গ.সা.গু (HCF) ৮ হলে, নিচের কোনটি কখনোই তাদের ল.সা.গু (LCM) হতে পারে না?', 'The HCF of two numbers is 8. Which one of the following can never be their LCM?', '["২৪", "৪৮", "৫৬", "৬০"]'::jsonb, '["24", "48", "56", "60"]'::jsonb, 3,
  'ল.সা.গু সর্বদা গ.সা.গু দ্বারা বিভাজ্য হয়। ৬০ সংখ্যাটি ৮ দ্বারা বিভাজ্য নয়।', 'LCM must always be a multiple of HCF. 60 is not divisible by 8.', 'WBPSC Clerkship 2024 PYQ', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'The HCF of two numbers is 8. Which one of the following can never be their LCM?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-clerkship', 'arithmetic', 'Simple Interest Rate', 'numerical', 'easy',
  'বার্ষিক কত শতাংশ সরল সুদের হারে কোনো টাকা ১২ বছরে দ্বিগুণ হবে?', 'At what rate per cent of simple interest will a sum of money double itself in 12 years?', '["৮¼%", "৮⅓%", "৮½%", "৯½%"]'::jsonb, '["8 1/4%", "8 1/3%", "8 1/2%", "9 1/2%"]'::jsonb, 1,
  'দ্বিগুণ হতে সুদ = আসল (১০০%)। হার = ১০০ / ১২ = ৮⅓%।', 'Rate = [(2 - 1) × 100] / 12 = 100 / 12 = 8⅓%.', 'WBPSC Clerkship 2024 PYQ', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'At what rate per cent of simple interest will a sum of money double itself in 12 years?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-clerkship', 'general-studies', 'Medieval History', 'mcq', 'moderate',
  'মধ্যযুগের ভারতে সর্বপ্রথম ''বাজার নিয়ন্ত্রণ নীতি'' (Market Control Policy) কে চালু করেন?', 'Market Control Policy had been first introduced in medieval India by:', '["ইলতুৎমিশ", "গিয়াসউদ্দিন বলবন", "আলাউদ্দিন খলজি", "ফিরোজ শাহ তুঘলক"]'::jsonb, '["Iltutmish", "Giyas Uddin Balban", "Alauddin Khilji", "Feroz Shah Tughluq"]'::jsonb, 2,
  'আলাউদ্দিন খলজি (১২৯৬–১৩১৬) দ্রব্যমূল্য নিয়ন্ত্রণ ও আলাদা বাজার ব্যবস্থা (''শাহনা-ই-মান্ডি'') প্রবর্তন করেন।', 'Alauddin Khalji introduced strict price and market control policies supervised by Shahna-i-Mandi.', 'WBPSC Clerkship 2024 PYQ', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'Market Control Policy had been first introduced in medieval India by:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wbpsc-clerkship', 'general-studies', 'Geography of India', 'mcq', 'moderate',
  'আন্দামান ও নিকোবর দ্বীপপুঞ্জের সর্বোচ্চ শৃঙ্গ কোনটি?', 'Which is the highest peak in the Andaman and Nicobar Islands?', '["মাউন্ট কোয়া", "মাউন্ট ডায়াভোলো", "স্যাডল পিক (Saddle Peak)", "মাউন্ট থুলিয়ার"]'::jsonb, '["Mount Koya", "Mount Diavolo", "Saddle Peak", "Mount Thullier"]'::jsonb, 2,
  'উত্তর আন্দামানের স্যাডল পিক (প্রায় ৭৩২ মিটার) আন্দামান ও নিকোবর দ্বীপপুঞ্জের সর্বোচ্চ শৃঙ্গ।', 'Saddle Peak (approx. 732 m) in North Andaman is the highest point in Andaman & Nicobar Islands.', 'WBPSC Clerkship 2024 PYQ', 2024, 'published'
where not exists (select 1 from public.questions where question_en = 'Which is the highest peak in the Andaman and Nicobar Islands?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wb-primary-tet', 'cdp', 'Piaget Cognitive Stages', 'pedagogy', 'moderate',
  'জিন পিয়াজের মতে, মূর্ত সক্রিয়তা স্তরে (৭–১১ বছর) থাকা একটি শিশু সাধারণত নিচের কোনটি করতে পারে?', 'According to Jean Piaget, a child in the concrete operational stage (7–11 years) is typically able to:', '["বাস্তব বস্তু নিয়ে যুক্তিপূর্ণ কাজ ও সংরক্ষণ (Conservation) বুঝতে পারে", "বিমূর্ত ও কাল্পনিক পরিস্থিতি নিয়ে চিন্তা করতে পারে", "শুধুমাত্র ইন্দ্রিয় ও চলনের মাধ্যমে জগৎ বোঝে", "প্রথমবার বস্তুর প্রতীক হিসেবে ভাষা ব্যবহার শুরু করে"]'::jsonb, '["Perform logical operations on concrete objects and understand conservation", "Think abstractly and reason about hypothetical situations", "Understand the world only through senses and motor actions", "Use language for the first time to represent objects"]'::jsonb, 0,
  'মূর্ত সক্রিয়তা স্তরে (৭–১১ বছর) শিশু সংরক্ষণ (Conservation), শ্রেণিবিন্যাস ও বাস্তব বস্তুভিত্তিক যুক্তি বুঝতে পারে।', 'In Piaget''s concrete operational stage, children master conservation and logical operations on concrete objects.', 'WB Primary TET CDP PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'According to Jean Piaget, a child in the concrete operational stage (7–11 years) is typically able to:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wb-primary-tet', 'cdp', 'Learning Disabilities', 'pedagogy', 'moderate',
  'একটি শিশু বারবার ''b'' এবং ''d'' অক্ষর গুলিয়ে ফেলে এবং স্বাভাবিক বুদ্ধিমত্তা সত্ত্বেও পড়তে সমস্যায় পড়ে। এটি কীসের লক্ষণ?', 'A child consistently reverses letters like ''b'' and ''d'' and struggles with reading despite normal intelligence. This indicates:', '["ডিসক্যালকুলিয়া (Dyscalculia)", "বর্ণান্ধতা", "ডিসলেক্সিয়া (Dyslexia)", "অটিজম"]'::jsonb, '["Dyscalculia", "Colour blindness", "Dyslexia", "Autism"]'::jsonb, 2,
  'ডিসলেক্সিয়া (Dyslexia) হল পঠন-সংক্রান্ত শিখন অক্ষমতা (Reading disability); গণিতের অক্ষমতা হল ডিসক্যালকুলিয়া।', 'Dyslexia is a specific learning disability affecting reading and letter recognition.', 'WB Primary TET CDP PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'A child consistently reverses letters like ''b'' and ''d'' and struggles with reading despite normal intelligence. This indicates:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wb-primary-tet', 'cdp', 'Assessment & Remedial Teaching', 'pedagogy', 'moderate',
  'ইংরেজি পড়ার সময় কোনো শিশুর উচ্চারণে অসুবিধা চিহ্নিত করতে ও তার কারণ খুঁজতে নিচের কোন মূল্যায়ন সবচেয়ে উপযুক্ত?', 'A teacher identifies difficulty in pronunciation while reading English. Which assessment tool is most appropriate to diagnose it?', '["নির্ণায়ক অভীক্ষা (Diagnostic Testing)", "বর্ষশেষের সামগ্রিক পরীক্ষা (Summative Test)", "নিরবচ্ছিন্ন মুখস্থ পরীক্ষা", "বহিঃপরীক্ষা (External Exam)"]'::jsonb, '["Diagnostic Testing", "Summative Evaluation", "Rote Recitation Test", "External Board Test"]'::jsonb, 0,
  'শিক্ষার্থীর শিখনের দুর্বলতা বা অসুবিধার কারণ নির্ণয়ের জন্য নির্ণায়ক অভীক্ষা (Diagnostic Testing) ব্যবহার করে প্রতিকারমূলক শিক্ষণ (Remedial Teaching) দেওয়া হয়।', 'Diagnostic testing pinpoints specific learning gaps before applying remedial teaching.', 'WB Primary TET 2022/23 PYQ', 2022, 'published'
where not exists (select 1 from public.questions where question_en = 'A teacher identifies difficulty in pronunciation while reading English. Which assessment tool is most appropriate to diagnose it?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wb-primary-tet', 'cdp', 'Multiple Intelligences', 'pedagogy', 'easy',
  'হাওয়ার্ড গার্ডনার (Howard Gardner) নিচের কোন তত্ত্বের জন্য সর্বাধিক পরিচিত?', 'Howard Gardner is best known for his theory of:', '["বহুমুখী বুদ্ধিমত্তা (Multiple Intelligences)", "মনোসামাজিক বিকাশ", "প্রাচীন অনুবর্তন", "নৈতিক বিকাশ"]'::jsonb, '["Multiple Intelligences", "Psychosocial Development", "Classical Conditioning", "Moral Development"]'::jsonb, 0,
  'হাওয়ার্ড গার্ডনার বহুমুখী বুদ্ধিমত্তা তত্ত্ব (ভাষাগত, যৌক্তিক-গাণিতিক, সংগীত, স্থানিক ইত্যাদি) প্রবর্তন করেন।', 'Howard Gardner proposed Multiple Intelligences theory covering linguistic, logical-mathematical, spatial, and other domains.', 'WB Primary TET CDP PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'Howard Gardner is best known for his theory of:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wb-primary-tet', 'evs', 'Biosphere Reserves of India', 'mcq', 'moderate',
  'ভারতের প্রথম জীবমণ্ডল সংরক্ষণ অঞ্চল (First Biosphere Reserve) কোনটি?', 'Which of the following is designated as the first Biosphere Reserve in India?', '["সুন্দরবন বায়োস্ফিয়ার রিজার্ভ", "নীলগিরি বায়োস্ফিয়ার রিজার্ভ", "নন্দাদেবী বায়োস্ফিয়ার রিজার্ভ", "মানস বায়োস্ফিয়ার রিজার্ভ"]'::jsonb, '["Sundarbans Biosphere Reserve", "Nilgiri Biosphere Reserve", "Nanda Devi Biosphere Reserve", "Manas Biosphere Reserve"]'::jsonb, 1,
  '১৯৮৬ সালে তামিলনাড়ু, কেরালা ও কর্ণাটক জুড়ে নীলগিরি ভারতের প্রথম বায়োস্ফিয়ার রিজার্ভ হিসেবে ঘোষিত হয়।', 'Nilgiri Biosphere Reserve, established in 1986 across TN, Kerala and Karnataka, is India''s first Biosphere Reserve.', 'WB Primary TET EVS PYQ 2022', 2022, 'published'
where not exists (select 1 from public.questions where question_en = 'Which of the following is designated as the first Biosphere Reserve in India?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'wb-primary-tet', 'evs', 'Ozone Depletion & Environment', 'mcq', 'easy',
  'বায়ুমণ্ডলের ওজোন স্তর ক্ষয়ের প্রধান কারণ কোনটি?', 'The main cause of the depletion of the ozone layer in the atmosphere is:', '["ক্লোরোফ্লুরোকার্বন (CFCs)", "নাইট্রোজেন গ্যাস", "অক্সিজেন গ্যাস", "জলীয় বাষ্প"]'::jsonb, '["Chlorofluorocarbons (CFCs)", "Nitrogen gas", "Oxygen gas", "Water vapour"]'::jsonb, 0,
  'রেফ্রিজারেটর ও অ্যারোসল থেকে নির্গত ক্লোরোফ্লুরোকার্বন (CFC) স্ট্র্যাটোস্ফিয়ারের ওজোন (O₃) অণু ভেঙে দেয়।', 'CFCs release chlorine radicals in the stratosphere that break down ozone (O₃) molecules.', 'WB Primary TET EVS PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'The main cause of the depletion of the ozone layer in the atmosphere is:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'anm-gnm', 'life-science', 'Human Digestive & Metabolic Storage', 'mcq', 'moderate',
  'মানবদেহের যকৃৎ (Liver) এবং পেশিতে শক্তি হিসেবে অতিরিক্ত গ্লুকোজ কী রূপে সঞ্চিত হয়?', 'Energy in the human liver and muscles is stored primarily in the form of:', '["গ্লাইকোজেন (Glycogen)", "কোলেস্টেরল", "স্টার্চ", "সেলুলোজ"]'::jsonb, '["Glycogen", "Cholesterol", "Starch", "Cellulose"]'::jsonb, 0,
  'রক্তের অতিরিক্ত গ্লুকোজ ইনসুলিনের প্রভাবে গ্লাইকোজেনে রূপান্তরিত হয়ে যকৃৎ ও পেশিতে সঞ্চিত থাকে।', 'Excess glucose is converted to Glycogen (animal starch) and stored in liver and skeletal muscles.', 'WBJEEB ANM/GNM PYQ 2023', 2023, 'published'
where not exists (select 1 from public.questions where question_en = 'Energy in the human liver and muscles is stored primarily in the form of:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'anm-gnm', 'life-science', 'Human Blood Groups', 'mcq', 'easy',
  'মানুষের ABO ব্লাড গ্রুপ (রক্তের শ্রেণিবিভাগ)-এর আবিষ্কারক কে?', 'Who discovered the human ABO blood group system?', '["কার্ল ওজ", "কার্ল ল্যান্ডস্টাইনার", "কার্ল ফিশার", "কার্ল পিয়ারসন"]'::jsonb, '["Carl Woese", "Karl Landsteiner", "Karl Fischer", "Karl Pearson"]'::jsonb, 1,
  '১৯০১ সালে অস্ট্রিয়ান বিজ্ঞানী কার্ল ল্যান্ডস্টাইনার মানুষের ABO রক্তের গ্রুপ আবিষ্কার করেন।', 'Karl Landsteiner discovered the ABO blood group system in 1901.', 'WBJEEB ANM/GNM PYQ 2023', 2023, 'published'
where not exists (select 1 from public.questions where question_en = 'Who discovered the human ABO blood group system?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'anm-gnm', 'life-science', 'Genetics • Test Cross', 'mcq', 'moderate',
  'যদি হেটারোজাইগাস অপত্যের সঙ্গে হোমোজাইগাস প্রচ্ছন্ন জনিতৃর (Recessive parent) সংকরায়ন ঘটানো হয়, তবে তাকে কী বলে?', 'A cross between a heterozygous F₁ offspring and a homozygous recessive parent is called:', '["ব্যাক ক্রস", "টেস্ট ক্রস (Test Cross)", "রেসিপ্রোকাল ক্রস", "এপিস্ট্যাসিস"]'::jsonb, '["Back cross", "Test cross", "Reciprocal cross", "Epistasis"]'::jsonb, 1,
  'অজানা জিনোটাইপ নির্ণয়ের জন্য F₁ সংকর জীবের সঙ্গে হোমোজাইগাস প্রচ্ছন্ন জনিতৃর সংকরায়নকে টেস্ট ক্রস (Test Cross) বলে।', 'Crossing an F₁ hybrid with a homozygous recessive parent is a Test Cross.', 'WBJEEB ANM/GNM PYQ 2023', 2023, 'published'
where not exists (select 1 from public.questions where question_en = 'A cross between a heterozygous F₁ offspring and a homozygous recessive parent is called:');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'anm-gnm', 'life-science', 'Virus & Nucleic Acid', 'mcq', 'moderate',
  'HIV (এইচআইভি) ভাইরাসে কোন ধরনের নিউক্লিক অ্যাসিড উপস্থিত থাকে?', 'Which type of nucleic acid is present in HIV?', '["ss DNA", "ds DNA", "ss RNA", "ds RNA"]'::jsonb, '["ss DNA", "ds DNA", "ss RNA", "ds RNA"]'::jsonb, 2,
  'HIV একটি রেট্রোভাইরাস, যাতে দুটি একসূত্রী RNA (single-stranded RNA / ss RNA) অণু জেনেটিক বস্তু হিসেবে থাকে।', 'HIV is a retrovirus containing single-stranded RNA (ss RNA) as its genetic material.', 'WBJEEB ANM/GNM PYQ 2023', 2023, 'published'
where not exists (select 1 from public.questions where question_en = 'Which type of nucleic acid is present in HIV?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'anm-gnm', 'life-science', 'Conservation & Ex-situ', 'mcq', 'moderate',
  'নিচের কোনটি এক্স-সিটু (Ex-situ) জীববৈচিত্র্য সংরক্ষণের উদাহরণ?', 'Which of the following is an example of Ex-situ conservation?', '["জাতীয় উদ্যান", "সংরক্ষিত বন", "বীজ ব্যাঙ্ক (Seed Bank)", "অভয়ারণ্য"]'::jsonb, '["National Park", "Reserved Forest", "Seed Bank", "Wildlife Sanctuary"]'::jsonb, 2,
  'জীবকে তার প্রাকৃতিক আবাসস্থলের বাইরে (যেমন চিড়িয়াখানা, বোটানিক্যাল গার্ডেন, বীজ ব্যাঙ্ক বা ক্রায়োসংরক্ষণ) সংরক্ষণ করাকে Ex-situ সংরক্ষণ বলে।', 'Conserving biodiversity outside its natural habitat (seed banks, zoos, botanical gardens) is Ex-situ conservation.', 'WBJEEB ANM/GNM PYQ 2023', 2023, 'published'
where not exists (select 1 from public.questions where question_en = 'Which of the following is an example of Ex-situ conservation?');

insert into public.questions (
  exam_slug, section_slug, topic, question_format, difficulty,
  question_bn, question_en, options_bn, options_en, correct_index,
  explanation_bn, explanation_en, source_tag, pyq_year, status
)
select
  'anm-gnm', 'logical-reasoning', 'Letter & Word Analogy', 'mcq', 'moderate',
  'সম্পর্ক বজায় রেখে ''?'' স্থানে কী বসবে: acme : mace :: alga : ?', 'Choose the correct alternative: acme : mace :: alga : ?', '["glaa", "gaal", "laga", "gala"]'::jsonb, '["glaa", "gaal", "laga", "gala"]'::jsonb, 3,
  'প্রথম শব্দের ৩য় অক্ষরটি সবার আগে এনে প্রথম দুটি অক্ষর বসানো হয়েছে এবং শেষ অক্ষর অপরিবর্তিত: acme -> mace; একইভাবে alga -> gala।', 'Move the 3rd letter to the front while keeping the 4th fixed: acme -> mace; similarly alga -> gala.', 'WB State Reasoning PYQ', null, 'published'
where not exists (select 1 from public.questions where question_en = 'Choose the correct alternative: acme : mace :: alga : ?');

insert into public.mock_tests (exam_id, title_en, title_bn, test_type, estimated_cutoff, total_questions, duration_minutes, positive_marks, negative_marks, is_free, is_published)
select e.id, 'WBCS Prelims 2022–24 Solved PYQ Set', 'ডব্লিউবিসিএস প্রিলিমস প্রিভিয়াস ইয়ার', 'pyp', 128.0, 200, 150, 1.0, 0.33, true, true
from public.exams e where e.slug = 'wbcs-prelims'
and not exists (select 1 from public.mock_tests m where m.title_en = 'WBCS Prelims 2022–24 Solved PYQ Set');
insert into public.mock_test_questions (mock_test_id, question_id, section_slug, question_order)
select m.id, q.id, q.section_slug, row_number() over (order by q.created_at)
from public.mock_tests m
join public.questions q on q.exam_slug = 'wbcs-prelims' and q.status = 'published'
where m.title_en = 'WBCS Prelims 2022–24 Solved PYQ Set'
on conflict (mock_test_id, question_id) do nothing;

insert into public.mock_tests (exam_id, title_en, title_bn, test_type, estimated_cutoff, total_questions, duration_minutes, positive_marks, negative_marks, is_free, is_published)
select e.id, 'WBP Constable & SI Solved PYQ Paper', 'পশ্চিমবঙ্গ পুলিশ প্রিভিয়াস ইয়ার', 'pyp', 60.0, 100, 90, 1.0, 0.25, true, true
from public.exams e where e.slug = 'wbp-constable'
and not exists (select 1 from public.mock_tests m where m.title_en = 'WBP Constable & SI Solved PYQ Paper');
insert into public.mock_test_questions (mock_test_id, question_id, section_slug, question_order)
select m.id, q.id, q.section_slug, row_number() over (order by q.created_at)
from public.mock_tests m
join public.questions q on q.exam_slug = 'wbp-constable' and q.status = 'published'
where m.title_en = 'WBP Constable & SI Solved PYQ Paper'
on conflict (mock_test_id, question_id) do nothing;

insert into public.mock_tests (exam_id, title_en, title_bn, test_type, estimated_cutoff, total_questions, duration_minutes, positive_marks, negative_marks, is_free, is_published)
select e.id, 'WBPSC Food SI 2019–24 Arithmetic & GS PYQ', 'ফুড এসআই প্রিভিয়াস ইয়ার', 'pyp', 74.5, 100, 90, 1.0, 0.25, true, true
from public.exams e where e.slug = 'wbpsc-food-si'
and not exists (select 1 from public.mock_tests m where m.title_en = 'WBPSC Food SI 2019–24 Arithmetic & GS PYQ');
insert into public.mock_test_questions (mock_test_id, question_id, section_slug, question_order)
select m.id, q.id, q.section_slug, row_number() over (order by q.created_at)
from public.mock_tests m
join public.questions q on q.exam_slug = 'wbpsc-food-si' and q.status = 'published'
where m.title_en = 'WBPSC Food SI 2019–24 Arithmetic & GS PYQ'
on conflict (mock_test_id, question_id) do nothing;

insert into public.mock_tests (exam_id, title_en, title_bn, test_type, estimated_cutoff, total_questions, duration_minutes, positive_marks, negative_marks, is_free, is_published)
select e.id, 'WB Primary TET 2022–23 CDP & EVS PYQ', 'প্রাইমারি টেট প্রিভিয়াস ইয়ার', 'pyp', 90.0, 150, 150, 1.0, 0.0, true, true
from public.exams e where e.slug = 'wb-primary-tet'
and not exists (select 1 from public.mock_tests m where m.title_en = 'WB Primary TET 2022–23 CDP & EVS PYQ');
insert into public.mock_test_questions (mock_test_id, question_id, section_slug, question_order)
select m.id, q.id, q.section_slug, row_number() over (order by q.created_at)
from public.mock_tests m
join public.questions q on q.exam_slug = 'wb-primary-tet' and q.status = 'published'
where m.title_en = 'WB Primary TET 2022–23 CDP & EVS PYQ'
on conflict (mock_test_id, question_id) do nothing;

insert into public.mock_tests (exam_id, title_en, title_bn, test_type, estimated_cutoff, total_questions, duration_minutes, positive_marks, negative_marks, is_free, is_published)
select e.id, 'WBPSC Clerkship 2024 Shift-1 Solved PYQ', 'ক্লার্কশিপ প্রিভিয়াস ইয়ার', 'pyp', 68.0, 100, 90, 1.0, 0.25, true, true
from public.exams e where e.slug = 'wbpsc-clerkship'
and not exists (select 1 from public.mock_tests m where m.title_en = 'WBPSC Clerkship 2024 Shift-1 Solved PYQ');
insert into public.mock_test_questions (mock_test_id, question_id, section_slug, question_order)
select m.id, q.id, q.section_slug, row_number() over (order by q.created_at)
from public.mock_tests m
join public.questions q on q.exam_slug = 'wbpsc-clerkship' and q.status = 'published'
where m.title_en = 'WBPSC Clerkship 2024 Shift-1 Solved PYQ'
on conflict (mock_test_id, question_id) do nothing;

insert into public.mock_tests (exam_id, title_en, title_bn, test_type, estimated_cutoff, total_questions, duration_minutes, positive_marks, negative_marks, is_free, is_published)
select e.id, 'WBJEEB ANM & GNM 2023 Solved PYQ Paper', 'এএনএম ও জিএনএম প্রিভিয়াস ইয়ার', 'pyp', 60.0, 100, 90, 1.0, 0.25, true, true
from public.exams e where e.slug = 'anm-gnm'
and not exists (select 1 from public.mock_tests m where m.title_en = 'WBJEEB ANM & GNM 2023 Solved PYQ Paper');
insert into public.mock_test_questions (mock_test_id, question_id, section_slug, question_order)
select m.id, q.id, q.section_slug, row_number() over (order by q.created_at)
from public.mock_tests m
join public.questions q on q.exam_slug = 'anm-gnm' and q.status = 'published'
where m.title_en = 'WBJEEB ANM & GNM 2023 Solved PYQ Paper'
on conflict (mock_test_id, question_id) do nothing;
