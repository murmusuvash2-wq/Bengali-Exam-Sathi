'use client';

import { useState } from 'react';
import { Rocket } from 'lucide-react';
import { AdminShell } from '@/components/AdminShell';
import { supabase } from '@/lib/supabase';

export default function ReleasesPage() {
  const [versionName, setVersionName] = useState('1.0.12');
  const [buildNumber, setBuildNumber] = useState('12');
  const [releaseFlavor, setReleaseFlavor] = useState('both');
  const [forceUpdate, setForceUpdate] = useState(false);
  const [status, setStatus] = useState('');

  async function triggerBuild() {
    setStatus('Triggering GitHub Actions workflow...');
    if (!supabase) {
      setStatus(
        'Preview mode: Configure Supabase + GITHUB_WORKFLOW_PAT secret to trigger builds from Admin Panel.'
      );
      return;
    }
    const { data, error } = await supabase.functions.invoke('trigger-github-build', {
      body: { versionName, buildNumber, releaseFlavor, forceUpdate },
    });
    setStatus(error ? error.message : data?.message ?? 'Workflow dispatched.');
  }

  return (
    <AdminShell
      title="GitHub Releases & OTA"
      subtitle="Build signed GitHub APK (OTA auto-update) and Play Store AAB"
    >
      <div className="bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-6 max-w-xl space-y-4">
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
          <div>
            <label className="block text-xs font-semibold mb-1">Version Name</label>
            <input
              value={versionName}
              onChange={(e) => setVersionName(e.target.value)}
              className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm font-mono"
            />
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">Build Number</label>
            <input
              value={buildNumber}
              onChange={(e) => setBuildNumber(e.target.value)}
              className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm font-mono"
            />
          </div>
        </div>

        <div>
          <label className="block text-xs font-semibold mb-1">Target Flavor</label>
          <select
            value={releaseFlavor}
            onChange={(e) => setReleaseFlavor(e.target.value)}
            className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
          >
            <option value="both">Both (GitHub Release APK + Play Store AAB)</option>
            <option value="github">GitHub Release APK only (OTA enabled)</option>
            <option value="playstore">Play Store AAB only (Play compliant)</option>
          </select>
        </div>

        <label className="flex items-center gap-2.5 text-xs sm:text-sm font-medium min-h-[40px]">
          <input
            type="checkbox"
            checked={forceUpdate}
            onChange={(e) => setForceUpdate(e.target.checked)}
            className="w-4 h-4"
          />
          Mark this release as Force Update in Supabase
        </label>

        <button
          type="button"
          onClick={triggerBuild}
          className="w-full sm:w-auto min-h-[46px] inline-flex items-center justify-center gap-2 bg-[#1E3A8A] text-white text-sm font-semibold px-5 py-2.5 rounded-xl"
        >
          <Rocket className="w-4 h-4" />
          Trigger GitHub Actions Build
        </button>

        {status && <p className="text-xs sm:text-sm text-[#1E3A8A] font-medium">{status}</p>}
      </div>
    </AdminShell>
  );
}
