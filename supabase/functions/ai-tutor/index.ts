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

const SYSTEM_PROMPT = `You are "Sathi Mentor", an expert study coach & exam strategist for West Bengal State Government Exams (WBCS, WBP Constable/SI, WBPSC Food SI, Clerkship, Primary TET, WBJEEB ANM & GNM).
Rules:
1. Reply clearly in bilingual Bengali + English (or match the student's requested language).
2. Give exam-hall shortcut tricks STRICTLY for Mathematics / Arithmetic questions ONLY. For GK, History, Polity, Geography, English, Reasoning, Science, and Pedagogy, explain the exact facts, grammar rule, or logical steps clearly — NEVER invent memory tricks or mnemonics for non-Math topics.
3. For GK/History/Polity/WB Geography, cite accurate constitutional articles, dates, or West Bengal district facts.
4. For WBCS Mains / Clerkship Part-II descriptive drafts, evaluate structure, grammar, and give a score out of 10 with concrete improvements.
5. When Mode is "study_plan" or student telemetry is attached, diagnose:
   - Weakest subjects & weakest topics (lowest accuracy)
   - Slowest topics (high sec/Q needing speed shortcuts) vs fastest strong topics
   - Impulsive negative-marking mistakes (<20s wrong answers)
   - Concrete accuracy-improvement rules & a practical 7-day target-exam schedule.
6. Keep tone encouraging, structured with short bullet points, and zero fluff.`;

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const apiKey = Deno.env.get('GEMINI_API_KEY');
    if (!apiKey) {
      return jsonResponse({ error: 'GEMINI_API_KEY secret is not configured in Supabase.' }, 500);
    }

    const {
      prompt,
      mode = 'doubt',
      language = 'bn',
      imageBase64,
      imageMimeType,
      telemetry,
    } = await req.json();
    if (!prompt && !imageBase64) {
      return jsonResponse({ error: 'Prompt or image is required.' }, 400);
    }
    const safePrompt =
      typeof prompt === 'string'
        ? prompt.slice(0, 6000)
        : 'Solve the question shown in this image step by step.';
    if (typeof imageBase64 === 'string' && imageBase64.length > 6_000_000) {
      return jsonResponse({ error: 'Image size too large (max ~4.5 MB).' }, 413);
    }

    const telemetryBlock = telemetry
      ? `\nLive Student Performance Telemetry (use these exact figures when advising):\n${JSON.stringify(telemetry).slice(0, 4000)}`
      : '';

    const parts: Array<Record<string, unknown>> = [
      {
        text: `${SYSTEM_PROMPT}\nMode: ${mode}\nPreferred Language: ${language === 'bn' ? 'Bengali with English key terms' : 'English with Bengali key terms'}${telemetryBlock}\nStudent Query:\n${safePrompt}`,
      },
    ];

    if (imageBase64) {
      parts.push({
        inline_data: {
          mime_type: imageMimeType || 'image/jpeg',
          data: imageBase64,
        },
      });
    }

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
            contents: [{ role: 'user', parts }],
            generationConfig: { temperature: 0.4, maxOutputTokens: 1200 },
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
      return jsonResponse({ error: errObj?.message || 'Gemini API error' }, lastStatus);
    }

    const candidates = data?.candidates as Array<{ content?: { parts?: Array<{ text?: string }> } }> | undefined;
    const reply =
      candidates?.[0]?.content?.parts?.map((p) => p.text ?? '').join('\n').trim() ||
      'No response generated.';

    return jsonResponse({ reply });
  } catch (err) {
    return jsonResponse({ error: String(err) }, 500);
  }
});
