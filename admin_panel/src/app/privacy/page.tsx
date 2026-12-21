import type { Metadata } from 'next';
import Link from 'next/link';

export const metadata: Metadata = {
  title: 'Privacy Policy & Terms — Bengali Exam Sathi',
  description:
    'Privacy Policy, data usage, and self-service account deletion guide for Bengali Exam Sathi.',
};

export default function PrivacyPolicyPage() {
  return (
    <main className="min-h-screen bg-[#F7F8FA] text-[#141824] px-4 py-10">
      <article className="mx-auto max-w-2xl rounded-2xl border border-[#E3E7F0] bg-white p-6 sm:p-10 shadow-sm space-y-6">
        <header className="space-y-2 border-b border-[#E3E7F0] pb-5">
          <p className="text-xs font-semibold uppercase tracking-wider text-[#1E3A8A]">
            Bengali Exam Sathi
          </p>
          <h1 className="text-2xl sm:text-3xl font-bold tracking-tight">
            Privacy Policy &amp; Terms of Service
          </h1>
          <p className="text-sm text-[#5C6476]">
            Effective Date: December 21, 2026 • West Bengal State Govt Exam Preparation App
          </p>
        </header>

        <section className="space-y-2">
          <h2 className="text-lg font-semibold">1. Information We Collect</h2>
          <p className="text-sm leading-relaxed text-[#333B4D]">
            When you create an account via Google Sign-In or Email, we store only the
            profile details needed to personalize your preparation and West Bengal rank list:
            full name, email address, selected district in West Bengal, target exam (e.g.,
            WBCS, WBP, Food SI, Primary TET, Clerkship, ANM/GNM), daily practice goal, and
            mock test scores/progress. Guest mode stores practice data only on your device.
          </p>
        </section>

        <section className="space-y-2">
          <h2 className="text-lg font-semibold">2. How We Use Your Data</h2>
          <ul className="list-disc pl-5 text-sm leading-relaxed text-[#333B4D] space-y-1">
            <li>Syncing mock test progress, streaks, bookmarks, and topic accuracy across devices.</li>
            <li>Computing anonymized state and district leaderboard rankings.</li>
            <li>Answering exam doubts and evaluating descriptive answers in AI Sathi (only your prompt/question text is processed; personal email or credentials are never shared with AI models).</li>
            <li>We never sell, rent, or trade your personal data to third-party advertisers.</li>
          </ul>
        </section>

        <section className="space-y-2">
          <h2 className="text-lg font-semibold">3. Data Storage &amp; Security</h2>
          <p className="text-sm leading-relaxed text-[#333B4D]">
            Account data is stored on Supabase (Mumbai region, <code>ap-south-1</code>)
            protected by Row Level Security (RLS) and HTTPS/TLS encryption in transit.
          </p>
        </section>

        <section className="space-y-2">
          <h2 className="text-lg font-semibold">4. Account &amp; Data Deletion</h2>
          <p className="text-sm leading-relaxed text-[#333B4D]">
            You can permanently delete your account and all synced mock history directly inside
            the app under <strong>Settings &amp; Updates → Delete Account</strong>. Once confirmed,
            your profile, test attempts, bookmarks, and login record are erased immediately.
          </p>
        </section>

        <section className="space-y-2">
          <h2 className="text-lg font-semibold">5. Disclaimer &amp; Official Sources</h2>
          <p className="text-sm leading-relaxed text-[#333B4D]">
            Bengali Exam Sathi is an independent exam preparation platform and is not
            affiliated with WBPSC, WBPRB, WBBPE, WBJEEB, or the Government of West Bengal.
            Always verify official recruitment deadlines on official board portals.
          </p>
        </section>

        <section className="space-y-2">
          <h2 className="text-lg font-semibold">6. Contact</h2>
          <p className="text-sm leading-relaxed text-[#333B4D]">
            For privacy or account requests, email{' '}
            <a
              href="mailto:murmu9064@gmail.com"
              className="font-medium text-[#1E3A8A] underline"
            >
              murmu9064@gmail.com
            </a>
            .
          </p>
        </section>

        <footer className="border-t border-[#E3E7F0] pt-4 text-xs text-[#5C6476] flex items-center justify-between">
          <span>Bengali Exam Sathi</span>
          <Link href="/" className="text-[#1E3A8A] font-medium hover:underline">
            Admin Portal →
          </Link>
        </footer>
      </article>
    </main>
  );
}
