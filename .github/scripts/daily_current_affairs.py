#!/usr/bin/env python3
"""Daily West Bengal & National Current Affairs generator and Supabase feeder.

Runs at 6:00 AM IST via GitHub Actions (or manually via workflow_dispatch).
Uses Gemini 2.5 Flash (grounded search + structured JSON) and inserts:
  1. Daily bilingual capsule into public.current_affairs
  2. 5+ bilingual CA MCQs into public.questions
  3. Linked daily_quiz test into public.mock_tests + public.mock_test_questions
"""

from __future__ import annotations

import datetime as dt
import json
import os
import re
import sys
import urllib.error
import urllib.request

PROJECT_REF = os.environ.get("SUPABASE_PROJECT_REF", "vjdveaeookmvbiwedcek").strip()
SUPABASE_TOKEN = os.environ.get("SUPABASE_ACCESS_TOKEN", "").strip()
GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY", "").strip()
FORCE_REGENERATE = os.environ.get("FORCE_REGENERATE", "false").strip().lower() == "true"

GEMINI_ENDPOINT = (
    "https://generativelanguage.googleapis.com/v1beta/models/"
    "gemini-2.5-flash:generateContent"
)


def ist_today() -> dt.date:
    now_ist = dt.datetime.now(dt.timezone.utc) + dt.timedelta(hours=5, minutes=30)
    return now_ist.date()


def http_json(url: str, payload: dict | None = None, headers: dict | None = None, method: str = "POST") -> object:
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    req = urllib.request.Request(url, data=data, headers=headers or {}, method=method)
    try:
        with urllib.request.urlopen(req, timeout=90) as resp:
            body = resp.read().decode("utf-8")
            return json.loads(body) if body else {}
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"HTTP {exc.code} calling {url}: {detail[:600]}") from exc


def run_supabase_sql(sql: str) -> list[dict]:
    url = f"https://api.supabase.com/v1/projects/{PROJECT_REF}/database/query"
    headers = {
        "Authorization": f"Bearer {SUPABASE_TOKEN}",
        "Content-Type": "application/json",
    }
    res = http_json(url, {"query": sql}, headers=headers, method="POST")
    if isinstance(res, list):
        return res
    return []


def sql_text(value: str) -> str:
    """Safely quotes arbitrary Unicode/Bengali text using a unique PostgreSQL dollar tag."""
    tag = "bes_ca"
    while f"${tag}$" in value:
        tag += "_x"
    return f"${tag}${value}${tag}$"


def call_gemini_grounded(today_str: str) -> str:
    prompt = f"""Research the most exam-relevant West Bengal state and India/International Current Affairs for {today_str} (and the past 48 hours if early morning).
Target audience: WBCS, WBP Constable/SI, WBPSC Food SI, WBPSC Clerkship, WB Primary TET & ANM/GNM aspirants.

Include verified facts across:
1. West Bengal state news, schemes, infrastructure, appointments, awards, or policy updates.
2. National govt initiatives, RBI/economic updates, Supreme Court/constitutional updates.
3. International summits, global indices/rankings, bilateral relations.
4. Sports winners, Science & Space (ISRO/DRDO), major awards, and important days/themes.

Provide 7 concise factual news notes with exact names, numbers, dates, and places, plus 5 high-yield factual MCQ ideas (with exact verified answers). Skip rumors or unverified speculation."""

    payload = {
        "contents": [{"role": "user", "parts": [{"text": prompt}]}],
        "tools": [{"google_search": {}}],
        "generationConfig": {"temperature": 0.2},
    }
    res = http_json(
        f"{GEMINI_ENDPOINT}?key={GEMINI_API_KEY}",
        payload,
        headers={"Content-Type": "application/json"},
    )
    parts = res.get("candidates", [{}])[0].get("content", {}).get("parts", [])
    text = "\n".join(p.get("text", "") for p in parts if isinstance(p, dict)).strip()
    if len(text) < 120:
        raise RuntimeError(f"Gemini grounded search returned too little text: {text[:300]}")
    return text


def call_gemini_structure(today_str: str, research_notes: str) -> dict:
    prompt = f"""Convert these verified current affairs research notes for {today_str} into a strict bilingual JSON payload for Bengali Exam Sathi.

Research Notes:
{research_notes}

Rules:
- Keep Bengali (বাংলা) natural, standard, and grammatically accurate (avoid awkward robotic translation).
- Make bullets crisp (1-2 sentences each), factual, and directly useful for WBCS/WBP/Clerkship/Food SI/TET exams.
- Provide exactly 7 pairs of bullets (bullets_en and bullets_bn of identical length 7).
- Provide exactly 5 high-standard bilingual MCQs based directly on these current affairs (avoid trivial giveaways; include plausible distractors and factual explanations in both languages).
- correct_index MUST be integer 0, 1, 2, or 3.

Return ONLY valid JSON with this exact schema:
{{
  "title_en": "WB & National Daily CA Capsule — {today_str}",
  "title_bn": "দৈনিক বাংলা ও জাতীয় সাম্প্রতিক ঘটনাবলি — {today_str}",
  "category": "West Bengal & National",
  "bullets_en": ["..."],
  "bullets_bn": ["..."],
  "mcqs": [
    {{
      "topic": "Short topic label",
      "question_bn": "...",
      "question_en": "...",
      "options_bn": ["A", "B", "C", "D"],
      "options_en": ["A", "B", "C", "D"],
      "correct_index": 0,
      "explanation_bn": "...",
      "explanation_en": "..."
    }}
  ]
}}"""

    payload = {
        "contents": [{"role": "user", "parts": [{"text": prompt}]}],
        "generationConfig": {
            "temperature": 0.2,
            "responseMimeType": "application/json",
        },
    }
    res = http_json(
        f"{GEMINI_ENDPOINT}?key={GEMINI_API_KEY}",
        payload,
        headers={"Content-Type": "application/json"},
    )
    raw = (
        res.get("candidates", [{}])[0]
        .get("content", {})
        .get("parts", [{}])[0]
        .get("text", "")
        .strip()
    )
    raw = re.sub(r"^```(?:json)?\s*|\s*```$", "", raw).strip()
    return json.loads(raw)


def validate_payload(data: dict) -> dict:
    bullets_en = [str(x).strip() for x in data.get("bullets_en", []) if str(x).strip()]
    bullets_bn = [str(x).strip() for x in data.get("bullets_bn", []) if str(x).strip()]
    count = min(len(bullets_en), len(bullets_bn))
    if count < 5:
        raise ValueError(f"Expected at least 5 bilingual CA bullets, got {count}")
    bullets_en = bullets_en[:count]
    bullets_bn = bullets_bn[:count]

    valid_mcqs = []
    for item in data.get("mcqs", []):
        opts_bn = [str(x).strip() for x in item.get("options_bn", [])]
        opts_en = [str(x).strip() for x in item.get("options_en", [])]
        idx = int(item.get("correct_index", -1))
        if (
            len(opts_bn) == 4
            and len(opts_en) == 4
            and 0 <= idx <= 3
            and str(item.get("question_bn", "")).strip()
            and str(item.get("question_en", "")).strip()
        ):
            valid_mcqs.append(
                {
                    "topic": str(item.get("topic", "Daily Current Affairs")).strip()[:80],
                    "question_bn": str(item["question_bn"]).strip(),
                    "question_en": str(item["question_en"]).strip(),
                    "options_bn": opts_bn,
                    "options_en": opts_en,
                    "correct_index": idx,
                    "explanation_bn": str(item.get("explanation_bn", "")).strip() or "সঠিক উত্তরটি ব্যাখ্যা অনুযায়ী প্রযোজ্য।",
                    "explanation_en": str(item.get("explanation_en", "")).strip() or "Verified from today's current affairs brief.",
                }
            )
    if len(valid_mcqs) < 4:
        raise ValueError(f"Expected at least 4 valid bilingual CA MCQs, got {len(valid_mcqs)}")

    return {
        "title_en": str(data.get("title_en") or "WB & National Daily Current Affairs").strip(),
        "title_bn": str(data.get("title_bn") or "দৈনিক সাম্প্রতিক ঘটনাবলি").strip(),
        "category": str(data.get("category") or "West Bengal & National").strip(),
        "bullets_en": bullets_en,
        "bullets_bn": bullets_bn,
        "mcqs": valid_mcqs,
    }


def upsert_to_supabase(today_str: str, payload: dict) -> None:
    quiz_title_en = f"Daily Current Affairs Quiz ({today_str})"
    quiz_title_bn = f"দৈনিক সাম্প্রতিক ঘটনাবলি কুইজ ({today_str})"
    source_tag = f"Daily CA {today_str}"
    total_q = len(payload["mcqs"])
    cutoff = round(total_q * 0.7, 1)

    statements = [
        "begin;",
        f"delete from public.current_affairs where published_date = {sql_text(today_str)}::date;",
        f"""
        insert into public.current_affairs (
          published_date, category, title_en, title_bn, bullets_en, bullets_bn, is_published
        ) values (
          {sql_text(today_str)}::date,
          {sql_text(payload['category'])},
          {sql_text(payload['title_en'])},
          {sql_text(payload['title_bn'])},
          {sql_text(json.dumps(payload['bullets_en'], ensure_ascii=False))}::jsonb,
          {sql_text(json.dumps(payload['bullets_bn'], ensure_ascii=False))}::jsonb,
          true
        );
        """,
        f"delete from public.mock_tests where test_type = 'daily_quiz' and title_en = {sql_text(quiz_title_en)};",
        f"delete from public.questions where source_tag = {sql_text(source_tag)};",
        f"""
        with new_test as (
          insert into public.mock_tests (
            exam_id, title_en, title_bn, test_type, total_questions,
            duration_minutes, positive_marks, negative_marks, estimated_cutoff,
            is_free, is_published
          )
          select
            e.id,
            {sql_text(quiz_title_en)},
            {sql_text(quiz_title_bn)},
            'daily_quiz',
            {total_q},
            5,
            1.00,
            0.25,
            {cutoff},
            true,
            true
          from public.exams e
          where e.slug = 'wbcs-prelims'
          returning id
        )
        select id from new_test;
        """,
    ]

    for order_idx, q in enumerate(payload["mcqs"], start=1):
        statements.append(
            f"""
            with inserted_q as (
              insert into public.questions (
                exam_slug, section_slug, topic, question_format, difficulty,
                question_bn, question_en, options_bn, options_en, correct_index,
                explanation_bn, explanation_en, source_tag, status
              ) values (
                'wbcs-prelims',
                'current-events',
                {sql_text(q['topic'])},
                'mcq',
                'moderate',
                {sql_text(q['question_bn'])},
                {sql_text(q['question_en'])},
                {sql_text(json.dumps(q['options_bn'], ensure_ascii=False))}::jsonb,
                {sql_text(json.dumps(q['options_en'], ensure_ascii=False))}::jsonb,
                {q['correct_index']},
                {sql_text(q['explanation_bn'])},
                {sql_text(q['explanation_en'])},
                {sql_text(source_tag)},
                'published'
              )
              returning id
            )
            insert into public.mock_test_questions (
              mock_test_id, question_id, section_slug, question_order
            )
            select t.id, inserted_q.id, 'current-events', {order_idx}
            from inserted_q
            cross join (
              select id from public.mock_tests
              where test_type = 'daily_quiz' and title_en = {sql_text(quiz_title_en)}
              order by created_at desc
              limit 1
            ) as t;
            """
        )

    statements.append("commit;")
    run_supabase_sql("\n".join(statements))


def main() -> int:
    if not SUPABASE_TOKEN or not GEMINI_API_KEY:
        print("Missing SUPABASE_ACCESS_TOKEN or GEMINI_API_KEY; skipping.", file=sys.stderr)
        return 1

    today_str = ist_today().isoformat()
    print(f"[Daily CA] Checking feed for IST date: {today_str}")

    if not FORCE_REGENERATE:
        existing = run_supabase_sql(
            f"select id from public.current_affairs where published_date = {sql_text(today_str)}::date limit 1;"
        )
        if existing:
            print(f"[Daily CA] Capsule already published for {today_str}. Nothing to do.")
            return 0

    print("[Daily CA] Running Gemini grounded search...")
    notes = call_gemini_grounded(today_str)
    print("[Daily CA] Formatting bilingual capsule + 5 MCQs...")
    structured = call_gemini_structure(today_str, notes)
    validated = validate_payload(structured)
    print(
        f"[Daily CA] Inserting {len(validated['bullets_en'])} bullets & "
        f"{len(validated['mcqs'])} MCQs into Supabase..."
    )
    upsert_to_supabase(today_str, validated)
    print(f"[Daily CA] Successfully published Daily Current Affairs for {today_str}!")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
