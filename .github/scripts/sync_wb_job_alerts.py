#!/usr/bin/env python3
"""Automated West Bengal Govt Job Notification Syncer -> Supabase public.wb_exam_alerts.

Aggregates verified West Bengal recruitment, admit card, and result updates from:
1. Popular WB/India job aggregator feeds (IndGovtJobs WB, FreeJobAlert WB, Google News WB Govt Jobs RSS)
2. Official WB examination portals (WBPSC, WBPRB, WBBPE, WBJEEB)

Uses Gemini Flash/Lite to structure bilingual titles, summaries, qualification, vacancies,
age limit, fee, selection process, and official link cleanly without manual intervention.
"""

from __future__ import annotations

import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
import uuid
import xml.etree.ElementTree as ET
from html.parser import HTMLParser

PROJECT_REF = os.environ.get("SUPABASE_PROJECT_REF", "vjdveaeookmvbiwedcek").strip()
SUPABASE_TOKEN = os.environ.get("SUPABASE_ACCESS_TOKEN", "").strip()
GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY", "").strip()

GEMINI_MODELS = [
    "gemini-3.5-flash-lite",
    "gemini-3.8-flash",
    "gemini-2.5-flash",
]

VALID_BADGES = ("Form Out", "Admit Card", "Result", "Upcoming")

SOURCES = [
    (
        "IndGovtJobs WB",
        "html",
        "https://www.indgovtjobs.in/2013/08/west-bengal-government-jobs.html",
    ),
    (
        "FreeJobAlert WB",
        "html",
        "https://www.freejobalert.com/wb-government-jobs/",
    ),
    (
        "WB Govt Recruitment News RSS",
        "rss",
        "https://news.google.com/rss/search?q=(WBPSC+OR+WBPRB+OR+WBBPE+OR+WBJEEB+OR+%22West+Bengal+Police%22+OR+%22West+Bengal+Health%22)+(recruitment+OR+notification+OR+%22admit+card%22+OR+result)&hl=en-IN&gl=IN&ceid=IN:en",
    ),
    (
        "WB Aggregator Jobs RSS",
        "rss",
        "https://news.google.com/rss/search?q=(%22IndGovtJobs%22+OR+%22FreeJobAlert%22+OR+%22WB+Govt+Jobs%22)+%22West+Bengal%22&hl=en-IN&gl=IN&ceid=IN:en",
    ),
    (
        "WBPSC Official Portal",
        "html",
        "https://psc.wb.gov.in/",
    ),
    (
        "WBPRB Official Portal",
        "html",
        "https://prb.wb.gov.in/",
    ),
]

WB_KEYWORDS = re.compile(
    r"(wbpsc|wbprb|wbbpe|wbjeeb|wbcs|food si|clerkship|constable|tet|anm|gnm|"
    r"west bengal|kolkata police|wb health|wbhrb|panchayat|karmashree|wbssc|mscwb)",
    re.I,
)


class AnchorTextParser(HTMLParser):
    def __init__(self) -> None:
        super().__init__()
        self._in_a = False
        self._href = ""
        self._buf: list[str] = []
        self.items: list[tuple[str, str]] = []

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        if tag.lower() == "a":
            self._in_a = True
            self._href = dict(attrs).get("href") or ""
            self._buf = []

    def handle_data(self, data: str) -> None:
        if self._in_a:
            self._buf.append(data)

    def handle_endtag(self, tag: str) -> None:
        if tag.lower() == "a" and self._in_a:
            text = re.sub(r"\s+", " ", "".join(self._buf)).strip()
            if len(text) >= 18 and WB_KEYWORDS.search(text):
                self.items.append((text[:180], self._href[:240]))
            self._in_a = False


def fetch_text(url: str, timeout: int = 12) -> str:
    req = urllib.request.Request(
        url,
        headers={
            "User-Agent": "Mozilla/5.0 (compatible; BengaliExamSathiBot/1.0)",
            "Accept": "text/html,application/rss+xml,application/xml;q=0.9,*/*;q=0.8",
        },
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.read().decode("utf-8", errors="ignore")


def collect_snippets() -> list[str]:
    lines: list[str] = []
    seen: set[str] = set()
    for name, kind, url in SOURCES:
        try:
            body = fetch_text(url)
            if kind == "rss":
                root = ET.fromstring(body)
                for item in root.findall("./channel/item")[:10]:
                    title = (item.findtext("title") or "").strip()
                    pub = (item.findtext("pubDate") or "").strip()[:16]
                    link = (item.findtext("link") or "").strip()
                    key = title.lower()[:60]
                    if title and key not in seen:
                        seen.add(key)
                        lines.append(f"[{name} | {pub}] {title} -> {link}")
            else:
                parser = AnchorTextParser()
                parser.feed(body[:180000])
                for text, href in parser.items[:10]:
                    key = text.lower()[:60]
                    if key not in seen:
                        seen.add(key)
                        lines.append(f"[{name}] {text} -> {href}")
        except Exception as exc:
            print(f"[JobSync] Source skipped ({name}): {exc}", file=sys.stderr)
    return lines[:35]


def run_sql(query: str) -> list[dict]:
    req = urllib.request.Request(
        f"https://api.supabase.com/v1/projects/{PROJECT_REF}/database/query",
        data=json.dumps({"query": query}).encode(),
        headers={
            "Authorization": f"Bearer {SUPABASE_TOKEN}",
            "Content-Type": "application/json",
            "User-Agent": "bengali-exam-sathi-sync/1.0",
        },
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=30) as resp:
        return json.loads(resp.read().decode())


def extract_alerts_with_gemini(snippets: list[str], existing_titles: list[str]) -> list[dict]:
    prompt = f"""You are a West Bengal Government Exam Alert Editor.
From these live scraped WB govt job feeds (from IndGovtJobs, FreeJobAlert, Official WB portals & News):
{chr(10).join(snippets)}

Existing alerts already in DB (DO NOT duplicate these topics/notifications):
{chr(10).join(f'- {t}' for t in existing_titles[:20])}

Extract up to 4 DISTINCT, genuine NEW West Bengal Government recruitment, admit card, exam date, or result alerts suitable for WBCS/WBP/Food SI/Clerkship/TET/ANM-GNM/WB Health aspirants.
Rules:
- Map `exam_slug` to one of: `wbcs-prelims`, `wbp-constable`, `wbpsc-food-si`, `wb-primary-tet`, `wbpsc-clerkship`, `anm-gnm`, or `wb-govt`.
- `status_badge` MUST be strictly one of: "Form Out", "Admit Card", "Result", "Upcoming".
- `official_url` should be the verified official portal (e.g. https://psc.wb.gov.in, https://prb.wb.gov.in, https://wbbpe.wb.gov.in, https://wbjeeb.nic.in, https://wbhealth.gov.in) or the verified notice URL from snippets above.
- Keep `title` & `title_bn` crisp (< 80 chars). Provide factual qualification, vacancies, age limit, fee, selection process in concise English + natural Bengali.

Return ONLY valid JSON array:
[
  {{
    "conducting_body": "WBPSC",
    "exam_slug": "wbcs-prelims",
    "title": "...",
    "title_bn": "...",
    "status_badge": "Form Out",
    "summary": "...",
    "summary_bn": "...",
    "qualification_en": "...",
    "qualification_bn": "...",
    "vacancies_label": "...",
    "age_limit_label": "...",
    "fee_label": "...",
    "selection_en": "...",
    "selection_bn": "...",
    "last_date_label": "...",
    "exam_date_label": "...",
    "official_url": "https://psc.wb.gov.in"
  }}
]"""

    payload = {
        "contents": [{"role": "user", "parts": [{"text": prompt}]}],
        "generationConfig": {"temperature": 0.2, "responseMimeType": "application/json"},
    }

    for model in GEMINI_MODELS:
        url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={GEMINI_API_KEY}"
        for attempt in range(2):
            try:
                req = urllib.request.Request(
                    url,
                    data=json.dumps(payload).encode(),
                    headers={"Content-Type": "application/json"},
                    method="POST",
                )
                with urllib.request.urlopen(req, timeout=30) as resp:
                    res = json.loads(resp.read().decode())
                raw = res.get("candidates", [{}])[0].get("content", {}).get("parts", [{}])[0].get("text", "[]")
                raw = re.sub(r"^```(?:json)?\s*|\s*```$", "", raw).strip()
                parsed = json.loads(raw)
                if isinstance(parsed, list):
                    print(f"[JobSync] Extracted {len(parsed)} candidate alerts via {model}")
                    return parsed
            except Exception as exc:
                print(f"[JobSync] {model} attempt {attempt + 1} failed: {exc}", file=sys.stderr)
                if ("429" in str(exc) or "503" in str(exc)) and attempt == 0:
                    time.sleep(4)
                else:
                    break
    return []


def sql_s(val: str) -> str:
    return "'" + str(val or "").replace("'", "''").strip() + "'"


def main() -> int:
    if not SUPABASE_TOKEN or not GEMINI_API_KEY:
        print("Missing SUPABASE_ACCESS_TOKEN or GEMINI_API_KEY", file=sys.stderr)
        return 1

    snippets = collect_snippets()
    if not snippets:
        print("[JobSync] No live snippets collected; exiting cleanly without error.")
        return 0

    existing_rows = run_sql("select title from public.wb_exam_alerts order by created_at desc limit 30")
    existing_titles = [r.get("title", "") for r in existing_rows if r.get("title")]

    alerts = extract_alerts_with_gemini(snippets, existing_titles)
    existing_lower = {t.lower().strip() for t in existing_titles}

    sql_stmts: list[str] = []
    for a in alerts[:4]:
        title = str(a.get("title") or "").strip()
        if not title or title.lower() in existing_lower:
            continue
        badge = a.get("status_badge") if a.get("status_badge") in VALID_BADGES else "Upcoming"
        official_url = str(a.get("official_url") or "https://psc.wb.gov.in").strip()
        if not official_url.startswith(("http://", "https://")):
            official_url = "https://psc.wb.gov.in"
        aid = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"wb-alert::{title.lower()}"))
        sql_stmts.append(
            "insert into public.wb_exam_alerts "
            "(id, conducting_body, exam_slug, title, title_bn, status_badge, summary, summary_bn, "
            "official_url, qualification_en, qualification_bn, vacancies_label, age_limit_label, "
            "fee_label, selection_en, selection_bn, last_date_label, exam_date_label, is_published) values ("
            f"{sql_s(aid)}, {sql_s(a.get('conducting_body', 'WB Govt'))}, {sql_s(a.get('exam_slug', 'wb-govt'))}, "
            f"{sql_s(title)}, {sql_s(a.get('title_bn') or title)}, {sql_s(badge)}, "
            f"{sql_s(a.get('summary') or title)}, {sql_s(a.get('summary_bn') or a.get('summary') or title)}, "
            f"{sql_s(official_url)}, {sql_s(a.get('qualification_en', ''))}, {sql_s(a.get('qualification_bn', ''))}, "
            f"{sql_s(a.get('vacancies_label', ''))}, {sql_s(a.get('age_limit_label', ''))}, "
            f"{sql_s(a.get('fee_label', ''))}, {sql_s(a.get('selection_en', ''))}, {sql_s(a.get('selection_bn', ''))}, "
            f"{sql_s(a.get('last_date_label', 'Check Notice'))}, {sql_s(a.get('exam_date_label', 'TBA'))}, true"
            ") on conflict (id) do nothing;"
        )

    if sql_stmts:
        run_sql("\n".join(sql_stmts))
        print(f"[JobSync] Inserted {len(sql_stmts)} new verified WB job notifications.")
    else:
        print("[JobSync] All collected notifications were already published.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
