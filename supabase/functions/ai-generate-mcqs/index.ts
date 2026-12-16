import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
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
    const generationPrompt = `Generate ${safeCount} authentic West Bengal Government Exam MCQs for:
- Exam: ${examSlug}
- Section: ${sectionSlug}
- Topic: ${topic}
- Difficulty: ${difficulty}
- Format: ${questionFormat} (avoid trivial 1-liners; match real WBPSC / WBPRB / WBBPE standard with plausible distractors)

Return ONLY a valid JSON array with this exact schema per item:
[
  {
    "question_bn": "Natural, grammatically accurate Bengali question",
    "question_en": "Exact English equivalent question",
    "options_bn": ["A in Bengali", "B in Bengali", "C in Bengali", "D in Bengali"],
    "options_en": ["A in English", "B in English", "C in English", "D in English"],
    "correct_index": 0,
    "explanation_bn": "Detailed factual explanation in Bengali",
    "explanation_en": "Detailed factual explanation in English",
    "source_tag": "WBPSC / NCERT Standard"
  }
]`;

    const res = await fetch(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${apiKey}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          contents: [{ role: 'user', parts: [{ text: generationPrompt }] }],
          generationConfig: {
            temperature: 0.3,
            responseMimeType: 'application/json',
          },
        }),
      }
    );

    const data = await res.json();
    if (!res.ok) {
      return jsonResponse({ error: data?.error?.message || 'Gemini generation failed' }, res.status);
    }

    const rawText = data?.candidates?.[0]?.content?.parts?.[0]?.text ?? '[]';
    const questions = JSON.parse(rawText);

    return jsonResponse({ questions });
  } catch (err) {
    return jsonResponse({ error: String(err) }, 500);
  }
});
