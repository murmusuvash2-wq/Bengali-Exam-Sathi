import '../data/models/exam_models.dart';
import 'wb_pyq_bank.dart';

/// Authentic West Bengal State Government Exam Presets, Bilingual Question Banks,
/// ANM/GNM Entrance Track, Descriptive Writing Models, Math Shortcuts & High-Yield GK.
class MockWbData {
  MockWbData._();

  static const List<WbExamPreset> examPresets = [
    WbExamPreset(
      slug: 'wbcs-prelims',
      titleEn: 'WBCS (Exe.)',
      titleBn: 'ডব্লিউবিসিএস',
      subtitle: 'Prelims & Mains',
      conductingBody: 'WBPSC',
      totalQuestions: 200,
      durationMinutes: 150,
      positiveMarks: 1.0,
      negativeMarks: 0.33,
    ),
    WbExamPreset(
      slug: 'wbp-constable',
      titleEn: 'WBP Police',
      titleBn: 'পশ্চিমবঙ্গ পুলিশ',
      subtitle: 'Constable & SI',
      conductingBody: 'WBPRB',
      totalQuestions: 100,
      durationMinutes: 60,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
    ),
    WbExamPreset(
      slug: 'wbpsc-food-si',
      titleEn: 'Food SI',
      titleBn: 'ফুড এসআই',
      subtitle: 'Mock + PYP',
      conductingBody: 'WBPSC',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
    ),
    WbExamPreset(
      slug: 'wb-primary-tet',
      titleEn: 'Primary TET',
      titleBn: 'প্রাইমারি টেট',
      subtitle: 'CDP & EVS',
      conductingBody: 'WBBPE',
      totalQuestions: 150,
      durationMinutes: 150,
      positiveMarks: 1.0,
      negativeMarks: 0.0,
    ),
    WbExamPreset(
      slug: 'wbpsc-clerkship',
      titleEn: 'Clerkship',
      titleBn: 'ক্লার্কশিপ',
      subtitle: 'Part I & II',
      conductingBody: 'WBPSC',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
    ),
    WbExamPreset(
      slug: 'anm-gnm',
      titleEn: 'ANM & GNM',
      titleBn: 'এএনএম ও জিএনএম',
      subtitle: 'Life & Phy. Sci.',
      conductingBody: 'WBJEEB',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
    ),
    WbExamPreset(
      slug: 'wb-special-gk',
      titleEn: 'WB Special GK',
      titleBn: 'বাংলার জিকে',
      subtitle: 'Rivers & Parks',
      conductingBody: 'WB State',
      totalQuestions: 50,
      durationMinutes: 35,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
    ),
  ];

  static const List<ExamQuestion> wbcsQuestions = [
    ExamQuestion(
      id: 'q-wbcs-1',
      examSlug: 'wbcs-prelims',
      sectionName: 'History',
      topic: 'Indian National Movement',
      format: 'multi_statement',
      difficulty: 'moderate',
      questionBn:
          'বাংলার নবজাগরণ সম্পর্কে নিচের বিবৃতিগুলি বিবেচনা করুন:\n১. ১৮৩৯ সালে দেবেন্দ্রনাথ ঠাকুর তত্ত্ববোধিনী সভা প্রতিষ্ঠা করেন।\n২. \'সংবাদ প্রভাকর\' ঈশ্বরচন্দ্র গুপ্ত কর্তৃক সম্পাদিত হতো।\nউপরের কোন বিবৃতিটি/বিবৃতিগুলি সঠিক?',
      questionEn:
          'Consider the following statements regarding the Bengal Renaissance:\n1. Tattwabodhini Sabha was founded by Debendranath Tagore in 1839.\n2. \'Sambad Prabhakar\' was edited by Ishwar Chandra Gupta.\nWhich of the statements given above is/are correct?',
      optionsBn: ['কেবল ১', 'কেবল ২', '১ এবং ২ উভয়ই', '১ বা ২ কোনোটিই নয়'],
      optionsEn: ['1 only', '2 only', 'Both 1 and 2', 'Neither 1 nor 2'],
      correctIndex: 2,
      explanationBn:
          '১৮৩৯ সালের ৬ অক্টোবর দেবেন্দ্রনাথ ঠাকুর কলকাতায় তত্ত্ববোধিনী সভা প্রতিষ্ঠা করেন। অন্যদিকে ১৮৩১ সালে ঈশ্বরচন্দ্র গুপ্ত \'সংবাদ প্রভাকর\' প্রকাশ করেন, যা পরে বাংলার প্রথম দৈনিক সংবাদপত্রে পরিণত হয়।',
      explanationEn:
          'Debendranath Tagore founded the Tattwabodhini Sabha in Calcutta in 1839. Ishwar Chandra Gupta started and edited \'Sambad Prabhakar\' in 1831, which became the first Bengali daily.',
      sourceTag: 'WBCS Mains / NCERT Standard',
    ),
    ExamQuestion(
      id: 'q-wbcs-2',
      examSlug: 'wbcs-prelims',
      sectionName: 'History',
      topic: 'Partition of Bengal',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'বঙ্গভঙ্গ রদ (Annulment of Partition of Bengal) কোন সালে ঘোষিত হয়েছিল?',
      questionEn: 'In which year was the annulment of the Partition of Bengal announced?',
      optionsBn: ['১৯০৫', '১৯১১', '১৯০৬', '১৯১২'],
      optionsEn: ['1905', '1911', '1906', '1912'],
      correctIndex: 1,
      explanationBn:
          '১৯১১ সালের ১২ ডিসেম্বর দিল্লি দরবারে সম্রাট পঞ্চম জর্জ বঙ্গভঙ্গ রদ এবং ভারতের রাজধানী কলকাতা থেকে দিল্লিতে স্থানান্তরের ঘোষণা করেন (কার্যকর হয় ১৯১২ সালে)।',
      explanationEn:
          'Announced on 12 December 1911 at the Delhi Durbar by King George V (effective from 1912), alongside shifting the imperial capital from Calcutta to Delhi.',
      sourceTag: 'WBPSC Official PYP Pattern',
    ),
    ExamQuestion(
      id: 'q-wbcs-3',
      examSlug: 'wbcs-prelims',
      sectionName: 'WB Geo',
      topic: 'North Bengal Rivers',
      format: 'multi_statement',
      difficulty: 'moderate',
      questionBn:
          'তিস্তা নদী ও ব্যারেজ প্রকল্প সম্পর্কে সঠিক বিবৃতি চিহ্নিত করুন:\n১. তিস্তা ব্যারেজ জলপাইগুড়ি জেলার গজলডোবায় অবস্থিত।\n২. তিস্তা নদীর উৎপত্তি সিকিমের জেমু হিমবাহ থেকে।',
      questionEn:
          'Identify the correct statements about the Teesta River & Barrage:\n1. The Teesta Barrage is situated at Gajoldoba in Jalpaiguri district.\n2. The Teesta originates from the Zemu Glacier in Sikkim.',
      optionsBn: ['কেবল ১', 'কেবল ২', '১ এবং ২ উভয়ই', 'কোনোটিই নয়'],
      optionsEn: ['1 only', '2 only', 'Both 1 and 2', 'Neither 1 nor 2'],
      correctIndex: 2,
      explanationBn:
          'তিস্তা ব্যারেজ প্রকল্প উত্তরবঙ্গের জলপাইগুড়ি জেলার গজলডোবায় অবস্থিত এবং তিস্তা নদী সিকিমের জেমু হিমবাহ থেকে উৎপন্ন হয়ে পশ্চিমবঙ্গের জলপাইগুড়ি ও কোচবিহারের মধ্য দিয়ে প্রবাহিত হয়েছে।',
      explanationEn:
          'The Teesta Barrage is located at Gajoldoba (Jalpaiguri). Teesta originates in the Zemu Glacier (Sikkim) and flows through Kalimpong, Jalpaiguri, and Cooch Behar.',
      sourceTag: 'WB Geography Standard',
    ),
    ExamQuestion(
      id: 'q-wbcs-4',
      examSlug: 'wbcs-prelims',
      sectionName: 'Polity',
      topic: 'Local Self Government',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn:
          'ভারতীয় সংবিধানের কোন সংশোধনীর মাধ্যমে পঞ্চায়েতি রাজ ব্যবস্থাকে সাংবিধানিক স্বীকৃতি দেওয়া হয়?',
      questionEn:
          'Which Constitutional Amendment gave constitutional status to the Panchayati Raj system?',
      optionsBn: ['৪২তম সংশোধনী', '৪৪তম সংশোধনী', '৭৩তম সংশোধনী', '৭৪তম সংশোধনী'],
      optionsEn: ['42nd Amendment', '44th Amendment', '73rd Amendment', '74th Amendment'],
      correctIndex: 2,
      explanationBn:
          '১৯৯২ সালের ৭৩তম সংবিধান সংশোধনীর মাধ্যমে একাদশ তফসিল এবং ধারা ২৪৩ থেকে ২৪৩-ও যুক্ত করে গ্রাম পঞ্চায়েত ব্যবস্থাকে সাংবিধানিক মর্যাদা দেওয়া হয়।',
      explanationEn:
          'The 73rd Constitutional Amendment Act, 1992 inserted Part IX and the 11th Schedule to constitutionalize Panchayati Raj institutions.',
      sourceTag: 'WBCS Polity PYP',
    ),
    ExamQuestion(
      id: 'q-wbcs-5',
      examSlug: 'wbcs-prelims',
      sectionName: 'Math & Reasoning',
      topic: 'Time & Distance',
      format: 'numerical',
      difficulty: 'moderate',
      questionBn:
          'একটি ট্রেন ১৫ সেকেন্ডে ১২০ মিটার দীর্ঘ একটি প্ল্যাটফর্ম এবং ৯ সেকেন্ডে একটি খুঁটি অতিক্রম করে। ট্রেনটির গতিবেগ ঘণ্টায় কত কিমি?',
      questionEn:
          'A train crosses a 120 m platform in 15 sec and a pole in 9 sec. Find the speed of the train in km/hr.',
      optionsBn: ['৬০ কিমি/ঘণ্টা', '৭২ কিমি/ঘণ্টা', '৮০ কিমি/ঘণ্টা', '৬৪ কিমি/ঘণ্টা'],
      optionsEn: ['60 km/hr', '72 km/hr', '80 km/hr', '64 km/hr'],
      correctIndex: 1,
      explanationBn:
          'প্ল্যাটফর্ম অতিক্রম করতে অতিরিক্ত সময় = (১৫ - ৯) = ৬ সেকেন্ড। গতিবেগ = ১২০ / ৬ = ২০ মি/সে। কিমি/ঘণ্টায় নিতে ২০ × (১৮/৫) = ৭২ কিমি/ঘণ্টা।',
      explanationEn:
          'Extra time for 120 m platform = 15 - 9 = 6 sec. Speed = 120 / 6 = 20 m/s = 20 × (18/5) = 72 km/hr.',
      sourceTag: 'WBPSC Arithmetic Shortcut',
    ),
    ExamQuestion(
      id: 'q-wbcs-6',
      examSlug: 'wbcs-prelims',
      sectionName: 'English',
      topic: 'Idioms & Phrases',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'বাক্যাংশের সঠিক অর্থ নির্বাচন করুন: "To burn the midnight oil"',
      questionEn: 'Choose the exact meaning of the idiom: "To burn the midnight oil"',
      optionsBn: [
        'অকারণে অর্থ অপচয় করা',
        'গভীর রাত পর্যন্ত পরিশ্রম করে পড়া বা কাজ করা',
        'গোপন তথ্য ফাঁস করা',
        'হঠাৎ রেগে যাওয়া'
      ],
      optionsEn: [
        'To waste money carelessly',
        'To work or study late into the night',
        'To reveal a secret',
        'To lose temper suddenly'
      ],
      correctIndex: 1,
      explanationBn:
          '"To burn the midnight oil" বলতে বোঝায় রাত জেগে নিষ্ঠার সাথে পড়াশোনা বা কাজ করা।',
      explanationEn:
          'The idiom "to burn the midnight oil" means to read or work late into the night.',
      sourceTag: 'WBCS & Clerkship English',
    ),
  ];

  static const List<ExamQuestion> wbpQuestions = [
    ExamQuestion(
      id: 'q-wbp-1',
      examSlug: 'wbp-constable',
      sectionName: 'General Awareness',
      topic: 'West Bengal Police & State GK',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'পশ্চিমবঙ্গের জলপাইগুড়িতে কলকাতা হাইকোর্টের স্থায়ী সার্কিট বেঞ্চ কোন সালে উদ্বোধন হয়?',
      questionEn: 'In which year was the Jalpaiguri Circuit Bench of the Calcutta High Court inaugurated?',
      optionsBn: ['২০১৫', '২০১৯', '২০২১', '২০১২'],
      optionsEn: ['2015', '2019', '2021', '2012'],
      correctIndex: 1,
      explanationBn:
          '২০১৯ সালের মার্চ মাসে উত্তরবঙ্গের মানুষের সুবিধার্থে জলপাইগুড়িতে কলকাতা হাইকোর্টের স্থায়ী সার্কিট বেঞ্চের উদ্বোধন হয়।',
      explanationEn:
          'The Jalpaiguri Circuit Bench of the Calcutta High Court was inaugurated in March 2019 for North Bengal.',
      sourceTag: 'WBPRB Constable Standard',
    ),
    ExamQuestion(
      id: 'q-wbp-2',
      examSlug: 'wbp-constable',
      sectionName: 'Mathematics',
      topic: 'Profit & Loss',
      format: 'numerical',
      difficulty: 'moderate',
      questionBn: 'একজন বিক্রেতা একটি বই ২৫০ টাকায় কিনে ৩০০ টাকায় বিক্রি করলে তার শতকরা কত লাভ হবে?',
      questionEn: 'If a shopkeeper buys a book for Rs. 250 and sells it for Rs. 300, what is his profit percentage?',
      optionsBn: ['১৫%', '২০%', '২৫%', '১৮%'],
      optionsEn: ['15%', '20%', '25%', '18%'],
      correctIndex: 1,
      explanationBn: 'লাভ = ৩০০ - ২৫০ = ৫০ টাকা। শতকরা লাভ = (৫০ / ২৫০) × ১০০ = ২০%।',
      explanationEn: 'Profit = 300 - 250 = Rs. 50. Profit % = (50 / 250) × 100 = 20%.',
      sourceTag: 'WBP Constable PYP Pattern',
    ),
    ExamQuestion(
      id: 'q-wbp-3',
      examSlug: 'wbp-constable',
      sectionName: 'Reasoning',
      topic: 'Coding & Series',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'নিচের সংখ্যা শ্রেণিতে প্রশ্নবোধক চিহ্নের (?) স্থানে কী বসবে: ৩, ৭, ১৫, ৩১, ৬৩, ?',
      questionEn: 'Find the missing number in the series: 3, 7, 15, 31, 63, ?',
      optionsBn: ['১২৫', '১২৭', '১২৯', '১১৭'],
      optionsEn: ['125', '127', '129', '117'],
      correctIndex: 1,
      explanationBn: 'নিয়ম: (× ২ + ১)। অর্থাৎ ৬৩ × ২ + ১ = ১২৭।',
      explanationEn: 'Pattern: (previous × 2 + 1). Thus, 63 × 2 + 1 = 127.',
      sourceTag: 'WBP Constable & SI Reasoning',
    ),
    ExamQuestion(
      id: 'q-wbp-4',
      examSlug: 'wbp-constable',
      sectionName: 'General Awareness',
      topic: 'Indian Constitution',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'ভারতের সংবিধানের কোন ধারায় \'অস্পৃশ্যতা দূরীকরণ\' (Abolition of Untouchability) বর্ণিত আছে?',
      questionEn: 'Which Article of the Indian Constitution deals with the Abolition of Untouchability?',
      optionsBn: ['ধারা ১৪', 'ধারা ১৭', 'ধারা ১৯', 'ধারা ২১'],
      optionsEn: ['Article 14', 'Article 17', 'Article 19', 'Article 21'],
      correctIndex: 1,
      explanationBn: 'সংবিধানের মৌলিক অধিকারের অংশে ১৭ নম্বর ধারায় যেকোনো ধরনের অস্পৃশ্যতা নিষিদ্ধ করা হয়েছে।',
      explanationEn: 'Article 17 under Fundamental Rights abolishes untouchability and forbids its practice in any form.',
      sourceTag: 'WBP SI & Constable GK',
    ),
  ];

  static const List<ExamQuestion> foodSiQuestions = [
    ExamQuestion(
      id: 'q-food-1',
      examSlug: 'wbpsc-food-si',
      sectionName: 'General Studies',
      topic: 'Science & Nutrition',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'নিচের কোন ভিটামিনটি জলে দ্রবণীয় (Water-soluble vitamin)?',
      questionEn: 'Which of the following vitamins is water-soluble?',
      optionsBn: ['ভিটামিন A', 'ভিটামিন D', 'ভিটামিন C', 'ভিটামিন K'],
      optionsEn: ['Vitamin A', 'Vitamin D', 'Vitamin C', 'Vitamin K'],
      correctIndex: 2,
      explanationBn: 'ভিটামিন B-কমপ্লেক্স এবং ভিটামিন C জলে দ্রবণীয়; অপরদিকে A, D, E, K ফ্যাটে দ্রবণীয়।',
      explanationEn: 'Vitamins B-complex and C are water-soluble, while A, D, E, and K are fat-soluble.',
      sourceTag: 'WBPSC Food SI 2024 Pattern',
    ),
    ExamQuestion(
      id: 'q-food-2',
      examSlug: 'wbpsc-food-si',
      sectionName: 'Arithmetic',
      topic: 'Ratio & Mixture',
      format: 'numerical',
      difficulty: 'moderate',
      questionBn: '৬০ লিটার দুধ ও জলের মিশ্রণে দুধ ও জলের অনুপাত ২ : ১। মিশ্রণটিতে আরও কত লিটার জল মেশালে অনুপাত ১ : ২ হবে?',
      questionEn: 'In 60 litres of milk and water mixture, the ratio is 2:1. How many litres of water must be added to make the ratio 1:2?',
      optionsBn: ['৪০ লিটার', '৬০ লিটার', '৩০ লিটার', '৫০ লিটার'],
      optionsEn: ['40 litres', '60 litres', '30 litres', '50 litres'],
      correctIndex: 1,
      explanationBn: 'প্রাথমিক দুধ = ৪০ লিটার, জল = ২০ লিটার। নতুন অনুপাত ১:২ হতে গেলে দুধ ৪০ লিটারের বিপরীতে জল ৮০ লিটার হতে হবে। অর্থাৎ অতিরিক্ত জল = ৮০ - ২০ = ৬০ লিটার।',
      explanationEn: 'Initial milk = 40 L, water = 20 L. For a 1:2 ratio with 40 L milk, water must be 80 L. Added water = 80 - 20 = 60 litres.',
      sourceTag: 'WBPSC Food SI Arithmetic',
    ),
    ExamQuestion(
      id: 'q-food-3',
      examSlug: 'wbpsc-food-si',
      sectionName: 'General Studies',
      topic: 'Indian Geography',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'পশ্চিমবঙ্গের কোন জাতীয় উদ্যান \'একশৃঙ্গ গণ্ডার\' (One-horned Rhinoceros)-এর জন্য বিখ্যাত?',
      questionEn: 'Which National Park in West Bengal is famous for the Indian One-horned Rhinoceros?',
      optionsBn: ['বক্সা জাতীয় উদ্যান', 'জলদাপাড়া জাতীয় উদ্যান', 'সিঙ্গালীলা জাতীয় উদ্যান', 'নেওড়া ভ্যালি'],
      optionsEn: ['Buxa National Park', 'Jaldapara National Park', 'Singalila National Park', 'Neora Valley'],
      correctIndex: 1,
      explanationBn: 'আলিপুরদুয়ার জেলার জলদাপাড়া জাতীয় উদ্যান একশৃঙ্গ গণ্ডারের অন্যতম প্রধান আবাসস্থল।',
      explanationEn: 'Jaldapara National Park in Alipurduar district is renowned for protecting the Indian one-horned rhinoceros.',
      sourceTag: 'WBPSC Food SI Official GK',
    ),
  ];

  static const List<ExamQuestion> clerkshipQuestions = [
    ExamQuestion(
      id: 'q-clk-1',
      examSlug: 'wbpsc-clerkship',
      sectionName: 'English',
      topic: 'Appropriate Preposition',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'শূন্যস্থানে সঠিক Preposition বসান: "He is confident ______ his success in the Clerkship exam."',
      questionEn: 'Fill in the blank with the correct preposition: "He is confident ______ his success in the Clerkship exam."',
      optionsBn: ['for', 'of', 'with', 'about'],
      optionsEn: ['for', 'of', 'with', 'about'],
      correctIndex: 1,
      explanationBn: 'ব্যাকরণ অনুযায়ী "confident" শব্দের পর নির্দিষ্ট অর্থে "of" ব্যবহৃত হয় (confident of success)।',
      explanationEn: 'The adjective "confident" takes the fixed preposition "of" before a noun/gerund.',
      sourceTag: 'WBPSC Clerkship Part-I Standard',
    ),
    ExamQuestion(
      id: 'q-clk-2',
      examSlug: 'wbpsc-clerkship',
      sectionName: 'General Studies',
      topic: 'Bengal Culture & Literature',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: '\'বর্ণপরিচয়\' গ্রন্থটি প্রথম কোন সালে প্রকাশিত হয়েছিল?',
      questionEn: 'In which year was Ishwar Chandra Vidyasagar\'s "Barnaparichay" first published?',
      optionsBn: ['১৮৫৫', '১৮৫০', '১৮৫৭', '১৮৬০'],
      optionsEn: ['1855', '1850', '1857', '1860'],
      correctIndex: 0,
      explanationBn: 'ঈশ্বরচন্দ্র বিদ্যাসাগর ১৮৫৫ সালের এপ্রিল মাসে বাংলা শিশুশিক্ষার আদর্শ গ্রন্থ \'বর্ণপরিচয়\' প্রকাশ করেন।',
      explanationEn: 'Vidyasagar published "Barnaparichay" in April 1855.',
      sourceTag: 'WBPSC Clerkship GS Pattern',
    ),
    ExamQuestion(
      id: 'q-clk-3',
      examSlug: 'wbpsc-clerkship',
      sectionName: 'Arithmetic',
      topic: 'Time & Work',
      format: 'numerical',
      difficulty: 'moderate',
      questionBn: 'A একটি কাজ ১০ দিনে এবং B ওই কাজ ১৫ দিনে করতে পারে। দুজনে একসঙ্গে কাজটি কত দিনে শেষ করবে?',
      questionEn: 'A can finish a work in 10 days and B in 15 days. In how many days can they complete it together?',
      optionsBn: ['৫ দিন', '৬ দিন', '৮ দিন', '১২ দিন'],
      optionsEn: ['5 days', '6 days', '8 days', '12 days'],
      correctIndex: 1,
      explanationBn: 'শর্টকাট সূত্র: (১০ × ১৫) / (১০ + ১৫) = ১৫০ / ২৫ = ৬ দিন।',
      explanationEn: 'Shortcut: (10 × 15) / (10 + 15) = 150 / 25 = 6 days.',
      sourceTag: 'WBPSC Clerkship Arithmetic',
    ),
  ];

  static const List<ExamQuestion> anmGnmQuestions = [
    ExamQuestion(
      id: 'q-anm-1',
      examSlug: 'anm-gnm',
      sectionName: 'Life Science',
      topic: 'Human Physiology & Blood',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'মানবদেহের কোন অঙ্গে \'ইনসুলিন\' (Insulin) হরমোন ক্ষরিত হয়?',
      questionEn: 'Which organ in the human body secretes the hormone Insulin?',
      optionsBn: [
        'যকৃৎ (Liver)',
        'অগ্ন্যাশয়ের বিটা কোষ (Beta cells of Pancreas)',
        'পিটুইটারি গ্রন্থি (Pituitary gland)',
        'থাইরয়েড গ্রন্থি (Thyroid gland)'
      ],
      optionsEn: [
        'Liver',
        'Beta cells of Pancreas (Islets of Langerhans)',
        'Pituitary gland',
        'Thyroid gland'
      ],
      correctIndex: 1,
      explanationBn:
          'অগ্ন্যাশয়ের আইলেটস অফ ল্যাঙ্গারহ্যান্সের বিটা (β) কোষ থেকে ইনসুলিন ক্ষরিত হয়, যা রক্তে শর্করার মাত্রা নিয়ন্ত্রণ করে।',
      explanationEn:
          'Insulin is secreted by the beta cells of the Islets of Langerhans in the pancreas to regulate blood glucose.',
      sourceTag: 'WBJEEB ANM/GNM Life Science (Cat-1)',
    ),
    ExamQuestion(
      id: 'q-anm-2',
      examSlug: 'anm-gnm',
      sectionName: 'Life Science',
      topic: 'Cell Division & Genetics',
      format: 'multi_statement',
      difficulty: 'moderate',
      questionBn:
          'মাইটোসিস কোষ বিভাজন সম্পর্কে সঠিক বিবৃতিগুলি নির্বাচন করুন (Category-2 Pattern):\n১. এটিকে সমবিভাজন (Equational division) বলা হয়।\n২. এর অ্যানাফেজ দশায় ক্রোমোজোমীয় চলন দেখা যায়।',
      questionEn:
          'Select the correct statements about Mitosis cell division (Category-2 Pattern):\n1. It is called equational division.\n2. Chromosomal movement towards poles occurs during Anaphase.',
      optionsBn: ['কেবল ১', 'কেবল ২', '১ এবং ২ উভয়ই', 'কোনোটিই নয়'],
      optionsEn: ['1 only', '2 only', 'Both 1 and 2', 'Neither 1 nor 2'],
      correctIndex: 2,
      explanationBn:
          'মাইটোসিসে অপত্য কোষের ক্রোমোজোম সংখ্যা মাতৃকোষের সমান থাকে (সমবিভাজন) এবং অ্যানাফেজ দশায় অপত্য ক্রোমোজোম মেরুর দিকে অগ্রসর হয়।',
      explanationEn:
          'Mitosis preserves chromosome number (equational division), and sister chromatids separate toward opposite poles during Anaphase.',
      sourceTag: 'WBJEEB ANM/GNM Cat-2 Standard',
    ),
    ExamQuestion(
      id: 'q-anm-3',
      examSlug: 'anm-gnm',
      sectionName: 'Physical Science',
      topic: 'Electricity & Units',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'বৈদ্যুতিক রোধের (Electrical Resistance) এস.আই (SI) একক কী?',
      questionEn: 'What is the SI unit of Electrical Resistance?',
      optionsBn: ['ভোল্ট (Volt)', 'অ্যাম্পিয়ার (Ampere)', 'ওহম (Ohm)', 'ওয়াট (Watt)'],
      optionsEn: ['Volt', 'Ampere', 'Ohm', 'Watt'],
      correctIndex: 2,
      explanationBn: 'ওহমের সূত্র (V = IR) অনুযায়ী রোধের SI একক হলো ওহম (Ω)।',
      explanationEn: 'By Ohm\'s Law (V = IR), the SI unit of electrical resistance is the Ohm (Ω).',
      sourceTag: 'WBJEEB ANM/GNM Physical Science',
    ),
    ExamQuestion(
      id: 'q-anm-4',
      examSlug: 'anm-gnm',
      sectionName: 'General Knowledge',
      topic: 'Public Health & Nursing GK',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'BCG টিকা (Vaccine) কোন রোগ প্রতিরোধের জন্য শিশুদের দেওয়া হয়?',
      questionEn: 'The BCG vaccine is administered to protect against which disease?',
      optionsBn: ['পোলিও (Polio)', 'যক্ষ্মা (Tuberculosis)', 'টাইফয়েড (Typhoid)', 'হেপাটাইটিস-বি'],
      optionsEn: ['Polio', 'Tuberculosis', 'Typhoid', 'Hepatitis B'],
      correctIndex: 1,
      explanationBn: 'BCG (Bacillus Calmette–Guérin) টিকা যক্ষ্মা (TB) রোগ প্রতিরোধে ব্যবহৃত হয়।',
      explanationEn: 'The BCG (Bacillus Calmette–Guérin) vaccine provides protection against Tuberculosis (TB).',
      sourceTag: 'ANM & GNM Health Awareness GK',
    ),
    ExamQuestion(
      id: 'q-anm-5',
      examSlug: 'anm-gnm',
      sectionName: 'Mathematics',
      topic: 'Simple Interest',
      format: 'numerical',
      difficulty: 'moderate',
      questionBn: 'বার্ষিক ৫% সরল সুদের হারে ২,০০০ টাকার ৩ বছরের সুদ কত হবে?',
      questionEn: 'Find the simple interest on Rs. 2,000 for 3 years at 5% per annum.',
      optionsBn: ['২৫০ টাকা', '৩০০ টাকা', '৩৫০ টাকা', '৪০০ টাকা'],
      optionsEn: ['Rs. 250', 'Rs. 300', 'Rs. 350', 'Rs. 400'],
      correctIndex: 1,
      explanationBn: 'সূত্র: SI = (P × T × R) / 100 = (২০০০ × ৩ × ৫) / ১০০ = ৩০০ টাকা।',
      explanationEn: 'Formula: SI = (P × T × R) / 100 = (2000 × 3 × 5) / 100 = Rs. 300.',
      sourceTag: 'ANM/GNM Madhyamik Math',
    ),
  ];

  static const List<ExamQuestion> wbSpecialQuestions = [
    ExamQuestion(
      id: 'q-wbgk-1',
      examSlug: 'wb-special-gk',
      sectionName: 'WB Districts',
      topic: 'Administrative History',
      format: 'multi_statement',
      difficulty: 'moderate',
      questionBn:
          'পশ্চিমবঙ্গের জেলা পুনর্গঠন সম্পর্কে নিচের কোন বিবৃতিগুলি সঠিক?\n১. কালিম্পং ২০১৭ সালে দার্জিলিং থেকে পৃথক হয়ে নতুন জেলা হয়।\n২. বর্তমানে পশ্চিমবঙ্গে মোট ২৩টি জেলা রয়েছে।',
      questionEn:
          'Which statements about West Bengal district reorganization are correct?\n1. Kalimpong became a separate district from Darjeeling in 2017.\n2. Currently West Bengal has 23 administrative districts.',
      optionsBn: ['কেবল ১', 'কেবল ২', '১ এবং ২ উভয়ই', 'কোনোটিই নয়'],
      optionsEn: ['1 only', '2 only', 'Both 1 and 2', 'Neither 1 nor 2'],
      correctIndex: 2,
      explanationBn: '২০১৭ সালের ১৪ ফেব্রুয়ারি কালিম্পং পশ্চিমবঙ্গের ২১তম জেলা হয় এবং পরবর্তীকালে ঝাড়গ্রাম ও পশ্চিম বর্ধমান মিলিয়ে মোট ২৩টি জেলা গঠিত হয়।',
      explanationEn: 'Kalimpong became WB\'s 21st district in Feb 2017; along with Jhargram and Paschim Bardhaman, WB currently has 23 districts.',
      sourceTag: 'WB Special Atlas',
    ),
    ExamQuestion(
      id: 'q-wbgk-2',
      examSlug: 'wb-special-gk',
      sectionName: 'WB Schemes',
      topic: 'Social Welfare Schemes',
      format: 'mcq',
      difficulty: 'moderate',
      questionBn: 'পশ্চিমবঙ্গ সরকারের কোন প্রকল্প জাতিসংঘের (UN) মর্যাদাপূর্ণ পাবলিক সার্ভিস পুরস্কার (২০১৭) লাভ করেছিল?',
      questionEn: 'Which West Bengal Government scheme won the prestigious UN Public Service Award in 2017?',
      optionsBn: ['সবুজ সাথী', 'কন্যাশ্রী প্রকল্প', 'রূপশ্রী প্রকল্প', 'স্বাস্থ্য সাথী'],
      optionsEn: ['Sabooj Sathi', 'Kanyashree Prakalpa', 'Rupashree Prakalpa', 'Swasthya Sathi'],
      correctIndex: 1,
      explanationBn: '২০১৭ সালে নেদারল্যান্ডসের হেগে অনুষ্ঠিত অনুষ্ঠানে \'কন্যাশ্রী প্রকল্প\' প্রথম স্থান অর্জন করে UN Public Service Award লাভ করে।',
      explanationEn: 'Kanyashree Prakalpa won First Place at the UN Public Service Awards in 2017.',
      sourceTag: 'WB Govt Schemes GK',
    ),
  ];

  static const List<ExamQuestion> tetQuestions = [
    ExamQuestion(
      id: 'q-tet-1',
      examSlug: 'wb-primary-tet',
      sectionName: 'CDP',
      topic: 'Vygotsky Constructivism',
      format: 'pedagogy',
      difficulty: 'moderate',
      questionBn:
          'ভাইগটস্কির সামাজিক নির্মিতিবাদ তত্ত্ব অনুযায়ী, শিক্ষক যখন শিক্ষার্থীকে সামান্য সাহায্য করে সমস্যা সমাধানে সহায়তা করেন, তখন তাকে কী বলা হয়?',
      questionEn:
          'According to Vygotsky\'s socio-cultural theory, temporary tailored support given by a teacher to a learner is called:',
      optionsBn: ['অ্যাসিমিলেশন', 'স্ক্যাফোল্ডিং (Scaffolding)', 'কন্ডিশনিং', 'রিইনফোর্সমেন্ট'],
      optionsEn: ['Assimilation', 'Scaffolding', 'Conditioning', 'Reinforcement'],
      correctIndex: 1,
      explanationBn:
          'শিক্ষার্থীর ZPD (Zone of Proximal Development)-এর মধ্যে শিক্ষকের সাময়িক সহায়তাই হলো স্ক্যাফোল্ডিং।',
      explanationEn:
          'Temporary guidance tailored within the learner\'s ZPD is known as Scaffolding.',
      sourceTag: 'WBBPE Primary TET 2023 Pattern',
    ),
    ExamQuestion(
      id: 'q-tet-2',
      examSlug: 'wb-primary-tet',
      sectionName: 'EVS',
      topic: 'Sundarbans Biosphere',
      format: 'multi_statement',
      difficulty: 'moderate',
      questionBn:
          'সুন্দরবন সম্পর্কে কোন বিবৃতিগুলি সঠিক?\n১. সুন্দরবনের ম্যানগ্রোভ উদ্ভিদে শ্বাসমূল (Pneumatophores) দেখা যায়।\n২. এটি একটি রামসার জলাভূমি (Ramsar Site)।',
      questionEn:
          'Which statements about the Sundarbans are correct?\n1. Mangrove trees here possess breathing roots (pneumatophores).\n2. It is a designated Ramsar Wetland Site.',
      optionsBn: ['কেবল ১', 'কেবল ২', '১ এবং ২ উভয়ই', 'কোনোটিই নয়'],
      optionsEn: ['1 only', '2 only', 'Both 1 and 2', 'Neither 1 nor 2'],
      correctIndex: 2,
      explanationBn:
          'লবণাক্ত ও কাদামাটিতে অক্সিজেন গ্রহণের জন্য সুন্দরী, গরান ইত্যাদি ম্যানগ্রোভ গাছে শ্বাসমূল থাকে এবং ২০১৯ সালে সুন্দরবন ভারতের বৃহত্তম রামসার সাইট হিসেবে স্বীকৃতি পায়।',
      explanationEn:
          'Mangroves develop pneumatophores for respiration in saline mud, and Sundarban Wetland was designated a Ramsar Site in 2019.',
      sourceTag: 'WBBPE EVS Standard',
    ),
  ];

  static final List<MockTestSummary> mockTests = [
    const MockTestSummary(
      id: 'mock-wbcs-04',
      examSlug: 'wbcs-prelims',
      badge: 'WBCS Prelims',
      title: 'WBCS Prelims Official Pattern Mock 04',
      testType: 'full_mock',
      totalQuestions: 200,
      durationMinutes: 150,
      positiveMarks: 1.0,
      negativeMarks: 0.33,
      estimatedCutoff: 132.0,
      questions: wbcsQuestions,
    ),
    const MockTestSummary(
      id: 'pyp-wbcs-2023',
      examSlug: 'wbcs-prelims',
      badge: 'WBCS • PYQ 2022–24',
      title: 'WBCS Prelims 2022–24 Solved PYQ Set',
      testType: 'pyp',
      totalQuestions: 200,
      durationMinutes: 150,
      positiveMarks: 1.0,
      negativeMarks: 0.33,
      estimatedCutoff: 128.0,
      questions: WbPyqBank.wbcsPyqQuestions,
    ),
    const MockTestSummary(
      id: 'mock-wbp-08',
      examSlug: 'wbp-constable',
      badge: 'WBP Police',
      title: 'WBP Constable & SI Practice Set 08',
      testType: 'full_mock',
      totalQuestions: 100,
      durationMinutes: 60,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 58.0,
      questions: wbpQuestions,
    ),
    const MockTestSummary(
      id: 'pyp-wbp-2021',
      examSlug: 'wbp-constable',
      badge: 'WBP • PYQ 2021',
      title: 'WBP Constable & SI Solved PYQ Paper (GK, Math, Reasoning)',
      testType: 'pyp',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 60.0,
      questions: WbPyqBank.wbpPyqQuestions,
    ),
    const MockTestSummary(
      id: 'mock-food-01',
      examSlug: 'wbpsc-food-si',
      badge: 'Food SI Mock',
      title: 'WBPSC Food SI Official Pattern Mock 01',
      testType: 'full_mock',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 74.0,
      questions: foodSiQuestions,
    ),
    const MockTestSummary(
      id: 'pyp-foodsi-2024',
      examSlug: 'wbpsc-food-si',
      badge: 'Food SI • PYQ',
      title: 'WBPSC Food SI 2019–24 Arithmetic & GS Solved Paper',
      testType: 'pyp',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 74.5,
      questions: WbPyqBank.foodSiPyqQuestions,
    ),
    const MockTestSummary(
      id: 'mock-tet-cdp',
      examSlug: 'wb-primary-tet',
      badge: 'Primary TET',
      title: 'WB Primary TET CDP & EVS Official Set',
      testType: 'full_mock',
      totalQuestions: 150,
      durationMinutes: 150,
      positiveMarks: 1.0,
      negativeMarks: 0.0,
      estimatedCutoff: 90.0,
      questions: tetQuestions,
    ),
    const MockTestSummary(
      id: 'pyp-tet-2023',
      examSlug: 'wb-primary-tet',
      badge: 'Primary TET • PYQ',
      title: 'WB Primary TET 2022–23 CDP & EVS Solved PYQ Set',
      testType: 'pyp',
      totalQuestions: 150,
      durationMinutes: 150,
      positiveMarks: 1.0,
      negativeMarks: 0.0,
      estimatedCutoff: 90.0,
      questions: WbPyqBank.tetPyqQuestions,
    ),
    const MockTestSummary(
      id: 'mock-clerkship-01',
      examSlug: 'wbpsc-clerkship',
      badge: 'Clerkship Part-I',
      title: 'WBPSC Clerkship Part-I Full Pattern Mock',
      testType: 'full_mock',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 67.5,
      questions: clerkshipQuestions,
    ),
    const MockTestSummary(
      id: 'pyp-clerkship-2024',
      examSlug: 'wbpsc-clerkship',
      badge: 'Clerkship • PYQ 2024',
      title: 'WBPSC Clerkship 2024 Shift-1 Solved PYQ Paper',
      testType: 'pyp',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 68.0,
      questions: WbPyqBank.clerkshipPyqQuestions,
    ),
    const MockTestSummary(
      id: 'mock-anm-gnm-01',
      examSlug: 'anm-gnm',
      badge: 'WBJEEB ANM & GNM',
      title: 'ANM & GNM Official Pattern Mock 01 (Cat 1 & 2)',
      testType: 'full_mock',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 62.0,
      questions: anmGnmQuestions,
    ),
    const MockTestSummary(
      id: 'pyp-anm-gnm-2023',
      examSlug: 'anm-gnm',
      badge: 'ANM & GNM • PYQ 2023',
      title: 'WBJEEB ANM & GNM 2023 Life Science & Reasoning PYQ',
      testType: 'pyp',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 60.0,
      questions: WbPyqBank.anmGnmPyqQuestions,
    ),
    const MockTestSummary(
      id: 'mock-wbgk-atlas',
      examSlug: 'wb-special-gk',
      badge: 'WB Special GK',
      title: '23 WB Districts, Rivers & Govt Schemes',
      testType: 'sectional',
      totalQuestions: 50,
      durationMinutes: 35,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 34.0,
      questions: wbSpecialQuestions,
    ),
    MockTestSummary(
      id: 'mock-math-reasoning-sprint',
      examSlug: 'wbcs-prelims',
      badge: 'Math & Reasoning PYQ',
      title: 'WBCS, WBP & Food SI Arithmetic + Reasoning Sprint',
      testType: 'sectional',
      totalQuestions: 50,
      durationMinutes: 45,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 35.0,
      questions: [
        ...WbPyqBank.foodSiPyqQuestions.where((q) => q.sectionName == 'Arithmetic'),
        ...WbPyqBank.wbpPyqQuestions.where((q) => q.sectionName == 'Mathematics' || q.sectionName == 'Reasoning'),
        ...WbPyqBank.wbcsPyqQuestions.where((q) => q.sectionName == 'Reasoning'),
      ],
    ),
  ];

  /// Descriptive Writing Guides + Timed Mock Prompts (Clerkship Part-II, WBCS Mains, WBP SI)
  static const List<DescriptivePrompt> descriptivePrompts = [
    DescriptivePrompt(
      id: 'desc-report-1',
      examTag: 'WBPSC Clerkship Part-II / WBCS Mains',
      typeLabel: 'Report Writing',
      title: 'Awareness Camp on Dengue Prevention in Your Locality',
      maxMarks: 20,
      durationMinutes: 20,
      wordLimitHint: '150 – 200 Words',
      promptText:
          'Write a newspaper report (within 150–200 words) on a "Dengue Awareness & Mosquito Larva Control Drive" organized jointly by your local municipality and youth volunteers.',
      formatChecklist:
          '1. Crisp Title / Headline (Capitalized, no full stop)\n'
          '2. By-line & Dateline: "By a Staff Reporter | Kolkata, Dec 17:"\n'
          '3. Para 1 (Lead): What happened, Where, When, Who organized\n'
          '4. Para 2 (Body): Key activities (fogging, stagnant water check, leaflet distribution)\n'
          '5. Para 3 (Closing): Citizen response & official appeal\n'
          '• Avoid "I / We" (use neutral third-person past tense).',
      modelAnswer:
          'Municipal Youth Drive Tackles Dengue Threat Across Ward 14\n\n'
          'By a Staff Reporter | Siliguri, Dec 17: A comprehensive dengue awareness and vector-control campaign was organized across Ward 14 on Wednesday morning by the local civic body in collaboration with fifty youth volunteers.\n\n'
          'Armed with posters and bilingual leaflets, teams inspected residential courtyards, drains, and construction sites to identify stagnant water pockets where Aedes mosquitoes breed. Municipal health workers carried out targeted larvicide spraying and distributed ORS packets alongside symptom checklists at local schools and markets.\n\n'
          'Addressing residents, the ward health officer urged households to drain flower pots and overhead tanks weekly. Over 600 families participated in the door-to-door drive, setting a practical model for community-led seasonal disease prevention.',
    ),
    DescriptivePrompt(
      id: 'desc-precis-1',
      examTag: 'WBPSC Clerkship Part-II (Bengali)',
      typeLabel: 'Précis (সারাংশ)',
      title: 'বাংলার নদী ও পরিবেশ সংরক্ষণের সারাংশ লিখন',
      maxMarks: 15,
      durationMinutes: 15,
      wordLimitHint: 'মূল অনুচ্ছেদের ১/৩ অংশ (~৪০-৫০ শব্দ)',
      promptText:
          'নিচের অনুচ্ছেদটির একটি উপযুক্ত শিরোনাম দিয়ে এক-তৃতীয়াংশ শব্দে সারাংশ (Précis) লিখুন:\n\n'
          '"পশ্চিমবঙ্গের অর্থনীতি ও কৃষিব্যবস্থা চিরকালই নদীর ওপর নির্ভরশীল। গঙ্গা, তিস্তা, দামোদর ও ময়ূরাক্ষীর মতো নদীগুলি পলি সঞ্চয় করে উর্বর সমভূমি সৃষ্টি করেছে। কিন্তু সাম্প্রতিক কালে অপরিকল্পিত বাঁধ, বালি উত্তোলন ও কলকারখানার বর্জ্য জলে মিশে নদীগুলি ক্রমশ নাব্যতা হারাচ্ছে। নদী বাঁচাতে না পারলে ভবিষ্যতে পানীয় জলের সংকট ও কৃষি উৎপাদন ব্যাহত হওয়া অনিবার্য। তাই নদী দূষণ রোধ ও নিয়মিত ড্রেজিং করা আজ সময়ের দাবি।"',
      formatChecklist:
          '১. শিরোনাম (Title): ছোট ও মূল ভাবের সাথে সামঞ্জস্যপূর্ণ (যেমন: "বাংলার নদী সংরক্ষণের গুরুত্ব")।\n'
          '২. শব্দসীমা: মূল অনুচ্ছেদের ঠিক ১/৩ অংশ (প্রায় ৩৫-৪৫ শব্দ)।\n'
          '৩. নিজের ভাষায় লিখুন — মূল লাইন হুবহু কপি করবেন না।\n'
          '৪. অপ্রয়োজনীয় উদাহরণ (সব নদীর নাম) বাদ দিয়ে মূল কথা সংক্ষেপে আনুন।',
      modelAnswer:
          'শিরোনাম: বাংলার নদী ও কৃষি রক্ষায় সংরক্ষণের প্রয়োজনীয়তা\n\n'
          'বাংলার কৃষি ও অর্থনীতি নদীনির্ভর। কিন্তু দূষণ, অবৈধ বালি উত্তোলন ও অপরিকল্পিত ব্যবস্থাপনার ফলে নদীগুলি নাব্যতা হারাচ্ছে, যা জলসংকট ও খাদ্যনিরাপত্তার জন্য বিপজ্জনক। তাই ভবিষ্যৎ সুরক্ষিত রাখতে অবিলম্বে নদী দূষণ রোধ ও নিয়মিত সংস্কার জরুরি।',
    ),
    DescriptivePrompt(
      id: 'desc-trans-1',
      examTag: 'WBCS Mains / Clerkship Part-II',
      typeLabel: 'Translation',
      title: 'Bengali to English Official Passage Translation',
      maxMarks: 15,
      durationMinutes: 15,
      wordLimitHint: 'Exact Meaning & Formal Tone',
      promptText:
          'Translate the following passage into natural formal English:\n\n'
          '"পরিশ্রম ছাড়া জীবনে কোনো বড় সাফল্য অর্জন করা যায় না। যে ছাত্র প্রতিদিন নিয়মিত অনুশীলন করে এবং সময়ের সদ্ব্যবহার করে, কঠিন প্রতিযোগিতামূলক পরীক্ষাতেও সে সাফল্য লাভ করে।"',
      formatChecklist:
          '1. Translate meaning & tense accurately, not word-by-word literal grammar.\n'
          '2. Use formal vocabulary ("competitive examinations", "diligent practice", "judicious use of time").\n'
          '3. Keep punctuation clean and check subject-verb agreement.',
      modelAnswer:
          'No great success in life can be achieved without hard work. A student who practises regularly every day and makes judicious use of time attains success even in tough competitive examinations.',
    ),
  ];

  /// Chapter-Wise Math Shortcut Formulas & Exam Pattern Analysis
  static const List<MathShortcutChapter> mathChapters = [
    MathShortcutChapter(
      id: 'math-pct',
      chapterTitleBn: 'শতকরা (Percentage)',
      chapterTitleEn: 'Percentage & Successive Change',
      examPatternNote:
          'Food SI, WBP ও Clerkship-এ দ্রব্যমূল্য বৃদ্ধি/হ্রাস, পরীক্ষার পাশ-ফেল নম্বর এবং জনসংখ্যা বৃদ্ধি থেকে ২-৩টি প্রশ্ন আসে।',
      shortcuts: [
        'মূল্য r% বাড়লে খরচ একই রাখতে ব্যবহার কমাতে হবে = [r / (100 + r)] × 100%',
        'পরপর x% ও y% পরিবর্তনের মোট প্রভাব = x + y + (xy / 100)%',
        '1/4 = 25%, 1/5 = 20%, 1/6 = 16⅔%, 1/8 = 12.5%, 1/9 = 11⅑% মুখস্থ রাখুন (ভগ্নাংশ পদ্ধতিতে ৫ সেকেন্ডে অঙ্ক হয়)।',
      ],
      repeatedExample:
          'Repeated Pattern: চিনির দাম 25% বাড়লে ব্যবহার কত % কমালে খরচ একই থাকবে? → (25 / 125) × 100 = 20%',
    ),
    MathShortcutChapter(
      id: 'math-pl',
      chapterTitleBn: 'লাভ ও ক্ষতি (Profit & Loss)',
      chapterTitleEn: 'Profit, Loss & Dishonest Dealer',
      examPatternNote:
          'ক্রয়মূল্য-বিক্রয়মূল্যের সমতা (CP of x = SP of y) ও অসাধু ব্যবসায়ীর ভুল বাটখারা প্রশ্ন WBP ও Food SI-তে বারবার আসে।',
      shortcuts: [
        'যদি xটি দ্রব্যের ক্রয়মূল্য = yটি দ্রব্যের বিক্রয়মূল্য হয়, তবে লাভ/ক্ষতি % = [(x - y) / y] × 100%',
        'অসাধু ব্যবসায়ী 1000g-এর বদলে w গ্রাম দিলে লাভ % = [(1000 - w) / w] × 100%',
        'একই দামে দুটি দ্রব্য বিক্রি করে একটিতে r% লাভ ও অপরটিতে r% ক্ষতি হলে সর্বদা ক্ষতি হয় = (r² / 100)%',
      ],
      repeatedExample:
          'Repeated Pattern: 1000g-এর বদলে 800g বাটখারা দিলে লাভ = (200 / 800) × 100 = 25%',
    ),
    MathShortcutChapter(
      id: 'math-tw',
      chapterTitleBn: 'সময় ও কার্য (Time & Work)',
      chapterTitleEn: 'Time, Work, Pipes & Efficiency',
      examPatternNote:
          'LCM পদ্ধতি এবং M₁D₁H₁ / W₁ = M₂D₂H₂ / W₂ সূত্র থেকে Clerkship, Food SI ও WBCS-এ প্রশ্ন প্রায় নিশ্চিত আসে।',
      shortcuts: [
        'A x দিনে ও B y দিনে করলে একসঙ্গে লাগবে = (x × y) / (x + y) দিন',
        'যদি A+B = m, B+C = n, C+A = p দিন লাগে → মোট কাজ = LCM, এবং (A+B+C) ক্ষমতা = মোট ক্ষমতার অর্ধেক',
        'M₁D₁H₁ / W₁ = M₂D₂H₂ / W₂ (লোক, দিন ও ঘণ্টার যেকোনো প্রশ্নে সরাসরি বসিয়ে দিন)।',
      ],
      repeatedExample:
          'Repeated Pattern: A 12 দিনে, B 15 দিনে করলে দুজনে একসঙ্গে = (12 × 15) / 27 = 20/3 = 6⅔ দিন।',
    ),
    MathShortcutChapter(
      id: 'math-td',
      chapterTitleBn: 'সময়, দূরত্ব, ট্রেন ও নৌকা (Time & Distance)',
      chapterTitleEn: 'Train, Boat & Stream Shortcuts',
      examPatternNote:
          'প্ল্যাটফর্ম/খুঁটি অতিক্রম (Train), আপেক্ষিক গতিবেগ, এবং স্রোতের অনুকূলে/প্রতিকূলে নৌকা WBP ও Food SI-এর সবচেয়ে জনপ্রিয় টপিক।',
      shortcuts: [
        'km/hr → m/s করতে × (5/18) এবং m/s → km/hr করতে × (18/5)',
        'খুঁটি (t₁ sec) ও L মিটার প্ল্যাটফর্ম (t₂ sec) অতিক্রমে ট্রেনের গতি = L / (t₂ - t₁) m/s',
        'অনুকূল বেগ D এবং প্রতিকূল বেগ U হলে স্থির জলে নৌকা = (D + U)/2, স্রোত = (D - U)/2',
      ],
      repeatedExample:
          'Repeated Pattern: অনুকূল 14 km/hr ও প্রতিকূল 6 km/hr → নৌকার বেগ = (14 + 6)/2 = 10 km/hr।',
    ),
    MathShortcutChapter(
      id: 'math-si-ci',
      chapterTitleBn: 'সরল ও চক্রবৃদ্ধি সুদ (SI & CI)',
      chapterTitleEn: 'Simple & Compound Interest',
      examPatternNote:
          '2 বছরে আসল ও সুদের পার্থক্য (CI - SI) এবং কত বছরে টাকা দ্বিগুণ/তিনগুণ হয় — WBCS ও ANM/GNM-এ বারবার আসে।',
      shortcuts: [
        '2 বছরের CI ও SI-এর পার্থক্য D = P × (r / 100)²',
        'সরল সুদে কোনো আসল T বছরে n গুণ হলে সুদের হার r = [(n - 1) × 100] / T',
        '2 বছরের Effective CI % = r + r + (r² / 100)% (যেমন 10%-এ 21%, 5%-এ 10.25%)।',
      ],
      repeatedExample:
          'Repeated Pattern: 10% হারে 2 বছরে 5000 টাকার CI - SI পার্থক্য = 5000 × (10/100)² = 50 টাকা।',
    ),
  ];

  /// Most Repeated High-Yield GK + Exam Pattern Guide (Rivers, Festivals, National Parks)
  static const List<StaticGkTopic> staticGkTopics = [
    StaticGkTopic(
      id: 'gk-pattern',
      category: 'GK Pattern',
      titleBn: 'পশ্চিমবঙ্গ সরকারি পরীক্ষার নতুন GK প্যাটার্ন (২০২৪–২০২৬)',
      titleEn: 'Modern WB Exam GK Pattern (Avoid Outdated Trivia)',
      pointsBn: [
        '১. Multi-Statement ও জোড়া মেলানো: WBCS ও WBP SI-তে এখন একটি প্রশ্নের মধ্যে ২-৩টি বিবৃতি যাচাই করতে দেওয়া হয়।',
        '২. পশ্চিমবঙ্গ-কেন্দ্রিক প্রশ্ন: রাজ্যের ২৩টি জেলার নদী, বাঁধ, GI ট্যাগ, সরকারি প্রকল্প (কন্যাশ্রী, লক্ষ্মীর ভাণ্ডার, সবুজ সাথী) থেকে ৪-৮টি প্রশ্ন আসে।',
        '৩. Static GK + Current Affairs লিঙ্ক: সাম্প্রতিক খবরে থাকা জাতীয় উদ্যান, রামসার সাইট ও উৎসব থেকেই প্রশ্ন তৈরি হয়।',
      ],
      pointsEn: [
        '1. Multi-Statement & Match-List: WBCS and WBP SI now test 2–3 statements per question rather than one-word recall.',
        '2. West Bengal Focus: 23 districts, local rivers/dams, Bengal GI tags, and state welfare schemes carry heavy weightage.',
        '3. Static-Current Link: National Parks, Ramsar Wetlands, and Festivals in recent news are turned into static GK questions.',
      ],
    ),
    StaticGkTopic(
      id: 'gk-rivers',
      category: 'Rivers',
      titleBn: 'বাংলার ও ভারতের সর্বাধিক পুনরাবৃত্ত নদী, উৎস ও বাঁধ',
      titleEn: 'Most Repeated Rivers, Origins & Projects (WB + India)',
      pointsBn: [
        '• তিস্তা: উৎপত্তি জেমু হিমবাহ (সিকিম); জলপাইগুড়ির গজলডোবায় তিস্তা ব্যারেজ; উপনদী রঙ্গীত ও রায়ডাক।',
        '• দামোদর: উৎপত্তি ছোটনাগপুর মালভূমি (খামারপোত পাহাড়); "বাংলার দুঃখ"; DVC বাঁধ — মাইথন (বরাকর), পাঞ্চেত (দামোদর), তিলাইয়া, কোনার।',
        '• গঙ্গা / হুগলি: মুর্শিদাবাদের ধুলিয়ানের কাছে গঙ্গা ভাগ হয়ে পদ্মা (বাংলাদেশ) ও ভাগীরথী-হুগলি (পশ্চিমবঙ্গ) হয়েছে; ফরাক্কা ব্যারেজ (১৯৭৫)।',
        '• ময়ূরাক্ষী: ম্যাসাঞ্জোর বাঁধ (কানাডা ড্যাম নামে পরিচিত, ঝাড়খণ্ড) ও তিলপাড়া ব্যারেজ (সিউড়ি, বীরভূম)।',
        '• সুবর্ণরেখা, কংসাবতী (মুকুটমণিপুর বাঁধ, বাঁকুড়া), রূপনারায়ণ (দ্বারকেশ্বর + শিলাইয়ের মিলিত প্রবাহ)।',
      ],
      pointsEn: [
        '• Teesta: Originates from Zemu Glacier (Sikkim); Teesta Barrage at Gajoldoba (Jalpaiguri).',
        '• Damodar: Chotanagpur Plateau; DVC dams — Maithon (Barakar), Panchet (Damodar), Tilaiya, Konar.',
        '• Ganga / Hooghly: Splits near Dhulian (Murshidabad) into Padma & Bhagirathi-Hooghly; Farakka Barrage.',
        '• Mayurakshi: Massanjore Dam (Canada Dam) & Tilpara Barrage (Birbhum).',
        '• Kangsabati: Mukutmanipur Dam (Bankura); Rupnarayan = Dwarakeswar + Shilabati.',
      ],
    ),
    StaticGkTopic(
      id: 'gk-parks',
      category: 'National Parks',
      titleBn: 'পশ্চিমবঙ্গ ও ভারতের গুরুত্বপূর্ণ জাতীয় উদ্যান ও রামসার সাইট',
      titleEn: 'Most Repeated National Parks, Tiger Reserves & Ramsar Sites',
      pointsBn: [
        '• পশ্চিমবঙ্গের ৬টি জাতীয় উদ্যান: সুন্দরবন (রয়্যাল বেঙ্গল টাইগার ও রামসার), জলদাপাড়া (একশৃঙ্গ গণ্ডার, আলিপুরদুয়ার), গোরুমারা (জলপাইগুড়ি), বক্সা (বাঘ সংরক্ষণ, আলিপুরদুয়ার), সিঙ্গালীলা (রেড পান্ডা, দার্জিলিং), নেওড়া ভ্যালি (কালিম্পং)।',
        '• বাংলার রামসার জলাভূমি: পূর্ব কলকাতা জলাভূমি (২০০২) ও সুন্দরবন জলাভূমি (২০১৯ — ভারতের বৃহত্তম)।',
        '• ভারতের Top Repeated Parks: কাজিরাঙা (অসম — গণ্ডার), জিম করবেট/রামগঙ্গা (উত্তরাখণ্ড — ভারতের প্রথম), গির (গুজরাট — এশিয়াটিক লায়ন), কেউলাদেও/ভরতপুর (রাজস্থান), লোকটাক/কেবুল লামজাও (মণিপুর — ভাসমান উদ্যান)।',
      ],
      pointsEn: [
        '• 6 National Parks in WB: Sundarbans (Tiger & Ramsar), Jaldapara (One-horned Rhino, Alipurduar), Gorumara (Jalpaiguri), Buxa (Tiger Reserve), Singalila (Red Panda, Darjeeling), Neora Valley (Kalimpong).',
        '• WB Ramsar Sites: East Kolkata Wetlands (2002) & Sundarban Wetland (2019).',
        '• Top India Repeated: Kaziranga (Assam), Jim Corbett (Uttarakhand, 1st in India), Gir (Gujarat, Asiatic Lion), Keibul Lamjao (Manipur, floating park).',
      ],
    ),
    StaticGkTopic(
      id: 'gk-festivals',
      category: 'Festivals',
      titleBn: 'সর্বাধিক পুনরাবৃত্ত উৎসব, মেলা ও লোকনৃত্য (বাংলা ও ভারত)',
      titleEn: 'Most Repeated Festivals, Fairs & Folk Dances',
      pointsBn: [
        '• পশ্চিমবঙ্গের প্রধান নৃত্য ও উৎসব: পুরুলিয়ার ছৌ নৃত্য (UNESCO ঐতিহ্য), মালদার গম্ভীরা, বীরভূমের বাউল ও পৌষ মেলা, বাঁকুড়ার ভাদু ও টুসু উৎসব, গঙ্গাসাগর মেলা, জয়দেব কেন্দুলি মেলা।',
        '• ভারতের সর্বাধিক পরীক্ষায় আসা উৎসব: হর্নবিল (নাগাল্যান্ড), বিহু (অসম), পোঙ্গল (তামিলনাড়ু), ওনাম (কেরালা), লোসার (লাদাখ/সিকিম), ছট পূজা (বিহার), সাঙ্গাই (মণিপুর)।',
        '• শাস্ত্রীয় নৃত্য (৮টি): ভরতনাট্যম (তামিলনাড়ু), কথাকলি ও মোহিনীঅট্টম (কেরালা), কুচিপুরী (অন্ধ্র), ওড়িশি (ওড়িশা), মণিপুরী, কত্থক (উত্তর ভারত), সত্রিয়া (অসম)।',
      ],
      pointsEn: [
        '• Bengal Dances & Fairs: Purulia Chhau (UNESCO), Malda Gambhira, Birbhum Baul & Poush Mela, Bankura Tusu/Bhadu, Gangasagar Mela.',
        '• Top Repeated Indian Festivals: Hornbill (Nagaland), Bihu (Assam), Pongal (Tamil Nadu), Onam (Kerala), Losar (Ladakh/Sikkim), Sangai (Manipur).',
        '• Classical Dances: Bharatanatyam (TN), Kathakali & Mohiniyattam (Kerala), Kuchipudi (AP), Odissi, Manipuri, Kathak, Sattriya (Assam).',
      ],
    ),
  ];

  static const CurrentAffairCapsule todayCapsule = CurrentAffairCapsule(
    id: 'ca-today',
    dateLabel: 'Today • WB & National Daily Capsule',
    title: 'West Bengal & National Exam Brief',
    bulletsEn: [
      'WB Duare Sarkar: 9th phase camps across 23 districts covering Lakshmir Bhandar & Krishak Bandhu.',
      'Bengal GI Tags: Tangail, Garad & Korial sarees recognized under Geographical Indication.',
      'RBI Monetary Policy: Repo rate held steady at 6.50% in latest MPC review.',
    ],
    bulletsBn: [
      'দুয়ারে সরকার: রাজ্যের ২৩টি জেলায় লক্ষ্মীর ভাণ্ডার ও কৃষক বন্ধু প্রকল্পের নতুন পর্যায়ের শিবির।',
      'বাংলার জিআই স্বীকৃতি: টাঙ্গাইল, গরদ ও কোরিয়াল শাড়ি জাতীয় জিআই (GI) স্বীকৃতি পেয়েছে।',
      'রিজার্ভ ব্যাঙ্ক: সাম্প্রতিক মুদ্রানীতি পর্যালোচনায় রেপো রেট ৬.৫০%-এ অপরিবর্তিত।',
    ],
  );

  static const List<WbExamAlert> alerts = [
    WbExamAlert(
      id: 'alert-1',
      body: 'WBPSC',
      title: 'WBPSC Clerkship Recruitment',
      statusBadge: 'Form Out',
      summary: '10th Pass • Part-I Objective (100 Marks) + Part-II Descriptive.',
      deadlineLabel: 'Last Date: 28 May',
      examDateLabel: 'Exam: 21 Jun',
      officialUrl: 'https://psc.wb.gov.in',
    ),
    WbExamAlert(
      id: 'alert-2',
      body: 'WBPRB',
      title: 'WBP Police Constable & Lady Constable',
      statusBadge: 'Admit Card',
      summary: 'PET/PMT Ground Schedule & Admit Card notice released on WBPRB.',
      deadlineLabel: 'Schedule Out',
      examDateLabel: 'PET: 05 Jul',
      officialUrl: 'https://prb.wb.gov.in',
    ),
    WbExamAlert(
      id: 'alert-3',
      body: 'WBJEEB',
      title: 'WB ANM & GNM Entrance Exam',
      statusBadge: 'Upcoming',
      summary: '100 Qs / 115 Marks • Life Science (50M) & Physical Science (25M).',
      deadlineLabel: 'Official Portal',
      examDateLabel: 'Target: Q2',
      officialUrl: 'https://wbjeeb.nic.in',
    ),
  ];

  static const List<StudyPdfItem> pdfNotes = [
    StudyPdfItem(
      id: 'pdf-1',
      title: 'WB Budget & Economic Review 2026',
      sizeLabel: '2.4 MB',
      examTag: 'WBCS & Misc',
      isSavedOffline: true,
    ),
    StudyPdfItem(
      id: 'pdf-2',
      title: 'Food SI Arithmetic Formula Sheet',
      sizeLabel: '1.8 MB',
      examTag: 'Food SI & WBP',
      isSavedOffline: false,
    ),
    StudyPdfItem(
      id: 'pdf-3',
      title: '23 West Bengal Districts & Rivers Atlas',
      sizeLabel: '3.1 MB',
      examTag: 'All WB Exams',
      isSavedOffline: true,
    ),
  ];
}
