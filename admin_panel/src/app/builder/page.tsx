'use client';

import { useState } from 'react';
import { AdminShell } from '@/components/AdminShell';
import { supabase } from '@/lib/supabase';

const PRESETS: Record<
  string,
  { label: string; total: number; duration: number; negative: number; sections: { slug: string; name: string; req: number }[] }
> = {
  'wbcs-prelims': {
    label: 'WBCS Prelims (Official 200Q • 150m • +1/-0.33)',
    total: 200,
    duration: 150,
    negative: 0.33,
    sections: [
      { slug: 'english', name: 'English Composition', req: 25 },
      { slug: 'science', name: 'General Science', req: 25 },
      { slug: 'current-events', name: 'Current Events', req: 25 },
      { slug: 'history', name: 'Indian History', req: 25 },
      { slug: 'inm', name: 'Indian National Movement', req: 25 },
      { slug: 'wb-geography', name: 'Geography & WB Geo', req: 25 },
      { slug: 'polity-economy', name: 'Polity & Economy', req: 25 },
      { slug: 'mental-ability', name: 'General Mental Ability', req: 25 },
    ],
  },
  'wbpsc-food-si': {
    label: 'WBPSC Food SI (Official 100Q • 90m • +1/-0.25)',
    total: 100,
    duration: 90,
    negative: 0.25,
    sections: [
      { slug: 'general-studies', name: 'General Studies', req: 50 },
      { slug: 'arithmetic', name: 'Madhyamik Arithmetic', req: 50 },
    ],
  },
  'wb-primary-tet': {
    label: 'WB Primary TET (Official 150Q • 150m • No Negative)',
    total: 150,
    duration: 150,
    negative: 0.0,
    sections: [
      { slug: 'cdp', name: 'Child Development & Pedagogy', req: 30 },
      { slug: 'bengali-l1', name: 'Bengali (Language I)', req: 30 },
      { slug: 'english-l2', name: 'English (Language II)', req: 30 },
      { slug: 'mathematics', name: 'Mathematics', req: 30 },
      { slug: 'evs', name: 'Environmental Studies', req: 30 },
    ],
  },
  'anm-gnm': {
    label: 'WBJEEB ANM & GNM (Official 100Q • 115M • 90m • -0.25 Cat-1)',
    total: 100,
    duration: 90,
    negative: 0.25,
    sections: [
      { slug: 'life-science', name: 'Life Science (Cat 1 & 2 • 50M)', req: 40 },
      { slug: 'physical-science', name: 'Physical Science (Cat 1 & 2 • 25M)', req: 20 },
      { slug: 'basic-english', name: 'Basic English', req: 15 },
      { slug: 'mathematics', name: 'Mathematics', req: 10 },
      { slug: 'general-knowledge', name: 'General Knowledge', req: 10 },
      { slug: 'logical-reasoning', name: 'Logical Reasoning', req: 5 },
    ],
  },
};

export default function MockTestBuilderPage() {
  const [presetKey, setPresetKey] = useState('wbcs-prelims');
  const [testTitle, setTestTitle] = useState('WBCS Prelims Full Mock 05');
  const [testType, setTestType] = useState('full_mock');
  const [activeSec, setActiveSec] = useState('wb-geography');
  const [message, setMessage] = useState('');

  const preset = PRESETS[presetKey];

  async function publishMockTest() {
    if (!supabase) {
      setMessage('Preview mode: Add Supabase .env.local to insert into mock_tests table.');
      return;
    }
    const { data: examRow } = await supabase
      .from('exams')
      .select('id')
      .eq('slug', presetKey)
      .single();

    if (!examRow) {
      setMessage('Exam preset not found in Supabase.');
      return;
    }

    const { error } = await supabase.from('mock_tests').insert({
      exam_id: examRow.id,
      title_en: testTitle,
      title_bn: testTitle,
      test_type: testType,
      total_questions: preset.total,
      duration_minutes: preset.duration,
      positive_marks: 1.0,
      negative_marks: preset.negative,
      is_free: true,
      is_published: true,
    });
    setMessage(error ? error.message : `Published "${testTitle}" to live app!`);
  }

  return (
    <AdminShell
      title="Mock Test Pattern Builder"
      subtitle="Enforce official WBPSC, WBPRB & WBBPE marking rules and section splits"
      action={
        <button
          onClick={publishMockTest}
          className="bg-[#1E3A8A] text-white text-xs font-semibold px-4 py-2.5 rounded-xl"
        >
          Publish Test to Supabase
        </button>
      }
    >
      <div className="bg-white rounded-2xl border border-[#E3E7F0] p-5 mb-6 grid grid-cols-1 md:grid-cols-3 gap-4">
        <div>
          <label className="block text-xs font-semibold mb-1">Exam Preset</label>
          <select
            value={presetKey}
            onChange={(e) => {
              const key = e.target.value;
              setPresetKey(key);
              setActiveSec(PRESETS[key].sections[0].slug);
            }}
            className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
          >
            {Object.entries(PRESETS).map(([k, v]) => (
              <option key={k} value={k}>
                {v.label}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-xs font-semibold mb-1">Test Title</label>
          <input
            value={testTitle}
            onChange={(e) => setTestTitle(e.target.value)}
            className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm"
          />
        </div>
        <div>
          <label className="block text-xs font-semibold mb-1">Test Type</label>
          <select
            value={testType}
            onChange={(e) => setTestType(e.target.value)}
            className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
          >
            <option value="full_mock">Full Length</option>
            <option value="live_sunday">All-Bengal Live Sunday</option>
            <option value="pyp">Previous Year Paper</option>
            <option value="sectional">Sectional</option>
          </select>
        </div>
      </div>

      {message && (
        <div className="mb-4 p-3 rounded-xl bg-[#E8EEFF] text-[#1E3A8A] text-xs font-semibold">
          {message}
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-5 gap-6">
        <div className="lg:col-span-2 bg-white rounded-2xl border border-[#E3E7F0] p-5">
          <h2 className="font-bold text-sm mb-3">
            Official Section Split ({preset.total} Qs)
          </h2>
          <div className="space-y-2.5">
            {preset.sections.map((sec, i) => (
              <button
                key={sec.slug}
                onClick={() => setActiveSec(sec.slug)}
                className={`w-full text-left p-3 rounded-xl border transition ${
                  activeSec === sec.slug
                    ? 'border-[#1E3A8A] bg-[#E8EEFF]'
                    : 'border-[#E3E7F0] bg-white'
                }`}
              >
                <div className="flex justify-between text-xs font-semibold">
                  <span>
                    {i + 1}. {sec.name}
                  </span>
                  <span className="font-mono">0/{sec.req}</span>
                </div>
                <div className="w-full h-1.5 bg-[#E3E7F0] rounded-full mt-2 overflow-hidden">
                  <div className="h-full bg-[#1E3A8A] w-1/4" />
                </div>
              </button>
            ))}
          </div>
        </div>

        <div className="lg:col-span-3 bg-white rounded-2xl border border-[#E3E7F0] p-5">
          <h2 className="font-bold text-sm mb-1">
            Verified Question Bank • Section: {activeSec}
          </h2>
          <p className="text-xs text-[#5C6476] mb-4">
            Only verified bilingual questions matching WBPSC/WBBPE complexity appear here.
          </p>
          <div className="text-xs text-[#5C6476] border border-dashed border-[#E3E7F0] rounded-xl p-6 text-center">
            Connect Supabase `.env.local` to query verified questions for `{activeSec}` and bind them into `{testTitle}`.
          </div>
        </div>
      </div>
    </AdminShell>
  );
}
