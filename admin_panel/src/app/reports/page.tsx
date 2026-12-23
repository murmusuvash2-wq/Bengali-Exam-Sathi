'use client';

import { useEffect, useState } from 'react';
import {
  Flag,
  CheckCircle2,
  XCircle,
  Edit3,
  RefreshCw,
  Save,
} from 'lucide-react';
import { AdminShell } from '@/components/AdminShell';
import { supabase } from '@/lib/supabase';

interface QuestionReportRow {
  id: string;
  question_id: string;
  exam_slug: string;
  section_name: string;
  topic: string;
  reason: string;
  question_snapshot: string;
  status: 'open' | 'fixed' | 'dismissed';
  admin_note: string;
  created_at: string;
}

interface EditableQuestionRow {
  id: string;
  question_bn: string;
  question_en: string;
  options_bn: string[];
  options_en: string[];
  correct_index: number;
  explanation_bn: string;
  explanation_en: string;
}

const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

export default function ReportedQuestionsPage() {
  const [reports, setReports] = useState<QuestionReportRow[]>([]);
  const [statusFilter, setStatusFilter] = useState<'open' | 'fixed' | 'dismissed' | 'all'>('open');
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState('');

  // Inline Question Fix Editor State
  const [editingReport, setEditingReport] = useState<QuestionReportRow | null>(null);
  const [editQuestion, setEditQuestion] = useState<EditableQuestionRow | null>(null);
  const [loadingQuestion, setLoadingQuestion] = useState(false);
  const [savingFix, setSavingFix] = useState(false);

  async function loadReports(filter = statusFilter) {
    if (!supabase) return;
    setLoading(true);
    let query = supabase
      .from('question_reports')
      .select('*')
      .order('created_at', { ascending: false })
      .limit(50);

    if (filter !== 'all') {
      query = query.eq('status', filter);
    }

    const { data, error } = await query;
    setLoading(false);
    if (error) {
      setMessage(`Error loading reports: ${error.message}`);
      return;
    }
    setReports((data ?? []) as QuestionReportRow[]);
  }

  useEffect(() => {
    loadReports(statusFilter);
  }, [statusFilter]);

  async function updateReportStatus(
    report: QuestionReportRow,
    nextStatus: 'fixed' | 'dismissed',
    note = ''
  ) {
    if (!supabase) return;
    const { data: sessionData } = await supabase.auth.getSession();
    const { error } = await supabase
      .from('question_reports')
      .update({
        status: nextStatus,
        admin_note: note || report.admin_note,
        resolved_by: sessionData.session?.user?.id ?? null,
        resolved_at: new Date().toISOString(),
      })
      .eq('id', report.id);

    if (error) {
      setMessage(error.message);
      return;
    }
    setMessage(`Report marked as ${nextStatus}.`);
    setEditingReport(null);
    setEditQuestion(null);
    await loadReports(statusFilter);
  }

  async function openQuestionFix(report: QuestionReportRow) {
    setEditingReport(report);
    setEditQuestion(null);
    setMessage('');

    if (!supabase || !UUID_REGEX.test(report.question_id)) {
      setMessage(
        'This report references a bundled offline preset ID. Mark it fixed/dismissed here and patch mock_wb_data/wb_pyq_bank if needed.'
      );
      return;
    }

    setLoadingQuestion(true);
    const { data, error } = await supabase
      .from('questions')
      .select(
        'id, question_bn, question_en, options_bn, options_en, correct_index, explanation_bn, explanation_en'
      )
      .eq('id', report.question_id)
      .maybeSingle();
    setLoadingQuestion(false);

    if (error || !data) {
      setMessage(error?.message || 'Underlying question row not found in Supabase.');
      return;
    }

    setEditQuestion({
      id: data.id,
      question_bn: data.question_bn ?? '',
      question_en: data.question_en ?? '',
      options_bn: Array.isArray(data.options_bn) ? data.options_bn : ['', '', '', ''],
      options_en: Array.isArray(data.options_en) ? data.options_en : ['', '', '', ''],
      correct_index: Number(data.correct_index ?? 0),
      explanation_bn: data.explanation_bn ?? '',
      explanation_en: data.explanation_en ?? '',
    });
  }

  async function saveQuestionFix() {
    if (!supabase || !editingReport || !editQuestion) return;
    setSavingFix(true);
    const { error } = await supabase
      .from('questions')
      .update({
        question_bn: editQuestion.question_bn,
        question_en: editQuestion.question_en,
        options_bn: editQuestion.options_bn,
        options_en: editQuestion.options_en,
        correct_index: editQuestion.correct_index,
        explanation_bn: editQuestion.explanation_bn,
        explanation_en: editQuestion.explanation_en,
      })
      .eq('id', editQuestion.id);
    setSavingFix(false);

    if (error) {
      setMessage(`Failed updating question: ${error.message}`);
      return;
    }
    await updateReportStatus(
      editingReport,
      'fixed',
      'Corrected in Supabase Question Bank'
    );
  }

  return (
    <AdminShell
      title="Reported Questions Queue"
      subtitle="Review student-flagged errors and patch Supabase questions live"
    >
      {message && (
        <div className="mb-4 rounded-xl border border-[#C7D4FF] bg-[#EEF2FF] px-4 py-3 text-xs font-medium text-[#1E3A8A]">
          {message}
        </div>
      )}

      <div className="flex flex-wrap items-center justify-between gap-2 mb-5">
        <div className="flex flex-wrap gap-1.5 bg-white p-1.5 rounded-2xl border border-[#E3E7F0]">
          {(['open', 'fixed', 'dismissed', 'all'] as const).map((tab) => (
            <button
              key={tab}
              type="button"
              onClick={() => setStatusFilter(tab)}
              className={`min-h-[40px] px-3.5 py-1.5 rounded-xl text-xs font-semibold capitalize transition ${
                statusFilter === tab
                  ? 'bg-[#1E3A8A] text-white'
                  : 'text-[#5C6476] hover:bg-[#F7F8FA]'
              }`}
            >
              {tab}
            </button>
          ))}
        </div>

        <button
          type="button"
          onClick={() => loadReports(statusFilter)}
          className="min-h-[44px] inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-white border border-[#E3E7F0] text-xs font-semibold"
        >
          <RefreshCw className="w-3.5 h-3.5" />
          Refresh
        </button>
      </div>

      {editingReport && editQuestion && (
        <div className="bg-white rounded-2xl border-2 border-[#1E3A8A] p-4 sm:p-5 mb-5 space-y-3">
          <div className="flex items-center justify-between gap-2">
            <h3 className="text-sm font-bold text-[#141824]">
              Edit Flagged Question ({editQuestion.id.slice(0, 8)}…)
            </h3>
            <button
              type="button"
              onClick={() => {
                setEditingReport(null);
                setEditQuestion(null);
              }}
              className="text-xs font-semibold text-[#5C6476]"
            >
              Close
            </button>
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
            <div>
              <label className="block text-[11px] font-semibold text-[#5C6476] mb-1">
                Question (English)
              </label>
              <textarea
                rows={3}
                value={editQuestion.question_en}
                onChange={(e) =>
                  setEditQuestion({ ...editQuestion, question_en: e.target.value })
                }
                className="w-full rounded-xl border border-[#E3E7F0] p-2.5 text-xs"
              />
            </div>
            <div>
              <label className="block text-[11px] font-semibold text-[#5C6476] mb-1">
                Question (Bengali)
              </label>
              <textarea
                rows={3}
                value={editQuestion.question_bn}
                onChange={(e) =>
                  setEditQuestion({ ...editQuestion, question_bn: e.target.value })
                }
                className="w-full rounded-xl border border-[#E3E7F0] p-2.5 text-xs"
              />
            </div>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5">
            {[0, 1, 2, 3].map((idx) => (
              <div
                key={idx}
                className="rounded-xl border border-[#E3E7F0] p-2.5 space-y-1.5"
              >
                <div className="flex items-center justify-between text-[11px] font-semibold">
                  <span>Option {String.fromCharCode(65 + idx)}</span>
                  <label className="inline-flex items-center gap-1 cursor-pointer">
                    <input
                      type="radio"
                      name="correct_option"
                      checked={editQuestion.correct_index === idx}
                      onChange={() =>
                        setEditQuestion({ ...editQuestion, correct_index: idx })
                      }
                    />
                    Correct
                  </label>
                </div>
                <input
                  type="text"
                  value={editQuestion.options_en[idx] ?? ''}
                  onChange={(e) => {
                    const next = [...editQuestion.options_en];
                    next[idx] = e.target.value;
                    setEditQuestion({ ...editQuestion, options_en: next });
                  }}
                  placeholder="English option"
                  className="w-full rounded-lg border border-[#E3E7F0] px-2.5 py-1.5 text-xs"
                />
                <input
                  type="text"
                  value={editQuestion.options_bn[idx] ?? ''}
                  onChange={(e) => {
                    const next = [...editQuestion.options_bn];
                    next[idx] = e.target.value;
                    setEditQuestion({ ...editQuestion, options_bn: next });
                  }}
                  placeholder="Bengali option"
                  className="w-full rounded-lg border border-[#E3E7F0] px-2.5 py-1.5 text-xs"
                />
              </div>
            ))}
          </div>

          <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
            <div>
              <label className="block text-[11px] font-semibold text-[#5C6476] mb-1">
                Explanation (English)
              </label>
              <textarea
                rows={2}
                value={editQuestion.explanation_en}
                onChange={(e) =>
                  setEditQuestion({ ...editQuestion, explanation_en: e.target.value })
                }
                className="w-full rounded-xl border border-[#E3E7F0] p-2.5 text-xs"
              />
            </div>
            <div>
              <label className="block text-[11px] font-semibold text-[#5C6476] mb-1">
                Explanation (Bengali)
              </label>
              <textarea
                rows={2}
                value={editQuestion.explanation_bn}
                onChange={(e) =>
                  setEditQuestion({ ...editQuestion, explanation_bn: e.target.value })
                }
                className="w-full rounded-xl border border-[#E3E7F0] p-2.5 text-xs"
              />
            </div>
          </div>

          <button
            type="button"
            disabled={savingFix}
            onClick={saveQuestionFix}
            className="min-h-[44px] inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-[#15803D] text-white text-xs font-semibold"
          >
            <Save className="w-4 h-4" />
            {savingFix ? 'Saving Fix...' : 'Save Question & Mark Fixed'}
          </button>
        </div>
      )}

      {loading || loadingQuestion ? (
        <div className="bg-white rounded-2xl border border-[#E3E7F0] p-6 text-center text-xs text-[#5C6476]">
          Loading flagged question queue...
        </div>
      ) : reports.length === 0 ? (
        <div className="bg-white rounded-2xl border border-[#E3E7F0] p-8 text-center space-y-2">
          <Flag className="w-7 h-7 mx-auto text-[#15803D]" />
          <p className="text-sm font-semibold text-[#141824]">
            No {statusFilter === 'all' ? '' : statusFilter} reports in queue
          </p>
          <p className="text-xs text-[#5C6476]">
            Student error reports from the mock test screen appear here instantly.
          </p>
        </div>
      ) : (
        <div className="space-y-3">
          {reports.map((report) => (
            <div
              key={report.id}
              className="bg-white rounded-2xl border border-[#E3E7F0] p-4 space-y-2.5"
            >
              <div className="flex flex-wrap items-center justify-between gap-2">
                <div className="flex flex-wrap items-center gap-1.5">
                  <span className="text-[11px] font-semibold px-2.5 py-0.5 rounded-full bg-[#E8EEFF] text-[#1E3A8A]">
                    {report.exam_slug || 'WB Exam'}
                  </span>
                  {report.section_name && (
                    <span className="text-[11px] text-[#5C6476]">
                      {report.section_name}
                    </span>
                  )}
                  <span className="text-[11px] font-mono text-[#5C6476]">
                    #{report.question_id.slice(0, 12)}
                  </span>
                </div>
                <span
                  className={`text-[11px] font-semibold px-2.5 py-0.5 rounded-full capitalize ${
                    report.status === 'open'
                      ? 'bg-[#FEF3C7] text-[#B45309]'
                      : report.status === 'fixed'
                      ? 'bg-[#DCFCE7] text-[#15803D]'
                      : 'bg-[#F1F5F9] text-[#475569]'
                  }`}
                >
                  {report.status}
                </span>
              </div>

              <div className="text-xs font-semibold text-[#B91C1C]">
                Reason: {report.reason}
              </div>
              {report.question_snapshot && (
                <p className="text-xs text-[#141824] bg-[#F7F8FA] rounded-xl p-2.5">
                  {report.question_snapshot}
                </p>
              )}

              <div className="flex flex-wrap gap-2 pt-1">
                <button
                  type="button"
                  onClick={() => openQuestionFix(report)}
                  className="min-h-[40px] inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-[#1E3A8A] text-white text-xs font-semibold"
                >
                  <Edit3 className="w-3.5 h-3.5" />
                  Inspect &amp; Fix
                </button>
                {report.status !== 'fixed' && (
                  <button
                    type="button"
                    onClick={() => updateReportStatus(report, 'fixed')}
                    className="min-h-[40px] inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl border border-[#BBF7D0] text-[#15803D] text-xs font-semibold"
                  >
                    <CheckCircle2 className="w-3.5 h-3.5" />
                    Mark Fixed
                  </button>
                )}
                {report.status !== 'dismissed' && (
                  <button
                    type="button"
                    onClick={() => updateReportStatus(report, 'dismissed')}
                    className="min-h-[40px] inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl border border-[#E3E7F0] text-[#5C6476] text-xs font-semibold"
                  >
                    <XCircle className="w-3.5 h-3.5" />
                    Dismiss
                  </button>
                )}
              </div>
            </div>
          ))}
        </div>
      )}
    </AdminShell>
  );
}
