import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

const EXAM_BLUEPRINTS: Record<string, string> = {
  'wbcs-prelims':
    'WBPSC WBCS Prelims (200Q/200M, -0.33 neg): multi-statement analytical MCQs, Indian National Movement, West Bengal Geography, Polity & Economy, Current Events, and Quantitative DI. Avoid trivial 1-liners.',
  'wbp-constable':
    'WBPRB WBP Constable/SI (85Q/85M, -0.25 neg): crisp West Bengal & India GK, Police/Law awareness, Profit/Ratio/Time-Work Arithmetic shortcuts, and series/coding-decoding Reasoning.',
  'wbpsc-food-si':
    'WBPSC Food SI (100Q/100M, -0.33 neg): 50% General Studies (Science, Geography, Polity, Current Affairs) + 50% Arithmetic (Percentage, Ratio, Time & Work, Mensuration, Averages).',
  'wb-primary-tet':
    'WBBPE Primary TET (150Q/150M, zero negative): NCF 2005 / NEP 2020 classroom pedagogy, Child Development (Piaget, Vygotsky, Kohlberg), Environmental Studies (WB ecology), and language comprehension.',
  'wbpsc-clerkship':
    'WBPSC Clerkship Part-I (100Q/100M, -0.25 neg): crisp GS facts, practical English grammar/idioms/voice/narration, and high-speed Arithmetic.',
  'anm-gnm':
    'WBJEEB ANM & GNM (100Q/115M): Class 9-12 WBBSE/WBCHSE Life Science & Physical Science, Category-1 (+1/-0.25) and Category-2 (+2/0 multiple-correct-statement inference), plus Nursing GK & Reasoning.',
};

interface GeneratedQuestion {
  question_bn: string;
  question_en: string;
  options_bn: string[];
  options_en: string[];
  correct_index: number;
  explanation_bn: string;
  explanation_en: string;
  source_tag: string;
  difficulty?: string;
}

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

function tokenize(text: string): Set<string> {
  return new Set(
    text
      .toLowerCase()
      .replace(/[^a-z0-9\u0980-\u09ff\s]/g, ' ')
      .split(/\s+/)
      .filter((w) => w.length >= 3)
  );
}

function isNearDuplicate(candidate: string, existingStems: string[]): boolean {
  const norm = candidate.trim().toLowerCase();
  if (!norm) return true;
  const candTokens = tokenize(norm);
  if (candTokens.size === 0) return true;

  for (const stem of existingStems) {
    const sNorm = stem.trim().toLowerCase();
    if (!sNorm) continue;
    if (sNorm === norm) return true;
    const stemTokens = tokenize(sNorm);
    if (stemTokens.size === 0) continue;

    let overlap = 0;
    for (const tok of candTokens) {
      if (stemTokens.has(tok)) overlap++;
    }
    const unionSize = candTokens.size + stemTokens.size - overlap;
    if (unionSize > 0 && overlap / unionSize >= 0.68) {
      return true;
    }
  }
  return false;
}

function cleanUserFacingText(text: string): string {
  return text.replace(/\bPattern\b/gi, 'Focus').trim();
}

function sanitizeQuestions(
  raw: unknown,
  existingStems: string[],
  isEnglishSubject: boolean,
  fallbackDifficulty: string
): { accepted: GeneratedQuestion[]; filteredDuplicates: number } {
  if (!Array.isArray(raw)) {
    return { accepted: [], filteredDuplicates: 0 };
  }

  const seenNow = [...existingStems];
  const accepted: GeneratedQuestion[] = [];
  let filteredDuplicates = 0;

  for (const item of raw) {
    if (!item || typeof item !== 'object') continue;
    const q = item as Record<string, unknown>;

    const qEn = cleanUserFacingText(String(q.question_en ?? ''));
    const qBnRaw = cleanUserFacingText(String(q.question_bn ?? ''));
    const qBn = isEnglishSubject ? qEn : qBnRaw || qEn;

    const rawOptsEn = Array.isArray(q.options_en) ? q.options_en.map((o) => String(o).trim()) : [];
    const rawOptsBn = Array.isArray(q.options_bn) ? q.options_bn.map((o) => String(o).trim()) : [];
    const optsEn = rawOptsEn.length === 4 ? rawOptsEn : rawOptsBn;
    const optsBn = isEnglishSubject
      ? optsEn
      : rawOptsBn.length === 4
      ? rawOptsBn
      : optsEn;

    const correctIdx = Number(q.correct_index);
    const expEn = cleanUserFacingText(String(q.explanation_en ?? ''));
    const expBn = cleanUserFacingText(String(q.explanation_bn ?? '')) || expEn;
    const sourceTag = cleanUserFacingText(String(q.source_tag ?? 'WB Exam Standard'));
    const diff = String(q.difficulty ?? fallbackDifficulty).toLowerCase();

    if (
      !qEn ||
      optsEn.length !== 4 ||
      optsBn.length !== 4 ||
      optsEn.some((o) => !o) ||
      !Number.isInteger(correctIdx) ||
      correctIdx < 0 ||
      correctIdx > 3 ||
      !expEn
    ) {
      continue;
    }

    if (isNearDuplicate(qEn, seenNow)) {
      filteredDuplicates++;
      continue;
    }

    seenNow.push(qEn);
    accepted.push({
      question_bn: qBn,
      question_en: qEn,
      options_bn: optsBn,
      options_en: optsEn,
      correct_index: correctIdx,
      explanation_bn: expBn,
      explanation_en: expEn,
      source_tag: sourceTag,
      difficulty: ['easy', 'moderate', 'hard'].includes(diff) ? diff : fallbackDifficulty,
    });
  }

  return { accepted, filteredDuplicates };
}

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const supabaseAnonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const apiKey = Deno.env.get('GEMINI_API_KEY');

    if (!apiKey) {
      return jsonResponse({ error: 'GEMINI_API_KEY secret missing.' }, 500);
    }

    const authHeader = req.headers.get('Authorization') ?? '';
    const supabase = createClient(supabaseUrl, supabaseAnonKey, {
      global: { headers: { Authorization: authHeader } },
    });

    const { data: isAdmin, error: adminErr } = await supabase.rpc('is_admin');
    if (adminErr || !isAdmin) {
      return jsonResponse({ error: 'Admin privileges required.' }, 403);
    }

    const {
      examSlug = 'wbcs-prelims',
      sectionSlug = 'wb-geography',
      topic,
      difficulty = 'moderate',
      questionFormat = 'multi_statement',
      count = 5,
    } = await req.json();

    const safeCount = Math.min(Math.max(Number(count) || 5, 1), 15);
    const isEnglishSubject =
      sectionSlug === 'english' || String(topic ?? '').toLowerCase().includes('english');

    // Fetch existing stems to prevent duplicates across Question Bank & Mock Sets
    const { data: existingRows } = await supabase
      .from('questions')
      .select('question_en, topic')
      .eq('exam_slug', examSlug)
      .eq('section_slug', sectionSlug)
      .order('created_at', { ascending: false })
      .limit(50);

    const existingStems = (existingRows ?? [])
      .map((r: { question_en?: string }) => r.question_en ?? '')
      .filter(Boolean);

    const recentContext = existingStems.slice(0, 15).map((s, i) => `${i + 1}. ${s}`).join('\n');
    const blueprint =
      EXAM_BLUEPRINTS[examSlug] ??
      'West Bengal State Govt Exam standard: factual accuracy, clear distractors, zero trivia.';

    const difficultyRule =
      difficulty === 'mixed'
        ? 'Mix difficulties strictly: ~30% easy, ~50% moderate, ~20% hard analytical.'
        : `Target strict difficulty: ${difficulty}.`;

    const languageRule = isEnglishSubject
      ? 'CRITICAL: Since this is an English subject question, keep question_en, question_bn, options_en, and options_bn strictly in English (only explanation_bn may explain grammar rules in Bengali).'
      : 'BILINGUAL: Write natural, grammatically crisp Bengali in question_bn/options_bn and exact English equivalents in question_en/options_en. Never include meta words like "Pattern".';

    const mathVerificationRule =
      sectionSlug === 'arithmetic' ||
      sectionSlug === 'physical-science' ||
      sectionSlug === 'logical-reasoning'
        ? 'CALCULATION SELF-CHECK: Solve every numerical problem step-by-step first, verify the exact answer matches options_en[correct_index] cleanly, and show the exam-hall shortcut in explanation_bn & explanation_en.'
        : 'FACTUAL CHECK: Ensure options are plausible, mutually exclusive distractors and explanations cite verified constitutional articles, dates, NCERT facts, or WB official sources.';

    const generationPrompt = `Generate ${safeCount} authentic West Bengal Government Exam MCQs.
Internal Exam Weightage Standard: ${blueprint}
- Exam: ${examSlug}
- Section: ${sectionSlug}
- Topic: ${topic}
- Format: ${questionFormat}
- ${difficultyRule}
- ${languageRule}
- ${mathVerificationRule}

${
  recentContext
    ? `DO NOT REPEAT OR CLOSELY PARAPHRASE ANY OF THESE EXISTING BANK QUESTIONS:\n${recentContext}\n`
    : ''
}
Return ONLY a valid JSON array with this exact schema per item:
[
  {
    "question_bn": "Bengali question (or English if English subject)",
    "question_en": "Exact English question",
    "options_bn": ["A", "B", "C", "D"],
    "options_en": ["A", "B", "C", "D"],
    "correct_index": 0,
    "difficulty": "easy | moderate | hard",
    "explanation_bn": "Detailed factual/shortcut explanation in Bengali",
    "explanation_en": "Detailed factual/shortcut explanation in English",
    "source_tag": "WBPSC / NCERT Standard"
  }
]`;

    const models = ['gemini-2.5-flash', 'gemini-3.5-flash-lite', 'gemini-3.8-flash'];
    let data: Record<string, unknown> = {};
    let ok = false;
    let lastStatus = 500;
    for (const model of models) {
      const res = await fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({
            contents: [{ role: 'user', parts: [{ text: generationPrompt }] }],
            generationConfig: {
              temperature: 0.25,
              responseMimeType: 'application/json',
            },
          }),
        }
      );
      lastStatus = res.status;
      data = await res.json();
      if (res.ok) {
        ok = true;
        break;
      }
      if (res.status !== 404 && res.status !== 503 && res.status !== 429) {
        break;
      }
    }

    if (!ok) {
      const errObj = data?.error as { message?: string } | undefined;
      return jsonResponse({ error: errObj?.message || 'Gemini generation failed' }, lastStatus);
    }

    const candidates = data?.candidates as Array<{ content?: { parts?: Array<{ text?: string }> } }> | undefined;
    const rawText = candidates?.[0]?.content?.parts?.[0]?.text ?? '[]';
    const parsed = JSON.parse(rawText);
    const { accepted, filteredDuplicates } = sanitizeQuestions(
      parsed,
      existingStems,
      isEnglishSubject,
      difficulty === 'mixed' ? 'moderate' : difficulty
    );

    return jsonResponse({
      questions: accepted,
      filteredDuplicates,
      checkedAgainstBankCount: existingStems.length,
    });
  } catch (err) {
    return jsonResponse({ error: String(err) }, 500);
  }
});
