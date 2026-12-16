# Supabase Setup Guide (100% Free Tier)

1. Go to [supabase.com](https://supabase.com), create a free project in **Mumbai (`ap-south-1`)**.
2. Open **SQL Editor** and run in order:
   - `supabase/migrations/001_schema.sql`
   - `supabase/migrations/002_seed_wb_exams.sql`
3. In **Authentication → Users**, create/sign in with your admin email, copy your `User UID`, and run:
   ```sql
   insert into public.admin_users (user_id, email, role)
   values ('YOUR-USER-UID', 'your-email@example.com', 'super_admin');
   ```
4. Deploy Edge Functions (`supabase functions deploy ai-tutor`, `ai-generate-mcqs`, `trigger-github-build`) and set secrets:
   ```bash
   supabase secrets set GEMINI_API_KEY=your_gemini_key
   supabase secrets set GITHUB_WORKFLOW_PAT=your_github_pat_with_workflow_scope
   ```
5. Copy `Project URL` and `anon public key` from **Project Settings → API** for the Flutter app and Admin Panel `.env.local`.
