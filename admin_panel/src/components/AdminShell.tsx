'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  LayoutDashboard,
  Layers,
  BellRing,
  Rocket,
  GraduationCap,
} from 'lucide-react';
import { hasSupabaseEnv } from '@/lib/supabase';

const NAV_ITEMS = [
  { href: '/', label: 'Dashboard & AI Studio', icon: LayoutDashboard },
  { href: '/builder', label: 'Mock Test Builder', icon: Layers },
  { href: '/alerts', label: 'CA & Job Alerts', icon: BellRing },
  { href: '/releases', label: 'GitHub Releases & OTA', icon: Rocket },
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

  return (
    <div className="min-h-screen flex bg-[#F7F8FA] text-[#141824]">
      <aside className="w-64 bg-white border-r border-[#E3E7F0] flex flex-col shrink-0">
        <div className="p-5 border-b border-[#E3E7F0] flex items-center gap-3">
          <div className="w-10 h-10 rounded-xl bg-[#1E3A8A] text-white flex items-center justify-center">
            <GraduationCap className="w-5 h-5" />
          </div>
          <div>
            <div className="font-bold text-sm text-[#141824]">Exam Sathi Admin</div>
            <div className="text-xs text-[#5C6476]">WB Govt Exam Portal</div>
          </div>
        </div>

        <nav className="p-3 space-y-1 flex-1">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const active = pathname === item.href;
            return (
              <Link
                key={item.href}
                href={item.href}
                className={`flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium transition ${
                  active
                    ? 'bg-[#E8EEFF] text-[#1E3A8A] font-semibold'
                    : 'text-[#5C6476] hover:bg-[#F7F8FA]'
                }`}
              >
                <Icon className="w-4 h-4" />
                {item.label}
              </Link>
            );
          })}
        </nav>

        <div className="p-4 m-3 rounded-xl border border-[#E3E7F0] bg-[#F7F8FA] text-xs">
          <div className="font-semibold text-[#141824] mb-1">Supabase Status</div>
          <div className="flex items-center gap-2 text-[#5C6476]">
            <span
              className={`w-2 h-2 rounded-full ${
                hasSupabaseEnv ? 'bg-emerald-600' : 'bg-amber-500'
              }`}
            />
            {hasSupabaseEnv ? 'Connected (ap-south-1)' : 'Preview Mode (Set .env.local)'}
          </div>
        </div>
      </aside>

      <main className="flex-1 min-w-0">
        <header className="bg-white border-b border-[#E3E7F0] px-6 py-4 flex items-center justify-between gap-4">
          <div>
            <h1 className="text-xl font-bold text-[#141824]">{title}</h1>
            {subtitle && <p className="text-xs text-[#5C6476] mt-0.5">{subtitle}</p>}
          </div>
          <div className="flex items-center gap-3">
            <span className="text-xs font-medium px-3 py-1.5 rounded-full bg-[#E8EEFF] text-[#1E3A8A]">
              APK + Play Store AAB Ready
            </span>
            {action}
          </div>
        </header>

        <div className="p-6 max-w-7xl mx-auto">{children}</div>
      </main>
    </div>
  );
}
