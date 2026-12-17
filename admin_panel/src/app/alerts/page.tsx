'use client';

import { useEffect, useState } from 'react';
import { BellRing, Newspaper, Trash2 } from 'lucide-react';
import { AdminShell } from '@/components/AdminShell';
import { supabase } from '@/lib/supabase';

interface AlertRow {
  id: string;
  conducting_body: string;
  title: string;
  status_badge: string;
  summary: string;
}

export default function AlertsCmsPage() {
  const [tab, setTab] = useState<'alerts' | 'ca'>('alerts');

  // Job Alert Form
  const [body, setBody] = useState('WBPSC');
  const [title, setTitle] = useState('');
  const [statusBadge, setStatusBadge] = useState('Form Out');
  const [summary, setSummary] = useState('');
  const [deadlineDate, setDeadlineDate] = useState('');
  const [examDate, setExamDate] = useState('');
  const [officialUrl, setOfficialUrl] = useState('https://psc.wb.gov.in');
  const [alertsList, setAlertsList] = useState<AlertRow[]>([]);

  // Daily CA Form
  const [caTitleEn, setCaTitleEn] = useState('WB & National Daily Capsule');
  const [caTitleBn, setCaTitleBn] = useState('পশ্চিমবঙ্গ ও জাতীয় সাম্প্রতিক ঘটনাবলি');
  const [caBulletsEn, setCaBulletsEn] = useState('');
  const [caBulletsBn, setCaBulletsBn] = useState('');

  const [msg, setMsg] = useState('');

  async function loadAlerts() {
    if (!supabase) return;
    const { data } = await supabase
      .from('wb_exam_alerts')
      .select('id, conducting_body, title, status_badge, summary')
      .order('created_at', { ascending: false })
      .limit(15);
    setAlertsList((data ?? []) as AlertRow[]);
  }

  useEffect(() => {
    loadAlerts();
  }, []);

  async function publishAlert(e: React.FormEvent) {
    e.preventDefault();
    if (!supabase) {
      setMsg('Preview mode: Configure Supabase .env.local to publish WB Exam Alerts.');
      return;
    }
    const { error } = await supabase.from('wb_exam_alerts').insert({
      conducting_body: body,
      title: title.trim(),
      status_badge: statusBadge,
      summary: summary.trim(),
      deadline_date: deadlineDate || null,
      exam_date: examDate || null,
      official_url: officialUrl.trim() || 'https://psc.wb.gov.in',
      is_published: true,
    });
    setMsg(error ? error.message : 'WB Job Alert published live to mobile app!');
    if (!error) {
      setTitle('');
      setSummary('');
      loadAlerts();
    }
  }

  async function deleteAlert(id: string) {
    if (!supabase) return;
    const { error } = await supabase.from('wb_exam_alerts').delete().eq('id', id);
    if (!error) {
      setAlertsList((prev) => prev.filter((a) => a.id !== id));
      setMsg('Alert removed.');
    }
  }

  async function publishCa(e: React.FormEvent) {
    e.preventDefault();
    if (!supabase) {
      setMsg('Preview mode: Configure Supabase .env.local to publish Current Affairs.');
      return;
    }
    const bulletsEn = caBulletsEn
      .split('\n')
      .map((s) => s.trim())
      .filter(Boolean);
    const bulletsBn = caBulletsBn
      .split('\n')
      .map((s) => s.trim())
      .filter(Boolean);

    const { error } = await supabase.from('current_affairs').insert({
      category: 'West Bengal & National',
      title_en: caTitleEn.trim(),
      title_bn: caTitleBn.trim(),
      bullets_en: bulletsEn.length ? bulletsEn : bulletsBn,
      bullets_bn: bulletsBn.length ? bulletsBn : bulletsEn,
      is_published: true,
    });
    setMsg(error ? error.message : 'Daily Current Affairs capsule published live!');
    if (!error) {
      setCaBulletsEn('');
      setCaBulletsBn('');
    }
  }

  return (
    <AdminShell
      title="Job Alerts & Current Affairs"
      subtitle="Publish WBPSC, WBPRB, WBBPE & WBJEEB notices live from mobile"
    >
      <div className="grid grid-cols-2 gap-2 mb-5 max-w-md bg-white p-1.5 rounded-2xl border border-[#E3E7F0]">
        <button
          type="button"
          onClick={() => setTab('alerts')}
          className={`min-h-[44px] inline-flex items-center justify-center gap-1.5 rounded-xl px-3 py-2 text-xs sm:text-sm font-semibold ${
            tab === 'alerts' ? 'bg-[#1E3A8A] text-white' : 'text-[#5C6476]'
          }`}
        >
          <BellRing className="w-4 h-4" />
          WB Job Alerts
        </button>
        <button
          type="button"
          onClick={() => setTab('ca')}
          className={`min-h-[44px] inline-flex items-center justify-center gap-1.5 rounded-xl px-3 py-2 text-xs sm:text-sm font-semibold ${
            tab === 'ca' ? 'bg-[#1E3A8A] text-white' : 'text-[#5C6476]'
          }`}
        >
          <Newspaper className="w-4 h-4" />
          Current Affairs
        </button>
      </div>

      {msg && (
        <div className="mb-4 max-w-2xl p-3.5 rounded-xl bg-[#E8EEFF] text-[#1E3A8A] text-xs sm:text-sm font-semibold">
          {msg}
        </div>
      )}

      {tab === 'alerts' ? (
        <div className="space-y-6 max-w-2xl">
          <form
            onSubmit={publishAlert}
            className="bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-6 space-y-4"
          >
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label className="block text-xs font-semibold mb-1">Conducting Body</label>
                <select
                  value={body}
                  onChange={(e) => setBody(e.target.value)}
                  className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
                >
                  <option value="WBPSC">WBPSC</option>
                  <option value="WBPRB">WBPRB (Police)</option>
                  <option value="WBBPE">WBBPE (Primary TET)</option>
                  <option value="WBJEEB">WBJEEB (ANM / GNM)</option>
                  <option value="WBSSC">WBSSC</option>
                </select>
              </div>
              <div>
                <label className="block text-xs font-semibold mb-1">Status Badge</label>
                <select
                  value={statusBadge}
                  onChange={(e) => setStatusBadge(e.target.value)}
                  className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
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
                className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
              />
            </div>

            <div>
              <label className="block text-xs font-semibold mb-1">Summary (Eligibility &amp; Vacancies)</label>
              <textarea
                required
                rows={3}
                value={summary}
                onChange={(e) => setSummary(e.target.value)}
                placeholder="Key dates, eligibility, vacancies..."
                className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
              />
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
              <div>
                <label className="block text-xs font-semibold mb-1">Form Last Date</label>
                <input
                  type="date"
                  value={deadlineDate}
                  onChange={(e) => setDeadlineDate(e.target.value)}
                  className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold mb-1">Tentative Exam Date</label>
                <input
                  type="date"
                  value={examDate}
                  onChange={(e) => setExamDate(e.target.value)}
                  className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
                />
              </div>
            </div>

            <div>
              <label className="block text-xs font-semibold mb-1">Official Portal URL</label>
              <input
                type="url"
                value={officialUrl}
                onChange={(e) => setOfficialUrl(e.target.value)}
                className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
              />
            </div>

            <button
              type="submit"
              className="w-full sm:w-auto min-h-[46px] bg-[#1E3A8A] text-white text-sm font-semibold px-6 py-2.5 rounded-xl"
            >
              Publish WB Exam Alert
            </button>
          </form>

          {alertsList.length > 0 && (
            <div className="bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-5 space-y-2.5">
              <h3 className="font-bold text-sm">Live WB Job Alerts</h3>
              {alertsList.map((a) => (
                <div
                  key={a.id}
                  className="p-3.5 rounded-xl border border-[#E3E7F0] flex flex-wrap items-center justify-between gap-2"
                >
                  <div className="min-w-0 flex-1">
                    <div className="text-xs font-bold text-[#1E3A8A]">
                      {a.conducting_body} • {a.status_badge}
                    </div>
                    <div className="text-sm font-semibold text-[#141824]">{a.title}</div>
                  </div>
                  <button
                    type="button"
                    onClick={() => deleteAlert(a.id)}
                    className="min-h-[40px] inline-flex items-center gap-1 px-3 py-1.5 rounded-xl border border-[#FEE2E2] text-[#B91C1C] text-xs font-semibold"
                  >
                    <Trash2 className="w-3.5 h-3.5" />
                    Delete
                  </button>
                </div>
              ))}
            </div>
          )}
        </div>
      ) : (
        <form
          onSubmit={publishCa}
          className="bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-6 max-w-2xl space-y-4"
        >
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <label className="block text-xs font-semibold mb-1">Capsule Title (EN)</label>
              <input
                required
                value={caTitleEn}
                onChange={(e) => setCaTitleEn(e.target.value)}
                className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold mb-1">Capsule Title (বাংলা)</label>
              <input
                required
                value={caTitleBn}
                onChange={(e) => setCaTitleBn(e.target.value)}
                className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
              />
            </div>
          </div>

          <div>
            <label className="block text-xs font-semibold mb-1">
              Bullet Points (বাংলা — এক লাইনে একটি পয়েন্ট লিখুন)
            </label>
            <textarea
              rows={4}
              value={caBulletsBn}
              onChange={(e) => setCaBulletsBn(e.target.value)}
              placeholder={'দুয়ারে সরকার: ২৩টি জেলায় নতুন শিবির...\nবাংলার নতুন GI স্বীকৃতি...'}
              className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
            />
          </div>

          <div>
            <label className="block text-xs font-semibold mb-1">
              Bullet Points (English — one per line)
            </label>
            <textarea
              rows={4}
              value={caBulletsEn}
              onChange={(e) => setCaBulletsEn(e.target.value)}
              placeholder={'Duare Sarkar new camps across 23 districts...\nNew GI Tag update...'}
              className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
            />
          </div>

          <button
            type="submit"
            className="w-full sm:w-auto min-h-[46px] bg-[#1E3A8A] text-white text-sm font-semibold px-6 py-2.5 rounded-xl"
          >
            Publish Today&apos;s Current Affairs
          </button>
        </form>
      )}
    </AdminShell>
  );
}
