'use client';

import { useEffect, useState } from 'react';
import {
  Sparkles,
  CheckCircle2,
  Rocket,
  PlusCircle,
  Database,
  Trash2,
  RefreshCw,
} from 'lucide-react';
import { AdminShell } from '@/components/AdminShell';
import { supabase } from '@/lib/supabase';

interface McqPayload {
  id?: string;
  exam_slug?: string;
  section_slug?: string;
  topic?: string;
  question_format?: string;
  difficulty?: string;
  question_bn: string;
  question_en: string;
  options_bn: string[];
  options_en: string[];
  correct_index: number;
  explanation_bn: string;
  explanation_en: string;
  source_tag: string;
  status?: string;
}

const EXAM_OPTIONS = [
  { slug: 'wbcs-prelims', label: 'WBCS Prelims' },
  { slug: 'wbp-constable', label: 'WBP Constable / SI' },
  { slug: 'wbpsc-food-si', label: 'WBPSC Food SI' },
  { slug: 'wb-primary-tet', label: 'WB Primary TET' },
  { slug: 'wbpsc-clerkship', label: 'WBPSC Clerkship' },
  { slug: 'anm-gnm', label: 'WBJEEB ANM & GNM' },
];

const SECTION_OPTIONS = [
  { slug: 'wb-geography', label: 'WB Geography' },
  { slug: 'inm', label: 'Indian National Movement' },
  { slug: 'history', label: 'Indian History' },
  { slug: 'polity-economy', label: 'Polity & Economy' },
  { slug: 'arithmetic', label: 'Arithmetic & Math' },
  { slug: 'general-studies', label: 'General Studies / GK' },
  { slug: 'english', label: 'English' },
  { slug: 'bengali-l1', label: 'Bengali' },
  { slug: 'cdp', label: 'Primary TET CDP' },
  { slug: 'evs', label: 'EVS' },
  { slug: 'life-science', label: 'Life Science (ANM/GNM)' },
  { slug: 'physical-science', label: 'Physical Science (ANM/GNM)' },
  { slug: 'logical-reasoning', label: 'Logical Reasoning' },
];

const SAMPLE_PREVIEW: McqPayload = {
  question_bn:
    'উত্তরবঙ্গের কোন নদীকে "ত্রাসের নদী" বলা হয় এবং তিস্তা ব্যারেজ প্রকল্পটি কোন জেলায় অবস্থিত?',
  question_en:
    'Which river of North Bengal is known as the "River of Sorrow", and in which district is the Teesta Barrage Project located?',
  options_bn: [
    'তোর্সা — কোচবিহার',
    'তিস্তা — জলপাইগুড়ি (গজলডোবা)',
    'জলঢাকা — আলিপুরদুয়ার',
    'মহানন্দা — মালদা',
  ],
  options_en: [
    'Torsa — Cooch Behar',
    'Teesta — Jalpaiguri (Gajoldoba)',
    'Jaldhaka — Alipurduar',
    'Mahananda — Malda',
  ],
  correct_index: 1,
  explanation_bn:
    'তিস্তা নদীকে উত্তরবঙ্গের ত্রাসের নদী বলা হয় এবং জলপাইগুড়ির গজলডোবায় তিস্তা ব্যারেজ অবস্থিত।',
  explanation_en:
    "Teesta is historically called North Bengal's River of Sorrow, and the Teesta Barrage sits at Gajoldoba in Jalpaiguri.",
  source_tag: 'WBPSC Standard',
};

export default function AdminDashboardPage() {
  const [studioTab, setStudioTab] = useState<'manual' | 'generator' | 'bank'>('manual');
  const [examSlug, setExamSlug] = useState('wbcs-prelims');
  const [sectionSlug, setSectionSlug] = useState('wb-geography');
  const [difficulty, setDifficulty] = useState('moderate');
  const [questionFormat, setQuestionFormat] = useState('mcq');
  const [topic, setTopic] = useState('West Bengal Rivers & Geography');
  const [statusMsg, setStatusMsg] = useState('');

  // Manual Question Form State
  const [qBn, setQBn] = useState('');
  const [qEn, setQEn] = useState('');
  const [optsBn, setOptsBn] = useState(['', '', '', '']);
  const [optsEn, setOptsEn] = useState(['', '', '', '']);
  const [correctIdx, setCorrectIdx] = useState(0);
  const [expBn, setExpBn] = useState('');
  const [expEn, setExpEn] = useState('');
  const [sourceTag, setSourceTag] = useState('WB Exam Standard');
  const [savingManual, setSavingManual] = useState(false);

  // Smart Generator State
  const [count, setCount] = useState(5);
  const [generating, setGenerating] = useState(false);
  const [previewList, setPreviewList] = useState<McqPayload[]>([SAMPLE_PREVIEW]);

  // Live Bank State
  const [bankFilter, setBankFilter] = useState('all');
  const [bankItems, setBankItems] = useState<McqPayload[]>([]);
  const [loadingBank, setLoadingBank] = useState(false);

  async function loadQuestionBank(examFilter = bankFilter) {
    if (!supabase) return;
    setLoadingBank(true);
    let query = supabase
      .from('questions')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(40);
    if (examFilter !== 'all') {
      query = query.eq('exam_slug', examFilter);
    }
    const { data, error } = await query;
    setLoadingBank(false);
    if (error) {
      setStatusMsg(`Bank load error: ${error.message}`);
      return;
    }
    setBankItems((data ?? []) as McqPayload[]);
  }

  useEffect(() => {
    if (studioTab === 'bank') {
      loadQuestionBank(bankFilter);
    }
  }, [studioTab, bankFilter]);

  async function handleManualPublish(e: React.FormEvent) {
    e.preventDefault();
    setStatusMsg('');
    if (!qBn.trim() && !qEn.trim()) {
      setStatusMsg('অনুগ্রহ করে বাংলা বা ইংরেজিতে প্রশ্ন লিখুন।');
      return;
    }
    const cleanBn = optsBn.map((o, i) => o.trim() || optsEn[i]?.trim() || `Option ${i + 1}`);
    const cleanEn = optsEn.map((o, i) => o.trim() || optsBn[i]?.trim() || `Option ${i + 1}`);

    if (!supabase) {
      setStatusMsg('Preview mode: Configure Supabase env vars to save live.');
      return;
    }

    setSavingManual(true);
    const { error } = await supabase.from('questions').insert({
      exam_slug: examSlug,
      section_slug: sectionSlug,
      topic: topic.trim() || 'WB Exam Topic',
      question_format: questionFormat,
      difficulty: difficulty === 'mixed' ? 'moderate' : difficulty,
      question_bn: qBn.trim() || qEn.trim(),
      question_en: qEn.trim() || qBn.trim(),
      options_bn: cleanBn,
      options_en: cleanEn,
      correct_index: correctIdx,
      explanation_bn: expBn.trim() || expEn.trim() || 'সঠিক উত্তরটি উপরে চিহ্নিত করা হয়েছে।',
      explanation_en: expEn.trim() || expBn.trim() || 'Correct option is highlighted above.',
      source_tag: sourceTag.trim() || 'WB Exam Standard',
      status: 'published',
    });
    setSavingManual(false);

    if (error) {
      setStatusMsg(`Error: ${error.message}`);
      return;
    }

    setQBn('');
    setQEn('');
    setOptsBn(['', '', '', '']);
    setOptsEn(['', '', '', '']);
    setExpBn('');
    setExpEn('');
    setCorrectIdx(0);
    setStatusMsg('Question published live to mobile app!');
  }

  async function handleGenerate() {
    setGenerating(true);
    setStatusMsg('');
    if (!supabase) {
      setTimeout(() => {
        setGenerating(false);
        setStatusMsg('Preview mode: Set NEXT_PUBLIC_SUPABASE_URL to call live Generator.');
      }, 400);
      return;
    }

    const { data, error } = await supabase.functions.invoke('ai-generate-mcqs', {
      body: { examSlug, sectionSlug, topic, difficulty, questionFormat, count },
    });
    setGenerating(false);
    if (error) {
      setStatusMsg(`Error: ${error.message}`);
      return;
    }
    if (Array.isArray(data?.questions)) {
      setPreviewList(data.questions);
      const dupSkipped = Number(data?.filteredDuplicates ?? 0);
      const checkedCount = Number(data?.checkedAgainstBankCount ?? 0);
      setStatusMsg(
        `Generated ${data.questions.length} verified questions${
          checkedCount > 0
            ? ` (checked against ${checkedCount} bank Qs, skipped ${dupSkipped} duplicates)`
            : ''
        }.`
      );
    }
  }

  async function handlePublish(item: McqPayload) {
    if (!supabase) {
      setStatusMsg('Configure Supabase .env.local to publish directly to PostgreSQL.');
      return;
    }
    const { error } = await supabase.from('questions').insert({
      exam_slug: examSlug,
      section_slug: sectionSlug,
      topic,
      question_format: questionFormat,
      difficulty:
        difficulty === 'mixed' ? item.difficulty || 'moderate' : difficulty,
      question_bn: item.question_bn,
      question_en: item.question_en,
      options_bn: item.options_bn,
      options_en: item.options_en,
      correct_index: item.correct_index,
      explanation_bn: item.explanation_bn,
      explanation_en: item.explanation_en,
      source_tag: item.source_tag,
      status: 'published',
    });
    setStatusMsg(error ? error.message : 'Published question to Supabase Question Bank.');
  }

  async function toggleQuestionStatus(item: McqPayload) {
    if (!supabase || !item.id) return;
    const nextStatus = item.status === 'published' ? 'draft' : 'published';
    const { error } = await supabase
      .from('questions')
      .update({ status: nextStatus })
      .eq('id', item.id);
    if (error) {
      setStatusMsg(error.message);
      return;
    }
    setBankItems((prev) =>
      prev.map((q) => (q.id === item.id ? { ...q, status: nextStatus } : q))
    );
  }

  async function deleteQuestion(id?: string) {
    if (!supabase || !id) return;
    const { error } = await supabase.from('questions').delete().eq('id', id);
    if (error) {
      setStatusMsg(error.message);
      return;
    }
    setBankItems((prev) => prev.filter((q) => q.id !== id));
    setStatusMsg('Question deleted.');
  }

  return (
    <AdminShell
      title="Question Studio"
      subtitle="Add bilingual questions from mobile or manage your live Supabase bank"
    >
      {/* Compact Mobile-Friendly KPI Strip */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 mb-5">
        {[
          { label: 'WB Presets', value: '6 Exams', sub: 'WBCS, WBP, Food, TET, Clerk, ANM' },
          { label: 'Question Sync', value: 'Live OTA', sub: 'Instant in student app' },
          { label: 'Languages', value: 'বাং + EN', sub: 'Exam-style toggle' },
          { label: 'Release', value: 'APK + AAB', sub: 'GitHub OTA & Play Store' },
        ].map((kpi) => (
          <div
            key={kpi.label}
            className="bg-white rounded-2xl border border-[#E3E7F0] p-3.5 sm:p-4"
          >
            <div className="text-[11px] font-semibold uppercase tracking-wide text-[#5C6476]">
              {kpi.label}
            </div>
            <div className="text-lg sm:text-xl font-bold text-[#141824] mt-0.5">{kpi.value}</div>
            <div className="text-[11px] text-[#1E3A8A] mt-0.5 truncate">{kpi.sub}</div>
          </div>
        ))}
      </div>

      {/* Mode Switch Tabs */}
      <div className="grid grid-cols-3 gap-2 mb-5 bg-white p-1.5 rounded-2xl border border-[#E3E7F0]">
        <button
          type="button"
          onClick={() => setStudioTab('manual')}
          className={`min-h-[44px] inline-flex items-center justify-center gap-1.5 rounded-xl px-2 py-2 text-xs sm:text-sm font-semibold transition ${
            studioTab === 'manual'
              ? 'bg-[#1E3A8A] text-white'
              : 'text-[#5C6476] hover:bg-[#F7F8FA]'
          }`}
        >
          <PlusCircle className="w-4 h-4 shrink-0" />
          <span className="truncate">Add Question</span>
        </button>
        <button
          type="button"
          onClick={() => setStudioTab('generator')}
          className={`min-h-[44px] inline-flex items-center justify-center gap-1.5 rounded-xl px-2 py-2 text-xs sm:text-sm font-semibold transition ${
            studioTab === 'generator'
              ? 'bg-[#1E3A8A] text-white'
              : 'text-[#5C6476] hover:bg-[#F7F8FA]'
          }`}
        >
          <Sparkles className="w-4 h-4 shrink-0" />
          <span className="truncate">Auto Generate</span>
        </button>
        <button
          type="button"
          onClick={() => setStudioTab('bank')}
          className={`min-h-[44px] inline-flex items-center justify-center gap-1.5 rounded-xl px-2 py-2 text-xs sm:text-sm font-semibold transition ${
            studioTab === 'bank'
              ? 'bg-[#1E3A8A] text-white'
              : 'text-[#5C6476] hover:bg-[#F7F8FA]'
          }`}
        >
          <Database className="w-4 h-4 shrink-0" />
          <span className="truncate">Question Bank</span>
        </button>
      </div>

      {statusMsg && (
        <div className="mb-4 p-3.5 rounded-xl bg-[#E8EEFF] text-[#1E3A8A] text-xs sm:text-sm font-semibold">
          {statusMsg}
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2 space-y-4">
          {/* Shared Target Exam / Section Selector for Manual & Generator */}
          {studioTab !== 'bank' && (
            <div className="bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-5 space-y-3">
              <h2 className="text-sm font-bold text-[#141824]">1. Exam & Section Details</h2>
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-semibold mb-1">Target Exam</label>
                  <select
                    value={examSlug}
                    onChange={(e) => setExamSlug(e.target.value)}
                    className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
                  >
                    {EXAM_OPTIONS.map((ex) => (
                      <option key={ex.slug} value={ex.slug}>
                        {ex.label}
                      </option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold mb-1">Subject / Section</label>
                  <select
                    value={sectionSlug}
                    onChange={(e) => setSectionSlug(e.target.value)}
                    className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
                  >
                    {SECTION_OPTIONS.map((sec) => (
                      <option key={sec.slug} value={sec.slug}>
                        {sec.label}
                      </option>
                    ))}
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold mb-1">Question Format</label>
                  <select
                    value={questionFormat}
                    onChange={(e) => setQuestionFormat(e.target.value)}
                    className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
                  >
                    <option value="mcq">Standard MCQ</option>
                    <option value="multi_statement">Multi-Statement</option>
                    <option value="match_list">Match List-I &amp; II</option>
                    <option value="numerical">Arithmetic / Math</option>
                    <option value="pedagogy">TET Pedagogy</option>
                  </select>
                </div>
                <div>
                  <label className="block text-xs font-semibold mb-1">Difficulty</label>
                  <select
                    value={difficulty}
                    onChange={(e) => setDifficulty(e.target.value)}
                    className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm bg-white"
                  >
                    <option value="easy">Easy</option>
                    <option value="moderate">Moderate</option>
                    <option value="hard">Hard (WBCS Mains)</option>
                    <option value="mixed">Mixed (30% Easy / 50% Mod / 20% Hard)</option>
                  </select>
                </div>
              </div>
              <div>
                <label className="block text-xs font-semibold mb-1">Chapter / Topic</label>
                <input
                  value={topic}
                  onChange={(e) => setTopic(e.target.value)}
                  placeholder="e.g. Rivers of West Bengal / Time & Work"
                  className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
                />
              </div>
            </div>
          )}

          {/* TAB 1: Mobile-First Manual Question Form */}
          {studioTab === 'manual' && (
            <form
              onSubmit={handleManualPublish}
              className="bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-6 space-y-4"
            >
              <h2 className="text-sm font-bold text-[#141824]">2. Question &amp; Options</h2>

              <div>
                <label className="block text-xs font-semibold mb-1">
                  Question (বাংলা — Primary)
                </label>
                <textarea
                  rows={3}
                  value={qBn}
                  onChange={(e) => setQBn(e.target.value)}
                  placeholder="বাংলায় প্রশ্ন লিখুন (অথবা নিচে ইংরেজিতে লিখুন)..."
                  className="w-full rounded-xl border border-[#E3E7F0] px-3.5 py-2.5 text-base sm:text-sm"
                />
              </div>

              <div>
                <label className="block text-xs font-semibold mb-1">
                  Question (English Toggle)
                </label>
                <textarea
                  rows={2}
                  value={qEn}
                  onChange={(e) => setQEn(e.target.value)}
                  placeholder="English version of the question..."
                  className="w-full rounded-xl border border-[#E3E7F0] px-3.5 py-2.5 text-base sm:text-sm"
                />
              </div>

              <div className="space-y-3">
                <div className="flex items-center justify-between">
                  <label className="text-xs font-semibold">4 Options &amp; Correct Answer</label>
                  <span className="text-[11px] text-[#5C6476]">Tap letter to mark correct</span>
                </div>

                {[0, 1, 2, 3].map((idx) => {
                  const letter = String.fromCharCode(65 + idx);
                  const isCorrect = correctIdx === idx;
                  return (
                    <div
                      key={idx}
                      className={`p-3 rounded-xl border transition space-y-2 ${
                        isCorrect
                          ? 'border-[#15803D] bg-[#DCFCE7]/50'
                          : 'border-[#E3E7F0] bg-[#F7F8FA]/60'
                      }`}
                    >
                      <div className="flex items-center justify-between gap-2">
                        <button
                          type="button"
                          onClick={() => setCorrectIdx(idx)}
                          className={`min-h-[38px] px-3 rounded-lg text-xs font-bold inline-flex items-center gap-1.5 ${
                            isCorrect
                              ? 'bg-[#15803D] text-white'
                              : 'bg-white border border-[#E3E7F0] text-[#141824]'
                          }`}
                        >
                          <CheckCircle2 className="w-3.5 h-3.5" />
                          Option {letter} {isCorrect ? '(Correct)' : ''}
                        </button>
                      </div>
                      <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                        <input
                          value={optsBn[idx]}
                          onChange={(e) => {
                            const next = [...optsBn];
                            next[idx] = e.target.value;
                            setOptsBn(next);
                          }}
                          placeholder={`Option ${letter} (বাংলা)`}
                          className="w-full min-h-[42px] rounded-lg border border-[#E3E7F0] bg-white px-3 py-2 text-base sm:text-sm"
                        />
                        <input
                          value={optsEn[idx]}
                          onChange={(e) => {
                            const next = [...optsEn];
                            next[idx] = e.target.value;
                            setOptsEn(next);
                          }}
                          placeholder={`Option ${letter} (English)`}
                          className="w-full min-h-[42px] rounded-lg border border-[#E3E7F0] bg-white px-3 py-2 text-base sm:text-sm"
                        />
                      </div>
                    </div>
                  );
                })}
              </div>

              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-semibold mb-1">Explanation (বাংলা)</label>
                  <textarea
                    rows={2}
                    value={expBn}
                    onChange={(e) => setExpBn(e.target.value)}
                    placeholder="সমাধান বা শর্টকাট সূত্র লিখুন..."
                    className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold mb-1">Explanation (English)</label>
                  <textarea
                    rows={2}
                    value={expEn}
                    onChange={(e) => setExpEn(e.target.value)}
                    placeholder="Short step-by-step solution..."
                    className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
                  />
                </div>
              </div>

              <div>
                <label className="block text-xs font-semibold mb-1">Source / Exam Tag</label>
                <input
                  value={sourceTag}
                  onChange={(e) => setSourceTag(e.target.value)}
                  className="w-full min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-base sm:text-sm"
                />
              </div>

              <button
                type="submit"
                disabled={savingManual}
                className="w-full min-h-[48px] inline-flex items-center justify-center gap-2 bg-[#1E3A8A] text-white text-sm font-semibold px-5 py-3 rounded-xl disabled:opacity-60"
              >
                <CheckCircle2 className="w-4 h-4" />
                {savingManual ? 'Publishing Question...' : 'Publish Question Live'}
              </button>
            </form>
          )}

          {/* TAB 2: Smart Question Generator */}
          {studioTab === 'generator' && (
            <>
              <div className="bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-6 space-y-3">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div>
                    <h2 className="text-base font-bold">Bilingual Question Generator</h2>
                    <p className="text-xs text-[#5C6476]">
                      Generates বাংলা + English questions directly into review cards
                    </p>
                  </div>
                  <select
                    value={count}
                    onChange={(e) => setCount(Number(e.target.value))}
                    className="min-h-[42px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
                  >
                    <option value={5}>5 MCQs</option>
                    <option value={10}>10 MCQs</option>
                    <option value={15}>15 MCQs</option>
                  </select>
                </div>

                <button
                  type="button"
                  onClick={handleGenerate}
                  disabled={generating}
                  className="w-full sm:w-auto min-h-[46px] inline-flex items-center justify-center gap-2 bg-[#1E3A8A] text-white text-sm font-semibold px-5 py-2.5 rounded-xl disabled:opacity-60"
                >
                  <Sparkles className="w-4 h-4" />
                  {generating ? 'Generating...' : 'Generate Bilingual MCQs (বাং + EN)'}
                </button>
              </div>

              {previewList.map((item, idx) => (
                <div key={idx} className="bg-white rounded-2xl border border-[#E3E7F0] p-4 sm:p-6">
                  <div className="flex flex-wrap items-center justify-between gap-2 mb-3">
                    <span className="text-xs font-semibold px-2.5 py-1 rounded-full bg-[#E8EEFF] text-[#1E3A8A]">
                      Q{idx + 1} • {item.source_tag}
                    </span>
                    <button
                      type="button"
                      onClick={() => handlePublish(item)}
                      className="min-h-[40px] inline-flex items-center gap-1.5 bg-[#1E3A8A] text-white text-xs font-semibold px-3.5 py-2 rounded-xl"
                    >
                      <CheckCircle2 className="w-3.5 h-3.5" />
                      Publish to Supabase
                    </button>
                  </div>
                  <p className="font-semibold text-sm text-[#141824] mb-1">{item.question_bn}</p>
                  <p className="text-xs text-[#5C6476] mb-4">{item.question_en}</p>
                  <div className="grid grid-cols-1 sm:grid-cols-2 gap-2">
                    {item.options_bn.map((optBn, oIdx) => {
                      const isCorrect = oIdx === item.correct_index;
                      return (
                        <div
                          key={oIdx}
                          className={`p-3 rounded-xl border text-xs ${
                            isCorrect
                              ? 'border-[#15803D] bg-[#DCFCE7] font-semibold'
                              : 'border-[#E3E7F0]'
                          }`}
                        >
                          <div>
                            {String.fromCharCode(65 + oIdx)}. {optBn}
                          </div>
                          <div className="text-[#5C6476] mt-0.5">{item.options_en[oIdx]}</div>
                        </div>
                      );
                    })}
                  </div>
                </div>
              ))}
            </>
          )}

          {/* TAB 3: Live Question Bank Manager */}
          {studioTab === 'bank' && (
            <div className="space-y-3">
              <div className="bg-white rounded-2xl border border-[#E3E7F0] p-4 flex flex-wrap items-center justify-between gap-3">
                <select
                  value={bankFilter}
                  onChange={(e) => setBankFilter(e.target.value)}
                  className="flex-1 min-w-[170px] min-h-[44px] rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
                >
                  <option value="all">All WB Exams</option>
                  {EXAM_OPTIONS.map((ex) => (
                    <option key={ex.slug} value={ex.slug}>
                      {ex.label}
                    </option>
                  ))}
                </select>
                <button
                  type="button"
                  onClick={() => loadQuestionBank(bankFilter)}
                  className="min-h-[44px] inline-flex items-center gap-1.5 px-4 py-2 rounded-xl border border-[#E3E7F0] text-xs font-semibold"
                >
                  <RefreshCw className="w-3.5 h-3.5" />
                  Refresh
                </button>
              </div>

              {loadingBank ? (
                <div className="bg-white rounded-2xl border border-[#E3E7F0] p-6 text-center text-xs text-[#5C6476]">
                  Loading live questions from Supabase...
                </div>
              ) : bankItems.length === 0 ? (
                <div className="bg-white rounded-2xl border border-[#E3E7F0] p-6 text-center text-xs text-[#5C6476]">
                  No questions loaded yet. Add questions using the &quot;Add Question&quot; tab!
                </div>
              ) : (
                bankItems.map((q) => (
                  <div
                    key={q.id}
                    className="bg-white rounded-2xl border border-[#E3E7F0] p-4 space-y-2.5"
                  >
                    <div className="flex flex-wrap items-center justify-between gap-2">
                      <div className="flex flex-wrap items-center gap-1.5">
                        <span className="text-[11px] font-semibold px-2.5 py-0.5 rounded-full bg-[#E8EEFF] text-[#1E3A8A]">
                          {q.exam_slug}
                        </span>
                        <span className="text-[11px] text-[#5C6476]">{q.section_slug}</span>
                      </div>
                      <span
                        className={`text-[11px] font-semibold px-2.5 py-0.5 rounded-full ${
                          q.status === 'published'
                            ? 'bg-[#DCFCE7] text-[#15803D]'
                            : 'bg-[#FFF4E5] text-[#D97706]'
                        }`}
                      >
                        {q.status}
                      </span>
                    </div>
                    <p className="text-sm font-semibold text-[#141824]">{q.question_bn}</p>
                    <p className="text-xs text-[#5C6476]">{q.question_en}</p>
                    <div className="flex flex-wrap items-center gap-2 pt-1">
                      <button
                        type="button"
                        onClick={() => toggleQuestionStatus(q)}
                        className="min-h-[40px] px-3 py-1.5 rounded-xl border border-[#E3E7F0] text-xs font-semibold"
                      >
                        {q.status === 'published' ? 'Move to Draft' : 'Publish Live'}
                      </button>
                      <button
                        type="button"
                        onClick={() => deleteQuestion(q.id)}
                        className="min-h-[40px] inline-flex items-center gap-1 px-3 py-1.5 rounded-xl border border-[#FEE2E2] text-[#B91C1C] text-xs font-semibold"
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                        Delete
                      </button>
                    </div>
                  </div>
                ))
              )}
            </div>
          )}
        </div>

        {/* Right Column: Quick Links for Mobile & Desktop */}
        <div className="space-y-4">
          <div className="bg-white rounded-2xl border border-[#E3E7F0] p-5">
            <h3 className="font-bold text-sm mb-1">App Release &amp; GitHub OTA</h3>
            <p className="text-xs text-[#5C6476] mb-4">
              Build Play Store AAB &amp; GitHub Release APK from one workflow
            </p>
            <div className="space-y-2 text-xs mb-4">
              <div className="p-3 rounded-xl bg-[#F7F8FA] flex justify-between">
                <span>Play Store AAB</span>
                <span className="font-mono font-semibold">playstore</span>
              </div>
              <div className="p-3 rounded-xl bg-[#F7F8FA] flex justify-between">
                <span>GitHub Release APK</span>
                <span className="font-mono font-semibold">github (OTA)</span>
              </div>
            </div>
            <a
              href="/releases"
              className="w-full min-h-[44px] inline-flex items-center justify-center gap-2 border border-[#1E3A8A] text-[#1E3A8A] text-xs font-semibold py-2.5 rounded-xl"
            >
              <Rocket className="w-3.5 h-3.5" />
              Manage GitHub Releases
            </a>
          </div>
        </div>
      </div>
    </AdminShell>
  );
}
