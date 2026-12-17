'use client';

import { useEffect, useState } from 'react';
import { CheckSquare, Square, Wand2, Trash2, Rocket } from 'lucide-react';
import { AdminShell } from '@/components/AdminShell';
import { supabase } from '@/lib/supabase';

const PRESETS: Record<
  string,
  {
    label: string;
    total: number;
    duration: number;
    negative: number;
    sections: { slug: string; name: string; req: number }[];
  }
> = {
  'wbcs-prelims': {
    label: 'WBCS Prelims (200Q • 150m • -0.33)',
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
      { slug: 'mental-ability', name: 'Mental Ability', req: 25 },
    ],
  },
  'wbp-constable': {
    label: 'WBP Police Constable (100Q • 60m • -0.25)',
    total: 100,
    duration: 60,
    negative: 0.25,
    sections: [
      { slug: 'general-studies', name: 'GK & Awareness', req: 40 },
      { slug: 'arithmetic', name: 'Elementary Math', req: 30 },
      { slug: 'logical-reasoning', name: 'Reasoning', req: 30 },
    ],
  },
  'wbpsc-food-si': {
    label: 'WBPSC Food SI (100Q • 90m • -0.25)',
    total: 100,
    duration: 90,
    negative: 0.25,
    sections: [
      { slug: 'general-studies', name: 'General Studies', req: 50 },
      { slug: 'arithmetic', name: 'Madhyamik Arithmetic', req: 50 },
    ],
  },
  'wb-primary-tet': {
    label: 'WB Primary TET (150Q • 150m • No Neg)',
    total: 150,
    duration: 150,
    negative: 0.0,
    sections: [
      { slug: 'cdp', name: 'Child Dev & Pedagogy', req: 30 },
      { slug: 'bengali-l1', name: 'Bengali (Lang I)', req: 30 },
      { slug: 'english', name: 'English (Lang II)', req: 30 },
      { slug: 'arithmetic', name: 'Mathematics', req: 30 },
      { slug: 'evs', name: 'Environmental Studies', req: 30 },
    ],
  },
  'wbpsc-clerkship': {
    label: 'WBPSC Clerkship Part-I (100Q • 90m • -0.25)',
    total: 100,
    duration: 90,
    negative: 0.25,
    sections: [
      { slug: 'general-studies', name: 'General Studies', req: 40 },
      { slug: 'english', name: 'English', req: 30 },
      { slug: 'arithmetic', name: 'Arithmetic', req: 30 },
    ],
  },
  'anm-gnm': {
    label: 'WBJEEB ANM & GNM (100Q • 115M • 90m)',
    total: 100,
    duration: 90,
    negative: 0.25,
    sections: [
      { slug: 'life-science', name: 'Life Science (50M)', req: 40 },
      { slug: 'physical-science', name: 'Physical Science (25M)', req: 20 },
      { slug: 'english', name: 'Basic English', req: 15 },
      { slug: 'arithmetic', name: 'Mathematics', req: 10 },
      { slug: 'general-studies', name: 'General Knowledge', req: 10 },
      { slug: 'logical-reasoning', name: 'Logical Reasoning', req: 5 },
    ],
  },
};

interface BankQuestion {
  id: string;
  section_slug: string;
  question_bn: string;
  question_en: string;
}

interface PublishedMock {
  id: string;
  title_en: string;
  test_type: string;
  total_questions: number;
  duration_minutes: number;
  is_published: boolean;
}

export default function MockTestBuilderPage() {
  const [presetKey, setPresetKey] = useState('wbcs-prelims');
  const [testTitle, setTestTitle] = useState('WBCS Prelims Mock Test 05');
  const [testType, setTestType] = useState('full_mock');
  const [activeSec, setActiveSec] = useState('all');
  const [bankQuestions, setBankQuestions] = useState<BankQuestion[]>([]);
  const [selectedIds, setSelectedIds] = useState<string[]>([]);
  const [publishedMocks, setPublishedMocks] = useState<PublishedMock[]>([]);
  const [loadingBank, setLoadingBank] = useState(false);
  const [publishing, setPublishing] = useState(false);
  const [message, setMessage] = useState('');

  const preset = PRESETS[presetKey];

  async function loadExamQuestionsAndMocks(slug: string) {
    if (!supabase) return;
    setLoadingBank(true);
    const [{ data: qs }, { data: mocks }] = await Promise.all([
      supabase
        .from('questions')
        .select('id, section_slug, question_bn, question_en')
        .eq('exam_slug', slug)
        .eq('status', 'published')
        .order('created_at', { ascending: false })
        .limit(100),
      supabase
        .from('mock_tests')
        .select('id, title_en, test_type, total_questions, duration_minutes, is_published')
        .order('created_at', { ascending: false })
        .limit(15),
    ]);
    setLoadingBank(false);
    setBankQuestions((qs ?? []) as BankQuestion[]);
    setPublishedMocks((mocks ?? []) as PublishedMock[]);
  }

  useEffect(() => {
    setSelectedIds([]);
    setActiveSec('all');
    loadExamQuestionsAndMocks(presetKey);
  }, [presetKey]);

  function toggleQuestion(id: string) {
    setSelectedIds((prev) =>
      prev.includes(id) ? prev.filter((item) => item !== id) : [...prev, id]
    );
  }

  function autoPickAll() {
    if (bankQuestions.length === 0) {
      setMessage('No published questions found for this exam yet. Add questions first!');
      return;
    }
    const picked = bankQuestions.slice(0, preset.total).map((q) => q.id);
    setSelectedIds(picked);
    setMessage(`Selected ${picked.length} verified questions for this mock test.`);
  }

  async function publishMockTest() {
    if (!supabase) {
      setMessage('Preview mode: Add Supabase env vars to publish mock tests live.');
      return;
    }
    if (!testTitle.trim()) {
      setMessage('Please enter a Mock Test title.');
      return;
    }

    setPublishing(true);
    setMessage('');

    const { data: examRow } = await supabase
      .from('exams')
      .select('id')
      .eq('slug', presetKey)
      .maybeSingle();

    if (!examRow) {
      setPublishing(false);
      setMessage(`Exam preset "${presetKey}" not found in Supabase. Run SQL migrations first.`);
      return;
    }

    const finalQIds =
      selectedIds.length > 0 ? selectedIds : bankQuestions.map((q) => q.id);

    const { data: insertedTest, error } = await supabase
      .from('mock_tests')
      .insert({
        exam_id: examRow.id,
        title_en: testTitle.trim(),
        title_bn: testTitle.trim(),
        test_type: testType,
        total_questions: finalQIds.length > 0 ? finalQIds.length : preset.total,
        duration_minutes: preset.duration,
        positive_marks: 1.0,
        negative_marks: preset.negative,
        is_free: true,
        is_published: true,
      })
      .select('id')
      .single();

    if (error || !insertedTest) {
      setPublishing(false);
      setMessage(error?.message ?? 'Could not create mock test.');
      return;
    }

    if (finalQIds.length > 0) {
      const linkRows = finalQIds.map((qId, idx) => {
        const q = bankQuestions.find((item) => item.id === qId);
        return {
          mock_test_id: insertedTest.id,
          question_id: qId,
          section_slug: q?.section_slug ?? 'general',
          question_order: idx + 1,
        };
      });
      await supabase.from('mock_test_questions').insert(linkRows);
    }

    setPublishing(false);
    setMessage(
      `Published "${testTitle}" with ${finalQIds.length} linked questions to mobile app!`
    );
    loadExamQuestionsAndMocks(presetKey);
  }

  async function deleteMockTest(id: string) {
    if (!supabase) return;
    const { error } = await supabase.from('mock_tests').delete().eq('id', id);
    if (error) {
      setMessage(error.message);
      return;
    }
    setPublishedMocks((prev) => prev.filter((m) => m.id !== id));
    setMessage('Mock test deleted.');
  }

  const visibleQuestions =
    activeSec === 'all'
      ? bankQuestions
      : bankQuestions.filter((q) => q.section_slug === activeSec);

  return (
    <AdminShell
      title="Mock Test Builder"
      subtitle="Pick questions & publish official pattern WB mock tests from mobile"
      action={
        <button
          type="button"
          disabled={publishing}
          onClick={publishMockTest}
          className="min-h-[42px] inline-flex items-center gap-1.5 bg-[#1E3A8A] text-white text-xs font-semibold px-4 py-2 rounded-xl disabled:opacity-60"
        >
          <Rocket className="w-3.5 h-3.5" />
          {publishing ? 'Publishing...' : 'Publish Mock'}
        </button>
      }
    >
      <div className="bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-5 mb-5 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-4">
        <div>
          <label className="block text-xs font-semibold mb-1">Exam Preset</label>
          <select
            value={presetKey}
            onChange={(e) => {
              const key = e.target.value;
              setPresetKey(key);
              setTestTitle(`${key.toUpperCase()} Mock Test`);
            }}
            className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
          >
            {Object.entries(PRESETS).map(([k, v]) => (
              <option key={k} value={k}>
                {v.label}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="block text-xs font-semibold mb-1">Mock Test Title</label>
          <input
            value={testTitle}
            onChange={(e) => setTestTitle(e.target.value)}
            className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
          />
        </div>
        <div>
          <label className="block text-xs font-semibold mb-1">Test Type</label>
          <select
            value={testType}
            onChange={(e) => setTestType(e.target.value)}
            className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
          >
            <option value="full_mock">Full Length Mock</option>
            <option value="live_sunday">All-Bengal Live Sunday</option>
            <option value="pyp">Previous Year Paper</option>
            <option value="sectional">Sectional Practice</option>
          </select>
        </div>
      </div>

      {message && (
        <div className="mb-4 p-3.5 rounded-xl bg-[#E8EEFF] text-[#1E3A8A] text-xs sm:text-sm font-semibold">
          {message}
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-5 gap-5">
        {/* Section Filter Chips / Official Split */}
        <div className="lg:col-span-2 bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-5">
          <div className="flex items-center justify-between gap-2 mb-3">
            <h2 className="font-bold text-sm">
              Sections ({selectedIds.length} Selected)
            </h2>
            <button
              type="button"
              onClick={autoPickAll}
              className="min-h-[38px] inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-[#FFF4E5] text-[#D97706] text-xs font-semibold"
            >
              <Wand2 className="w-3.5 h-3.5" />
              Auto-Pick
            </button>
          </div>
          <div className="space-y-2">
            <button
              type="button"
              onClick={() => setActiveSec('all')}
              className={`w-full min-h-[44px] text-left px-3.5 py-2.5 rounded-xl border text-xs font-semibold flex justify-between items-center ${
                activeSec === 'all'
                  ? 'border-[#1E3A8A] bg-[#E8EEFF] text-[#1E3A8A]'
                  : 'border-[#E3E7F0] bg-white'
              }`}
            >
              <span>All Exam Sections</span>
              <span className="font-mono">{bankQuestions.length} avail</span>
            </button>
            {preset.sections.map((sec, i) => {
              const pickedCount = selectedIds.filter((id) => {
                const q = bankQuestions.find((item) => item.id === id);
                return q?.section_slug === sec.slug;
              }).length;
              return (
                <button
                  key={sec.slug}
                  type="button"
                  onClick={() => setActiveSec(sec.slug)}
                  className={`w-full min-h-[44px] text-left px-3.5 py-2.5 rounded-xl border transition ${
                    activeSec === sec.slug
                      ? 'border-[#1E3A8A] bg-[#E8EEFF]'
                      : 'border-[#E3E7F0] bg-white'
                  }`}
                >
                  <div className="flex justify-between text-xs font-semibold">
                    <span>
                      {i + 1}. {sec.name}
                    </span>
                    <span className="font-mono">
                      {pickedCount}/{sec.req}
                    </span>
                  </div>
                </button>
              );
            })}
          </div>
        </div>

        {/* Question Picker Cards */}
        <div className="lg:col-span-3 bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-5 space-y-3">
          <h2 className="font-bold text-sm">
            Tap Questions to Include ({visibleQuestions.length})
          </h2>

          {loadingBank ? (
            <div className="text-xs text-[#5C6476] py-6 text-center">
              Loading published questions for {presetKey}...
            </div>
          ) : visibleQuestions.length === 0 ? (
            <div className="text-xs text-[#5C6476] border border-dashed border-[#E3E7F0] rounded-xl p-6 text-center">
              No published questions found for this filter yet. Add questions from the Questions
              tab first.
            </div>
          ) : (
            <div className="space-y-2.5 max-h-[500px] overflow-y-auto pr-1">
              {visibleQuestions.map((q) => {
                const checked = selectedIds.includes(q.id);
                return (
                  <button
                    key={q.id}
                    type="button"
                    onClick={() => toggleQuestion(q.id)}
                    className={`w-full text-left p-3.5 rounded-xl border transition flex items-start gap-3 ${
                      checked
                        ? 'border-[#1E3A8A] bg-[#E8EEFF]/60'
                        : 'border-[#E3E7F0] bg-[#F7F8FA]/40'
                    }`}
                  >
                    {checked ? (
                      <CheckSquare className="w-5 h-5 text-[#1E3A8A] shrink-0 mt-0.5" />
                    ) : (
                      <Square className="w-5 h-5 text-[#5C6476] shrink-0 mt-0.5" />
                    )}
                    <div className="min-w-0 flex-1">
                      <div className="text-[11px] font-semibold text-[#1E3A8A] mb-0.5">
                        {q.section_slug}
                      </div>
                      <p className="text-xs font-semibold text-[#141824] line-clamp-2">
                        {q.question_bn}
                      </p>
                      <p className="text-[11px] text-[#5C6476] line-clamp-1 mt-0.5">
                        {q.question_en}
                      </p>
                    </div>
                  </button>
                );
              })}
            </div>
          )}

          <button
            type="button"
            disabled={publishing}
            onClick={publishMockTest}
            className="w-full min-h-[48px] bg-[#1E3A8A] text-white text-sm font-semibold py-3 rounded-xl disabled:opacity-60"
          >
            {publishing
              ? 'Publishing Mock Test...'
              : `Publish "${testTitle}" (${selectedIds.length || bankQuestions.length} Qs)`}
          </button>
        </div>
      </div>

      {/* Live Published Mock Tests */}
      {publishedMocks.length > 0 && (
        <div className="mt-6 bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-5">
          <h3 className="font-bold text-sm mb-3">Published Mock Tests in App</h3>
          <div className="space-y-2.5">
            {publishedMocks.map((m) => (
              <div
                key={m.id}
                className="p-3.5 rounded-xl border border-[#E3E7F0] flex flex-wrap items-center justify-between gap-2"
              >
                <div>
                  <div className="text-sm font-semibold text-[#141824]">{m.title_en}</div>
                  <div className="text-xs text-[#5C6476]">
                    {m.test_type} • {m.total_questions} Qs • {m.duration_minutes} mins
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => deleteMockTest(m.id)}
                  className="min-h-[40px] inline-flex items-center gap-1 px-3 py-1.5 rounded-xl border border-[#FEE2E2] text-[#B91C1C] text-xs font-semibold"
                >
                  <Trash2 className="w-3.5 h-3.5" />
                  Delete
                </button>
              </div>
            ))}
          </div>
        </div>
      )}
    </AdminShell>
  );
}
