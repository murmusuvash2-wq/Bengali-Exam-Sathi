'use client';

import { useEffect, useState } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  LayoutDashboard,
  Layers,
  BellRing,
  Rocket,
  Flag,
  GraduationCap,
  LogOut,
  Lock,
  Menu,
  X,
} from 'lucide-react';
import { hasSupabaseEnv, supabase } from '@/lib/supabase';

const NAV_ITEMS = [
  { href: '/', shortLabel: 'Questions', label: 'Question Studio', icon: LayoutDashboard },
  { href: '/builder', shortLabel: 'Mock Test', label: 'Mock Test Builder', icon: Layers },
  { href: '/alerts', shortLabel: 'Alerts & CA', label: 'CA & Job Alerts', icon: BellRing },
  { href: '/reports', shortLabel: 'Reports', label: 'Reported Questions', icon: Flag },
  { href: '/releases', shortLabel: 'Releases', label: 'GitHub Releases & OTA', icon: Rocket },
];

export function AdminShell({
  title,
  subtitle,
  action,
  children,
}: {
  title: string;
  subtitle?: string;
  action?: React.ReactNode;
  children: React.ReactNode;
}) {
  const pathname = usePathname();
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [authState, setAuthState] = useState<'loading' | 'authorized' | 'login'>(
    hasSupabaseEnv ? 'loading' : 'authorized'
  );
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [authError, setAuthError] = useState('');
  const [submitting, setSubmitting] = useState(false);

  async function verifyAdminSession() {
    if (!supabase) {
      setAuthState('authorized');
      return;
    }
    const { data: sessionData } = await supabase.auth.getSession();
    const user = sessionData.session?.user;
    if (!user) {
      setAuthState('login');
      return;
    }
    const { data: adminRow } = await supabase
      .from('admin_users')
      .select('role')
      .eq('user_id', user.id)
      .maybeSingle();

    if (!adminRow) {
      setAuthError('Signed-in account is not listed in public.admin_users.');
      await supabase.auth.signOut();
      setAuthState('login');
      return;
    }
    setAuthState('authorized');
  }

  useEffect(() => {
    if (!hasSupabaseEnv) return;
    verifyAdminSession();
  }, []);

  useEffect(() => {
    setDrawerOpen(false);
  }, [pathname]);

  useEffect(() => {
    if (!drawerOpen) return;
    function onKeyDown(e: KeyboardEvent) {
      if (e.key === 'Escape') setDrawerOpen(false);
    }
    window.addEventListener('keydown', onKeyDown);
    return () => window.removeEventListener('keydown', onKeyDown);
  }, [drawerOpen]);

  async function handleAdminSignIn(e: React.FormEvent) {
    e.preventDefault();
    if (!supabase) return;
    setSubmitting(true);
    setAuthError('');
    const { error } = await supabase.auth.signInWithPassword({ email, password });
    if (error) {
      setAuthError(error.message);
      setSubmitting(false);
      return;
    }
    await verifyAdminSession();
    setSubmitting(false);
  }

  async function handleSignOut() {
    if (!supabase) return;
    await supabase.auth.signOut();
    setAuthState('login');
  }

  if (authState === 'loading') {
    return (
      <div className="min-h-screen flex items-center justify-center bg-[#F7F8FA] text-sm text-[#5C6476] px-4 text-center">
        Verifying Exam Sathi Admin session...
      </div>
    );
  }

  if (authState === 'login') {
    return (
      <div className="min-h-screen flex items-center justify-center bg-[#F7F8FA] px-4 py-8">
        <form
          onSubmit={handleAdminSignIn}
          className="w-full max-w-md bg-white rounded-2xl border border-[#E3E7F0] p-6 sm:p-7 space-y-4 shadow-sm"
        >
          <div className="flex items-center gap-3">
            <div className="w-11 h-11 rounded-xl bg-[#1E3A8A] text-white flex items-center justify-center shrink-0">
              <Lock className="w-5 h-5" />
            </div>
            <div>
              <h1 className="text-lg font-bold text-[#141824]">Exam Sathi Admin Sign In</h1>
              <p className="text-xs text-[#5C6476]">Manage WB Exam Questions & Tests on Mobile</p>
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold mb-1.5">Admin Email</label>
            <input
              type="email"
              required
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="admin@example.com"
              className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3.5 py-2.5 text-base sm:text-sm"
            />
          </div>

          <div>
            <label className="block text-xs font-semibold mb-1.5">Password</label>
            <input
              type="password"
              required
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3.5 py-2.5 text-base sm:text-sm"
            />
          </div>

          {authError && (
            <p className="text-xs text-[#B91C1C] font-medium">{authError}</p>
          )}

          <button
            type="submit"
            disabled={submitting}
            className="w-full min-h-[46px] bg-[#1E3A8A] text-white text-sm font-semibold py-2.5 rounded-xl disabled:opacity-60"
          >
            {submitting ? 'Signing In...' : 'Sign In to Admin Portal'}
          </button>
        </form>
      </div>
    );
  }

  const sidebarContent = (
    <div className="flex flex-col h-full">
      <div className="p-5 border-b border-[#E3E7F0] flex items-center justify-between gap-3">
        <div className="flex items-center gap-3 min-w-0">
          <div className="w-10 h-10 rounded-xl bg-[#1E3A8A] text-white flex items-center justify-center shrink-0">
            <GraduationCap className="w-5 h-5" />
          </div>
          <div className="min-w-0">
            <div className="font-bold text-sm text-[#141824] truncate">Exam Sathi Admin</div>
            <div className="text-xs text-[#5C6476] truncate">WB Govt Exam Portal</div>
          </div>
        </div>
        <button
          type="button"
          onClick={() => setDrawerOpen(false)}
          aria-label="Close navigation menu"
          className="lg:hidden min-h-[44px] min-w-[44px] inline-flex items-center justify-center rounded-xl text-[#5C6476] hover:bg-[#F7F8FA]"
        >
          <X className="w-5 h-5" />
        </button>
      </div>

      <nav className="p-3 space-y-1 flex-1 overflow-y-auto">
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const active = pathname === item.href;
          return (
            <Link
              key={item.href}
              href={item.href}
              onClick={() => setDrawerOpen(false)}
              className={`min-h-[44px] flex items-center gap-3 px-3.5 py-2.5 rounded-xl text-sm font-medium transition ${
                active
                  ? 'bg-[#E8EEFF] text-[#1E3A8A] font-semibold'
                  : 'text-[#5C6476] hover:bg-[#F7F8FA]'
              }`}
            >
              <Icon className="w-4 h-4 shrink-0" />
              <span>{item.label}</span>
            </Link>
          );
        })}
      </nav>

      <div className="p-4 m-3 rounded-xl border border-[#E3E7F0] bg-[#F7F8FA] text-xs space-y-2">
        <div className="font-semibold text-[#141824]">Supabase Status</div>
        <div className="flex items-center gap-2 text-[#5C6476]">
          <span
            className={`w-2 h-2 rounded-full shrink-0 ${
              hasSupabaseEnv ? 'bg-emerald-600' : 'bg-amber-500'
            }`}
          />
          <span className="truncate">
            {hasSupabaseEnv ? 'Connected (Live Sync)' : 'Preview Mode (Set .env.local)'}
          </span>
        </div>
        {hasSupabaseEnv && (
          <button
            type="button"
            onClick={handleSignOut}
            className="min-h-[40px] inline-flex items-center gap-1.5 text-[#B91C1C] font-semibold pt-1"
          >
            <LogOut className="w-3.5 h-3.5" />
            Sign Out
          </button>
        )}
      </div>
    </div>
  );

  return (
    <div className="min-h-screen flex flex-col lg:flex-row bg-[#F7F8FA] text-[#141824]">
      {/* Desktop Sidebar */}
      <aside className="hidden lg:flex lg:w-64 bg-white border-r border-[#E3E7F0] flex-col shrink-0 sticky top-0 h-screen">
        {sidebarContent}
      </aside>

      {/* Mobile Slide-Over Drawer */}
      {drawerOpen && (
        <div
          id="admin-drawer"
          role="dialog"
          aria-modal="true"
          aria-label="Admin navigation menu"
          className="fixed inset-0 z-50 lg:hidden flex"
        >
          <button
            type="button"
            aria-label="Close menu backdrop"
            onClick={() => setDrawerOpen(false)}
            className="fixed inset-0 bg-black/40 backdrop-blur-[1px]"
          />
          <aside className="relative z-10 w-[min(18.5rem,82vw)] max-w-full bg-white h-full shadow-2xl overscroll-contain">
            {sidebarContent}
          </aside>
        </div>
      )}

      {/* Main Content */}
      <main className="flex-1 min-w-0 pb-24 lg:pb-8">
        <header className="sticky top-0 z-30 bg-white/95 backdrop-blur border-b border-[#E3E7F0] px-4 sm:px-6 py-3 sm:py-4">
          <div className="flex items-start sm:items-center justify-between gap-3">
            <div className="flex items-start sm:items-center gap-2.5 min-w-0">
              <button
                type="button"
                aria-label="Open menu"
                aria-expanded={drawerOpen}
                aria-controls="admin-drawer"
                onClick={() => setDrawerOpen(true)}
                className="lg:hidden min-h-[44px] min-w-[44px] -ml-1.5 inline-flex items-center justify-center rounded-xl border border-[#E3E7F0] bg-[#F7F8FA] text-[#141824] shrink-0"
              >
                <Menu className="w-5 h-5" />
              </button>
              <div className="min-w-0">
                <h1 className="text-base sm:text-xl font-bold text-[#141824] leading-snug truncate">
                  {title}
                </h1>
                {subtitle && (
                  <p className="text-xs text-[#5C6476] mt-0.5 line-clamp-2">{subtitle}</p>
                )}
              </div>
            </div>
            <div className="flex items-center gap-2 shrink-0 flex-wrap justify-end">
              <span className="hidden md:inline-flex text-xs font-medium px-3 py-1.5 rounded-full bg-[#E8EEFF] text-[#1E3A8A]">
                APK + Play Store AAB Ready
              </span>
              {action}
            </div>
          </div>
        </header>

        <div className="p-4 sm:p-6 max-w-7xl mx-auto">{children}</div>
      </main>

      {/* Mobile Bottom Navigation Bar */}
      <nav
        aria-label="Mobile quick navigation"
        className="lg:hidden fixed bottom-0 inset-x-0 z-40 bg-white border-t border-[#E3E7F0] px-2 pt-1.5 pb-[max(0.4rem,env(safe-area-inset-bottom))] grid grid-cols-4 gap-1 shadow-[0_-4px_20px_rgba(0,0,0,0.05)]"
      >
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const active = pathname === item.href;
          return (
            <Link
              key={item.href}
              href={item.href}
              className={`min-h-[46px] flex flex-col items-center justify-center rounded-xl px-1 py-1 text-[11px] font-semibold transition ${
                active
                  ? 'bg-[#E8EEFF] text-[#1E3A8A]'
                  : 'text-[#5C6476] hover:bg-[#F7F8FA]'
              }`}
            >
              <Icon className="w-4 h-4 mb-0.5" />
              <span className="truncate max-w-full">{item.shortLabel}</span>
            </Link>
          );
        })}
      </nav>
    </div>
  );
}
