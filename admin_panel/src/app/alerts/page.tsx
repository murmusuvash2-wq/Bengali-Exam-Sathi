'use client';

import { useState } from 'react';
import { AdminShell } from '@/components/AdminShell';
import { supabase } from '@/lib/supabase';

export default function AlertsCmsPage() {
  const [body, setBody] = useState('WBPSC');
  const [title, setTitle] = useState('');
  const [statusBadge, setStatusBadge] = useState('Form Out');
  const [summary, setSummary] = useState('');
  const [msg, setMsg] = useState('');

  async function publishAlert(e: React.FormEvent) {
    e.preventDefault();
    if (!supabase) {
      setMsg('Preview mode: Configure Supabase .env.local to publish WB Exam Alerts.');
      return;
    }
    const { error } = await supabase.from('wb_exam_alerts').insert({
      conducting_body: body,
      title,
      status_badge: statusBadge,
      summary,
      is_published: true,
    });
    setMsg(error ? error.message : 'Alert published to mobile app!');
    if (!error) {
      setTitle('');
      setSummary('');
    }
  }

  return (
    <AdminShell
      title="Current Affairs & WB Job Alerts CMS"
      subtitle="Publish official WBPSC, WBPRB & WBBPE exam notifications live to students"
    >
      <form
        onSubmit={publishAlert}
        className="bg-white rounded-2xl border border-[#E3E7F0] p-6 max-w-2xl space-y-4"
      >
        <div className="grid grid-cols-2 gap-4">
          <div>
            <label className="block text-xs font-semibold mb-1">Conducting Body</label>
            <select
              value={body}
              onChange={(e) => setBody(e.target.value)}
              className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
            >
              <option value="WBPSC">WBPSC</option>
              <option value="WBPRB">WBPRB (Police)</option>
              <option value="WBBPE">WBBPE (Primary TET)</option>
              <option value="WBSSC">WBSSC</option>
            </select>
          </div>
          <div>
            <label className="block text-xs font-semibold mb-1">Status Badge</label>
            <select
              value={statusBadge}
              onChange={(e) => setStatusBadge(e.target.value)}
              className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
            >
              <option value="Form Out">Form Out</option>
              <option value="Admit Card">Admit Card</option>
              <option value="Result">Result</option>
              <option value="Upcoming">Upcoming</option>
            </select>
          </div>
        </div>

        <div>
          <label className="block text-xs font-semibold mb-1">Notification Title</label>
          <input
            required
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            placeholder="e.g. WBCS (Exe.) Notification 2026"
            className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm"
          />
        </div>

        <div>
          <label className="block text-xs font-semibold mb-1">Summary (Eligibility & Dates)</label>
          <textarea
            required
            rows={3}
            value={summary}
            onChange={(e) => setSummary(e.target.value)}
            placeholder="Key dates, eligibility, vacancies..."
            className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm"
          />
        </div>

        <button
          type="submit"
          className="bg-[#1E3A8A] text-white text-sm font-semibold px-5 py-2.5 rounded-xl"
        >
          Publish WB Exam Alert
        </button>

        {msg && <p className="text-xs text-[#1E3A8A] font-medium">{msg}</p>}
      </form>
    </AdminShell>
  );
}
