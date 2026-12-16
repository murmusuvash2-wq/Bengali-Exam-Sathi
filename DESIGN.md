# Design System: Bengali Exam Sathi

## 1. Visual Theme & Atmosphere
An editorial-grade, calm, authoritative academic workspace tailored for West Bengal State Government exam aspirants (WBCS, WBP, WBPSC Food SI, Clerkship, Primary TET). The interface balances "Daily App Balanced" clarity (Density 5/10) with clean asymmetric hierarchy, generous whitespace, and crisp bilingual (Bengali + English) legibility designed for hours of distraction-free study and timed mock tests.

## 2. Color Palette & Roles
- **Scholar Canvas** (`#F7F8FA`) — Primary light-mode background surface
- **Pure Paper Surface** (`#FFFFFF`) — Elevated cards, question containers, and sheets
- **Charcoal Ink** (`#141824`) — Primary headlines and question text (never pure `#000000`)
- **Slate Muted** (`#5C6476`) — Secondary metadata, marks labels, and subtitles
- **Whisper Hairline** (`#E3E7F0`) — 1px structural card borders and list dividers
- **Deep Bengal Indigo** (`#1E3A8A`) — Primary brand authority color, active navigation, primary buttons, and academic headers
- **Saffron Accent** (`#D97706`) — Single warm accent for study streaks, readiness highlights, and priority alerts (saturation < 80%, no neon glows)
- **Semantic Feedback** — Correct Green (`#15803D` / `#DCFCE7` tint), Incorrect Crimson (`#B91C1C` / `#FEE2E2` tint), Review Amber (`#B45309` / `#FEF3C7` tint)
- **Dark Mode Counterparts** — Deep Slate Canvas (`#0F1420`), Elevated Dark Card (`#182032`), Crisp Off-White Ink (`#E8ECF4`)

## 3. Typography Rules
- **Display & Headings:** `Outfit` — Track-tight, weight-driven hierarchy (`600`–`700`), calm authority without oversized shouting
- **Body & Bengali Script:** `Noto Sans` (paired with `Hind Siliguri` in Flutter) — Minimum `15px`–`16px` for Bengali questions and explanations with `1.55` line height for effortless long-form reading
- **Numeric & Timers:** `JetBrains Mono` — Tabular numerals for countdown timers, negative-marking scores, accuracy percentages, and ranks
- **Banned:** `Inter`, generic system serifs (`Times New Roman`, `Georgia`), and decorative script fonts

## 4. Component Stylings
- **Buttons:** Tactile pill or softly rounded (`12px` radius) buttons, minimum `48px` height, flat fill with subtle `-1px` press feedback. Zero neon outer glows.
- **Cards:** Soft `16px`–`20px` rounded corners, `1px` Whisper Hairline border (`#E3E7F0`), ultra-soft diffused shadow (`rgba(20, 24, 36, 0.04)`). High-density lists use clean hairline dividers instead of stacked boxes.
- **MCQ Option Tiles:** Full-width `52px+` tall selectable cards with circular `A / B / C / D` badges, clear selected Indigo border, and instant Correct/Wrong semantic tinting in solutions.
- **Inputs & Chips:** Clean `12px` rounded search bars and filter pills (`Full Mock`, `PYP`, `WBCS`, `WBP`, `Food SI`, `TET`), label above input.
- **Loading States:** Layout-matched skeleton shimmer placeholders — no bare circular spinners.

## 5. Layout Principles
- **8px Spacing Grid:** Consistent `16px` horizontal screen gutters, `12px`–`16px` vertical card gaps, and `20px` internal card padding.
- **Clean Spatial Zones:** Never overlap text over photos or badges over question content. Every interactive target is at least `44px × 44px`.
- **Single-Focus Exam Mode:** During live mock tests, bottom navigation and promotional clutter are completely hidden; only Timer, Bilingual Toggle (`বাংলা / EN`), Question Palette trigger, Question Card, and Previous/Next controls remain visible.

## 6. Motion & Interaction
- Crisp `200ms`–`280ms` ease-out transitions for tab switches and question slides.
- Subtle haptic pulse + check animation on correct daily quiz answers; celebratory Lottie burst only on high-scoring test completion.

## 7. Anti-Patterns (Banned)
- No AI purple/cyan neon gradients or glowing buttons
- No `Inter` font or pure black `#000000`
- No dense ad banners inside live mock tests
- No tiny Bengali text under `14px`
- No fabricated metrics or cluttered "3 equal colorful gradient boxes" dashboards
