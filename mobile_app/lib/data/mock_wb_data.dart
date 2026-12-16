import '../data/models/exam_models.dart';

/// Authentic West Bengal State Government Exam Presets & Bilingual Question Bank
/// Used as instant offline-first fallback & local test bank alongside Supabase sync.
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
      slug: 'wb-special-gk',
      titleEn: 'WB Special GK',
      titleBn: 'বাংলার জিকে',
      subtitle: 'Districts & Schemes',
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
          '"To burn the midnight oil" বলতে বোঝায় রাত জেগে নিষ্ঠার সাথে পড়াশোনা বা কাজ করা (যা সাধারণত পরীক্ষার প্রস্তুতির ক্ষেত্রে ব্যবহৃত হয়)।',
      explanationEn:
          'The idiom "to burn the midnight oil" means to read or work late into the night.',
      sourceTag: 'WBCS & Clerkship English',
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
      title: 'WBCS Prelims Full Mock 04 (Official Pattern)',
      testType: 'full_mock',
      totalQuestions: 200,
      durationMinutes: 150,
      positiveMarks: 1.0,
      negativeMarks: 0.33,
      estimatedCutoff: 132.0,
      resumeQuestionIndex: 1,
      questions: wbcsQuestions,
    ),
    const MockTestSummary(
      id: 'mock-wbp-08',
      examSlug: 'wbp-constable',
      badge: 'WBP Police',
      title: 'WBP Constable Practice Set 08',
      testType: 'full_mock',
      totalQuestions: 100,
      durationMinutes: 60,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 58.0,
      questions: wbcsQuestions,
    ),
    const MockTestSummary(
      id: 'pyp-foodsi-2024',
      examSlug: 'wbpsc-food-si',
      badge: 'Previous Year',
      title: 'WBPSC Food SI 2024 Solved PYP',
      testType: 'pyp',
      totalQuestions: 100,
      durationMinutes: 90,
      positiveMarks: 1.0,
      negativeMarks: 0.25,
      estimatedCutoff: 74.5,
      questions: wbcsQuestions,
    ),
    const MockTestSummary(
      id: 'mock-tet-cdp',
      examSlug: 'wb-primary-tet',
      badge: 'Primary TET',
      title: 'WB Primary TET CDP & EVS Official Set',
      testType: 'sectional',
      totalQuestions: 150,
      durationMinutes: 150,
      positiveMarks: 1.0,
      negativeMarks: 0.0,
      estimatedCutoff: 90.0,
      questions: tetQuestions,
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
      body: 'WBBPE',
      title: 'WB Primary TET Notification',
      statusBadge: 'Upcoming',
      summary: '150-Mark OMR Pattern • Zero Negative Marking • CDP & Bengali.',
      deadlineLabel: 'Notice Soon',
      examDateLabel: 'Target: Q3',
      officialUrl: 'https://wbbpe.wb.gov.in',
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
