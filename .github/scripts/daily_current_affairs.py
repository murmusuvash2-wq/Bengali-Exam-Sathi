#!/usr/bin/env python3
"""Daily West Bengal & National Current Affairs generator and Supabase feeder.

Runs at 6:00 AM IST via GitHub Actions (or manually via workflow_dispatch).
1. Fetches live verified India & West Bengal exam-relevant headlines from public RSS feeds.
2. Uses Gemini Flash / Flash-Lite (with multi-model fallback) to produce:
   - 1 bilingual Daily Exam Capsule (public.current_affairs)
   - 5 bilingual MCQs (public.questions)
   - 1 linked daily_quiz mock test (public.mock_tests + public.mock_test_questions)
"""

from __future__ import annotations

import datetime as dt
import html
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
import xml.etree.ElementTree as ET

PROJECT_REF = os.environ.get("SUPABASE_PROJECT_REF", "vjdveaeookmvbiwedcek").strip()
SUPABASE_TOKEN = os.environ.get("SUPABASE_ACCESS_TOKEN", "").strip()
GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY", "").strip()
FORCE_REGENERATE = os.environ.get("FORCE_REGENERATE", "false").strip().lower() == "true"

GEMINI_MODELS = [
    "gemini-3.5-flash-lite",
    "gemini-3.8-flash",
    "gemini-2.5-flash",
]

RSS_FEEDS = [
    (
        "WB Govt Schemes & State GK",
        "https://news.google.com/rss/search?q=%22West+Bengal%22+(scheme+OR+GI+tag+OR+metro+OR+budget+OR+Nabanna+OR+award+OR+sanctuary)&hl=en-IN&gl=IN&ceid=IN:en",
    ),
    (
        "National Policy, RBI & Appointments",
        "https://news.google.com/rss/search?q=(PIB+OR+RBI+OR+appointed+OR+Union+Cabinet+OR+%22Supreme+Court%22+OR+commission)+India&hl=en-IN&gl=IN&ceid=IN:en",
    ),
    (
        "ISRO, Defence, Awards & Sports",
        "https://news.google.com/rss/search?q=(ISRO+OR+DRDO+OR+%22Padma%22+OR+%22Sahitya+Akademi%22+OR+index+ranking+OR+Asian+Games+OR+champion)+India&hl=en-IN&gl=IN&ceid=IN:en",
    ),
]


def ist_today() -> dt.date:
    now_ist = dt.datetime.now(dt.timezone.utc) + dt.timedelta(hours=5, minutes=30)
    return now_ist.date()


def http_request(
    url: str,
    payload: dict | None = None,
    headers: dict | None = None,
    method: str = "GET",
) -> bytes:
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    req_headers = {"User-Agent": "BengaliExamSathi-DailyCA/1.0"}
    if headers:
        req_headers.update(headers)
    req = urllib.request.Request(url, data=data, headers=req_headers, method=method)
    with urllib.request.urlopen(req, timeout=90) as resp:
        return resp.read()


def http_json(
    url: str,
    payload: dict | None = None,
    headers: dict | None = None,
    method: str = "POST",
) -> object:
    try:
        raw = http_request(url, payload=payload, headers=headers, method=method).decode("utf-8")
        return json.loads(raw) if raw else {}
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


def fetch_rss_headlines() -> list[str]:
    """Fetches recent West Bengal & National headlines via free RSS feeds (no API quota)."""
    headlines: list[str] = []
    for section, url in RSS_FEEDS:
        try:
            raw_xml = http_request(url, method="GET")
            root = ET.fromstring(raw_xml)
            count = 0
            for item in root.findall(".//item"):
                title_el = item.find("title")
                pub_el = item.find("pubDate")
                if title_el is None or not title_el.text:
                    continue
                clean_title = html.unescape(re.sub(r"\s+", " ", title_el.text)).strip()
                pub_str = pub_el.text.strip() if (pub_el is not None and pub_el.text) else ""
                headlines.append(f"[{section}] {clean_title} ({pub_str})")
                count += 1
                if count >= 6:
                    break
        except Exception as exc:
            print(f"[Daily CA] Warning: RSS fetch failed for {section}: {exc}", file=sys.stderr)
    return headlines


def generate_bilingual_payload(today_str: str, headlines: list[str]) -> dict:
    news_context = "\n".join(headlines) if headlines else f"Focus on general West Bengal & National govt developments around {today_str}."
    prompt = f"""You are a Senior West Bengal Govt Exam Current Affairs Editor (WBCS, WBP Constable/SI, WBPSC Food SI, Clerkship, Primary TET).
Today's IST date: {today_str}.

Verified Live Headlines (strictly select ONLY high-yield competitive exam facts: Govt Schemes, Constitutional/Legal rulings, RBI Policy, ISRO/DRDO, Major Appointments, National/International Awards, Global Indices, Sports Winners, WB State initiatives):
{news_context}

Task:
Produce 1 Daily Current Affairs Capsule (7 crisp English bullet points) AND 5 high-yield bilingual MCQs with plausible distractors and factual explanations.
Strict Rules:
- REJECT and EXCLUDE private corporate deals, real-estate investments, routine local seminars/workshops, crime reports, party-political remarks, and entertainment gossip.
- Format each bullet_en cleanly as "[Category] Concise factual exam statement with key name/number/place/date." (Keep bullets_en sharp, direct, exam-ready English — do NOT make awkward literal translations; provide concise accurate bullets_bn matching length 7).
- Do NOT invent mnemonic/shortcut tricks for GK or Current Affairs explanations.
- correct_index MUST be 0, 1, 2, or 3.

Return ONLY valid JSON matching this schema:
{{
  "title_en": "WB & National Daily CA Capsule — {today_str}",
  "title_bn": "দৈনিক বাংলা ও জাতীয় সাম্প্রতিক ঘটনাবলি — {today_str}",
  "category": "West Bengal & National",
  "bullets_en": ["..."],
  "bullets_bn": ["..."],
  "mcqs": [
    {{
      "topic": "Topic tag",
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

    body = {
        "contents": [{"role": "user", "parts": [{"text": prompt}]}],
        "generationConfig": {
            "temperature": 0.2,
            "responseMimeType": "application/json",
        },
    }

    last_err: Exception | None = None
    for model in GEMINI_MODELS:
        endpoint = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={GEMINI_API_KEY}"
        for attempt in range(2):
            try:
                res = http_json(endpoint, body, headers={"Content-Type": "application/json"}, method="POST")
                raw = (
                    res.get("candidates", [{}])[0]
                    .get("content", {})
                    .get("parts", [{}])[0]
                    .get("text", "")
                    .strip()
                )
                raw = re.sub(r"^```(?:json)?\s*|\s*```$", "", raw).strip()
                if raw:
                    print(f"[Daily CA] Generated structured JSON via {model}")
                    return json.loads(raw)
            except Exception as exc:
                last_err = exc
                print(f"[Daily CA] Model {model} attempt {attempt + 1} failed: {exc}", file=sys.stderr)
                if ("429" in str(exc) or "503" in str(exc) or "500" in str(exc)) and attempt == 0:
                    time.sleep(5)
                else:
                    break
    raise RuntimeError(f"All Gemini models failed: {last_err}")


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
                    "explanation_bn": str(item.get("explanation_bn", "")).strip()
                    or "সঠিক উত্তরটি ব্যাখ্যা অনুযায়ী প্রযোজ্য।",
                    "explanation_en": str(item.get("explanation_en", "")).strip()
                    or "Verified from today's current affairs brief.",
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
        where e.slug = 'wbcs-prelims';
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

    print("[Daily CA] Fetching RSS headlines...")
    headlines = fetch_rss_headlines()
    print(f"[Daily CA] Collected {len(headlines)} RSS items. Calling Gemini...")
    structured = generate_bilingual_payload(today_str, headlines)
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
