'use client';

import { useState } from 'react';
import { Sparkles, CheckCircle2, Rocket } from 'lucide-react';
import { AdminShell } from '@/components/AdminShell';
import { supabase } from '@/lib/supabase';

interface GeneratedMcq {
  question_bn: string;
  question_en: string;
  options_bn: string[];
  options_en: string[];
  correct_index: number;
  explanation_bn: string;
  explanation_en: string;
  source_tag: string;
}

const SAMPLE_PREVIEW: GeneratedMcq = {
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
    'Teesta is historically called North Bengal\'s River of Sorrow, and the Teesta Barrage sits at Gajoldoba in Jalpaiguri.',
  source_tag: 'WBPSC Standard',
};

export default function AdminDashboardPage() {
  const [examSlug, setExamSlug] = useState('wbcs-prelims');
  const [sectionSlug, setSectionSlug] = useState('wb-geography');
  const [difficulty, setDifficulty] = useState('moderate');
  const [questionFormat, setQuestionFormat] = useState('multi_statement');
  const [topic, setTopic] = useState('Rivers of North Bengal and Teesta Project');
  const [count, setCount] = useState(5);
  const [generating, setGenerating] = useState(false);
  const [statusMsg, setStatusMsg] = useState('');
  const [previewList, setPreviewList] = useState<GeneratedMcq[]>([SAMPLE_PREVIEW]);

  async function handleGenerate() {
    setGenerating(true);
    setStatusMsg('');
    if (!supabase) {
      setTimeout(() => {
        setGenerating(false);
        setStatusMsg('Preview mode: Set NEXT_PUBLIC_SUPABASE_URL to call live Gemini Edge Function.');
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
      setStatusMsg(`Generated ${data.questions.length} bilingual questions.`);
    }
  }

  async function handlePublish(item: GeneratedMcq) {
    if (!supabase) {
      setStatusMsg('Configure Supabase .env.local to publish directly to PostgreSQL.');
      return;
    }
    const { error } = await supabase.from('questions').insert({
      exam_slug: examSlug,
      section_slug: sectionSlug,
      topic,
      question_format: questionFormat,
      difficulty,
      ...item,
      status: 'published',
    });
    setStatusMsg(error ? error.message : 'Published question to Supabase Question Bank.');
  }

  return (
    <AdminShell
      title="Overview & AI Question Studio"
      subtitle="Generate & verify genuine West Bengal exam standard bilingual MCQs"
    >
      {/* KPI Row */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
        {[
          { label: 'Official WB Exam Presets', value: '5 Active', sub: 'WBCS, WBP, Food SI, TET, Clerkship' },
          { label: 'Target Question Formats', value: '6 Types', sub: 'Multi-Statement, Match, Numerical, PYP' },
          { label: 'Backend & Hosting', value: 'Free Tier', sub: 'Supabase (Mumbai) + Vercel' },
          { label: 'Release Channels', value: 'APK + AAB', sub: 'GitHub OTA & Google Play' },
        ].map((kpi) => (
          <div
            key={kpi.label}
            className="bg-white rounded-2xl border border-[#E3E7F0] p-4"
          >
            <div className="text-xs font-semibold uppercase tracking-wide text-[#5C6476]">
              {kpi.label}
            </div>
            <div className="text-2xl font-bold text-[#141824] mt-1">{kpi.value}</div>
            <div className="text-xs text-[#1E3A8A] mt-1">{kpi.sub}</div>
          </div>
        ))}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* AI Bilingual MCQ Generator */}
        <div className="lg:col-span-2 space-y-4">
          <div className="bg-white rounded-2xl border border-[#E3E7F0] p-6">
            <div className="flex items-center justify-between mb-4">
              <div>
                <h2 className="text-base font-bold">AI Bilingual MCQ Generator</h2>
                <p className="text-xs text-[#5C6476]">
                  Produces authentic বাংলা + English questions via Gemini Edge Function
                </p>
              </div>
              <span className="text-xs font-semibold px-2.5 py-1 rounded-full bg-[#FFF4E5] text-[#D97706]">
                Gemini 2.5 Flash
              </span>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-3 mb-3">
              <div>
                <label className="block text-xs font-semibold mb-1">Target Exam</label>
                <select
                  value={examSlug}
                  onChange={(e) => setExamSlug(e.target.value)}
                  className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
                >
                  <option value="wbcs-prelims">WBCS Prelims</option>
                  <option value="wbp-constable">WBP Constable / SI</option>
                  <option value="wbpsc-food-si">WBPSC Food SI</option>
                  <option value="wb-primary-tet">WB Primary TET</option>
                  <option value="wbpsc-clerkship">WBPSC Clerkship</option>
                  <option value="anm-gnm">WBJEEB ANM &amp; GNM</option>
                </select>
              </div>
              <div>
                <label className="block text-xs font-semibold mb-1">Subject / Section</label>
                <select
                  value={sectionSlug}
                  onChange={(e) => setSectionSlug(e.target.value)}
                  className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
                >
                  <option value="wb-geography">WB Geography</option>
                  <option value="inm">Indian National Movement</option>
                  <option value="polity-economy">Polity &amp; Economy</option>
                  <option value="arithmetic">Arithmetic</option>
                  <option value="cdp">Primary TET CDP</option>
                  <option value="life-science">Life Science (ANM/GNM)</option>
                  <option value="physical-science">Physical Science (ANM/GNM)</option>
                  <option value="logical-reasoning">Logical Reasoning</option>
                </select>
              </div>
              <div>
                <label className="block text-xs font-semibold mb-1">Format & Difficulty</label>
                <select
                  value={questionFormat}
                  onChange={(e) => setQuestionFormat(e.target.value)}
                  className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
                >
                  <option value="multi_statement">Multi-Statement ({difficulty})</option>
                  <option value="match_list">Match List-I & II</option>
                  <option value="numerical">Arithmetic Shortcut</option>
                  <option value="pedagogy">TET Pedagogy Scenario</option>
                </select>
              </div>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-4 gap-3 mb-4">
              <div className="md:col-span-3">
                <label className="block text-xs font-semibold mb-1">Syllabus Topic</label>
                <input
                  value={topic}
                  onChange={(e) => setTopic(e.target.value)}
                  className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold mb-1">Count</label>
                <select
                  value={count}
                  onChange={(e) => setCount(Number(e.target.value))}
                  className="w-full rounded-xl border border-[#E3E7F0] px-3 py-2 text-sm bg-white"
                >
                  <option value={5}>5 MCQs</option>
                  <option value={10}>10 MCQs</option>
                  <option value={15}>15 MCQs</option>
                </select>
              </div>
            </div>

            <div className="flex items-center gap-3">
              <button
                onClick={handleGenerate}
                disabled={generating}
                className="inline-flex items-center gap-2 bg-[#1E3A8A] text-white text-sm font-semibold px-4 py-2.5 rounded-xl hover:opacity-95 disabled:opacity-60"
              >
                <Sparkles className="w-4 h-4" />
                {generating ? 'Generating...' : 'Generate Bilingual MCQs (বাং + EN)'}
              </button>
              <select
                value={difficulty}
                onChange={(e) => setDifficulty(e.target.value)}
                className="rounded-xl border border-[#E3E7F0] px-3 py-2 text-xs bg-white"
              >
                <option value="moderate">Difficulty: Moderate</option>
                <option value="hard">Difficulty: Hard (WBCS Mains)</option>
              </select>
            </div>

            {statusMsg && (
              <p className="mt-3 text-xs text-[#1E3A8A] font-medium">{statusMsg}</p>
            )}
          </div>

          {/* Preview Generated Card */}
          {previewList.map((item, idx) => (
            <div key={idx} className="bg-white rounded-2xl border border-[#E3E7F0] p-6">
              <div className="flex items-center justify-between mb-3">
                <span className="text-xs font-semibold px-2.5 py-1 rounded-full bg-[#E8EEFF] text-[#1E3A8A]">
                  Q{idx + 1} • {item.source_tag}
                </span>
                <button
                  onClick={() => handlePublish(item)}
                  className="inline-flex items-center gap-1.5 bg-[#1E3A8A] text-white text-xs font-semibold px-3 py-2 rounded-lg"
                >
                  <CheckCircle2 className="w-3.5 h-3.5" />
                  Publish to Supabase
                </button>
              </div>
              <p className="font-semibold text-sm text-[#141824] mb-1">{item.question_bn}</p>
              <p className="text-xs text-[#5C6476] mb-4">{item.question_en}</p>
              <div className="grid grid-cols-1 md:grid-cols-2 gap-2">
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
        </div>

        {/* Right Sidebar: GitHub Release & Recent Alerts */}
        <div className="space-y-4">
          <div className="bg-white rounded-2xl border border-[#E3E7F0] p-5">
            <h3 className="font-bold text-sm mb-1">App Release & GitHub OTA</h3>
            <p className="text-xs text-[#5C6476] mb-4">
              Build both Play Store AAB & GitHub Release APK from one workflow
            </p>
            <div className="space-y-2 text-xs mb-4">
              <div className="p-3 rounded-xl bg-[#F7F8FA] flex justify-between">
                <span>Play Store AAB</span>
                <span className="font-mono font-semibold">playstore flavor</span>
              </div>
              <div className="p-3 rounded-xl bg-[#F7F8FA] flex justify-between">
                <span>GitHub Release APK</span>
                <span className="font-mono font-semibold">github flavor (OTA)</span>
              </div>
            </div>
            <a
              href="/releases"
              className="w-full inline-flex items-center justify-center gap-2 border border-[#1E3A8A] text-[#1E3A8A] text-xs font-semibold py-2.5 rounded-xl"
            >
              <Rocket className="w-3.5 h-3.5" />
              Manage GitHub Releases
            </a>
          </div>

          <div className="bg-white rounded-2xl border border-[#E3E7F0] p-5">
            <h3 className="font-bold text-sm mb-3">Recent WB Exam Alerts</h3>
            <div className="space-y-2 text-xs">
              {[
                { exam: 'WBPSC Clerkship', tag: 'Form Out' },
                { exam: 'WBP Constable', tag: 'Admit Card' },
                { exam: 'Primary TET', tag: 'Upcoming' },
              ].map((row) => (
                <div
                  key={row.exam}
                  className="flex items-center justify-between py-2 border-b border-[#E3E7F0] last:border-none"
                >
                  <span className="font-medium">{row.exam}</span>
                  <span className="px-2 py-0.5 rounded-full bg-[#E8EEFF] text-[#1E3A8A] font-semibold">
                    {row.tag}
                  </span>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </AdminShell>
  );
}
