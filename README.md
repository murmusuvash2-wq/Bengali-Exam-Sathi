# Bengali Exam Sathi (West Bengal State Govt Exam Prep)

Complete platform for **WBCS, WBP Constable/SI, WBPSC Food SI, Clerkship, and Primary TET** aspirants:
- **Flutter Android App (`mobile_app/`)**: Bilingual (বাংলা + EN) mock tests, official exam section splits & negative marking, `fl_chart` analytics, AI Sathi Tutor, Study Vault (Daily CA with TTS, WB GK, WBP PET stopwatch, offline PDFs), plus dual `github` (APK + GitHub OTA) & `playstore` (`.aab`) flavors.
- **Web Admin Panel (`admin_panel/`)**: Free-tier Next.js + Tailwind portal for AI Bilingual MCQ generation, Official Pattern Mock Builder, Job Alerts CMS, and GitHub Release trigger.
- **Supabase Backend (`supabase/`)**: PostgreSQL schema with Row Level Security, official WB exam presets & seed questions, plus Gemini AI Edge Functions.
- **GitHub Actions CI/CD (`.github/workflows/android-release.yml`)**: Builds both signed `.apk` (published to GitHub Releases) and `.aab` (Play Store ready) on every push/tag.

## Quick Setup
1. **Supabase:** Run `supabase/migrations/001_schema.sql` and `002_seed_wb_exams.sql` in a free Mumbai (`ap-south-1`) project, then deploy `supabase/functions/*` with `GEMINI_API_KEY`.
2. **GitHub Secrets (for Release Signing & Live Sync):**
   - `SUPABASE_URL`, `SUPABASE_ANON_KEY`
   - `KEYSTORE_BASE64`, `KEY_ALIAS`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD`
3. **Admin Panel (Free Vercel Hosting):** Connect `admin_panel/` on Vercel with `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`.
