import React, { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  AlertTriangle,
  ArrowRight,
  Calendar,
  Check,
  CheckCircle2,
  Code2,
  Copy,
  FileText,
  MapPin,
  Recycle,
  RotateCcw,
  Scale,
  ShieldCheck,
  Trash2,
  UserCheck
} from 'lucide-react';
import type { AuthUser } from '../../types/telemetry';
import {
  INORGANIC_CATEGORIES,
  INORGANIC_CATEGORY_LABELS,
  INORGANIC_DEFAULT_LOCATION,
  type InorganicCategory
} from '../../types/inorganic';
import { API_ENABLED, ApiError, getErrorMessage } from '../../services/apiClient';
import { InorganicDataStatus } from './InorganicDataStatus';
import {
  computeMonthlyAggregates,
  formatMonthShortId,
  formatShortDateId,
  getMonthKeyFromDate,
  getTodayDateString,
  useInorganic
} from '../../services/inorganicContext';

interface InorganicInputSectionProps {
  user: AuthUser;
}

export const InorganicInputSection: React.FC<InorganicInputSectionProps> = ({ user }) => {
  const { logs, addEntry, deleteEntry, resetInorganicDemo } = useInorganic();

  const [recordedDate, setRecordedDate] = useState<string>(() => getTodayDateString());
  const [category, setCategory] = useState<InorganicCategory | null>(null);
  const [weightInput, setWeightInput] = useState<string>('');
  const [saving, setSaving] = useState<boolean>(false);
  const [saveError, setSaveError] = useState<string | null>(null);
  const [notesInput, setNotesInput] = useState<string>('');
  const [fieldErrors, setFieldErrors] = useState<{
    date?: string;
    category?: string;
    weight?: string;
  }>({});
  const [feedback, setFeedback] = useState<{ title: string; detail: string } | null>(null);
  const [confirmDeleteId, setConfirmDeleteId] = useState<string | null>(null);
  const [showApiPanel, setShowApiPanel] = useState<boolean>(false);
  const [apiTab, setApiTab] = useState<'create' | 'list'>('create');
  const [copiedApi, setCopiedApi] = useState<boolean>(false);

  const parsedWeight = Number(weightInput);
  const validDraftWeight =
    weightInput.trim() !== '' && Number.isFinite(parsedWeight) && parsedWeight > 0
      ? Math.round(parsedWeight * 10) / 10
      : 0;

  // Live preview of daily & monthly averages if this entry is saved
  const livePreview = useMemo(() => {
    const targetMonthKey = getMonthKeyFromDate(recordedDate || getTodayDateString());
    const simulatedLogs =
      validDraftWeight > 0
        ? [
            {
              id: 'draft',
              recorded_date: recordedDate,
              weight_kg: validDraftWeight,
              location_name: INORGANIC_DEFAULT_LOCATION,
              recorded_by: user.name,
              notes: notesInput.trim() || null,
              created_at: new Date().toISOString()
            },
            ...logs
          ]
        : logs;

    const dayTotal = simulatedLogs
      .filter((l) => l.recorded_date === recordedDate)
      .reduce((sum, l) => sum + l.weight_kg, 0);

    const monthly = computeMonthlyAggregates(simulatedLogs);
    const curMonthAgg = monthly.find((m) => m.monthKey === targetMonthKey);
    const overallMonthlyAvg =
      monthly.length > 0
        ? monthly.reduce((acc, m) => acc + m.total_weight_kg, 0) / monthly.length
        : 0;

    return {
      monthLabel: formatMonthShortId(targetMonthKey),
      dayTotal: Math.round(dayTotal * 10) / 10,
      avgDailyKg: curMonthAgg?.avg_daily_kg ?? 0,
      recordedDays: curMonthAgg?.recorded_days ?? 0,
      monthTotalKg: curMonthAgg?.total_weight_kg ?? 0,
      overallMonthlyAvgKg: Math.round(overallMonthlyAvg * 10) / 10
    };
  }, [logs, recordedDate, validDraftWeight, notesInput, user.name]);

  const apiPayloadText = useMemo(() => {
    if (apiTab === 'create') {
      return JSON.stringify(
        {
          category: category ?? 'plastik',
          recorded_date: recordedDate,
          weight_kg: validDraftWeight > 0 ? validDraftWeight : 25.5,
          location_name: INORGANIC_DEFAULT_LOCATION,
          notes: notesInput.trim() || 'Penimbangan harian anorganik oleh petugas'
        },
        null,
        2
      );
    }
    return JSON.stringify(
      {
        status: 'success',
        meta: { total: 1, total_weight_kg: 25.5 },
        data: [
          {
            id: 1,
            category: 'plastik',
            weight_kg: 25.5,
            location_name: INORGANIC_DEFAULT_LOCATION,
            recorded_date: recordedDate,
            recorded_by: user.name,
            notes: null,
            input_source: 'manual'
          }
        ]
      },
      null,
      2
    );
  }, [apiTab, category, recordedDate, validDraftWeight, notesInput, user.name]);

  const handleQuickAddWeight = (deltaKg: number) => {
    const base = Number.isFinite(parsedWeight) && weightInput.trim() !== '' ? parsedWeight : 0;
    const next = Math.round(Math.min(2000, Math.max(0, base + deltaKg)) * 10) / 10;
    setWeightInput(String(next));
    if (fieldErrors.weight) setFieldErrors((p) => ({ ...p, weight: undefined }));
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (saving) return;
    const errs: { date?: string; category?: string; weight?: string } = {};

    if (!recordedDate) {
      errs.date = 'Pilih tanggal pencatatan sampah anorganik.';
    } else if (recordedDate > getTodayDateString()) {
      errs.date = 'Tanggal tidak boleh melebihi hari ini.';
    }
    if (!category) {
      errs.category = 'Pilih kategori sampah.';
    }
    if (weightInput.trim() === '' || Number.isNaN(parsedWeight)) {
      errs.weight = 'Masukkan angka berat sampah anorganik (kg).';
    } else if (parsedWeight < 0.1) {
      errs.weight = 'Berat minimal 0,1 kg.';
    } else if (parsedWeight > 2000) {
      errs.weight = 'Berat melebihi batas maksimum per input (2.000 kg).';
    }

    setFieldErrors(errs);
    setSaveError(null);
    setFeedback(null);
    if (Object.keys(errs).length > 0 || !category) return;

    setSaving(true);
    let saved;
    try {
      saved = await addEntry({
        recordedDate,
        category,
        weightKg: parsedWeight,
        notes: notesInput,
        recordedBy: user.name
      });
    } catch (err) {
      // Isian tidak dihapus supaya petugas bisa memperbaiki atau mencoba lagi.
      const fields = err instanceof ApiError ? err.fields : {};
      setFieldErrors({
        date: fields.recorded_date,
        category: fields.category,
        weight: fields.weight_kg
      });
      // Koneksi putus di tengah jalan: server mungkin sudah menyimpan, jangan sampai dobel.
      const uncertain = err instanceof ApiError && err.status === 0;
      setSaveError(
        uncertain
          ? `${getErrorMessage(err)} Cek dulu Riwayat Input sebelum mengirim ulang, agar tidak tercatat dua kali.`
          : `Data belum tersimpan. ${getErrorMessage(err)}`
      );
      return;
    } finally {
      setSaving(false);
    }

    setFeedback({
      title: `Data anorganik ${formatShortDateId(saved.recorded_date)} berhasil disimpan`,
      detail: `Ditambahkan ${saved.weight_kg.toFixed(1)} kg ${INORGANIC_CATEGORY_LABELS[category].toLowerCase()} oleh ${saved.recorded_by}. Rata-rata harian & bulanan otomatis diperbarui.`
    });
    setWeightInput('');
    setNotesInput('');
  };

  const handleCopyApi = async () => {
    try {
      await navigator.clipboard.writeText(apiPayloadText);
      setCopiedApi(true);
      window.setTimeout(() => setCopiedApi(false), 1800);
    } catch {
      // Clipboard unavailable
    }
  };

  const isAdmin = user.role === 'admin';

  return (
    <div className="space-y-5">
      <InorganicDataStatus />

      {feedback && (
        <div
          role="status"
          aria-live="polite"
          className="flex flex-col justify-between gap-3 rounded-2xl border border-forest/30 bg-forest-mist p-4 text-forest-deep shadow-sm sm:flex-row sm:items-center"
        >
          <div className="flex items-start gap-3">
            <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-forest" />
            <div>
              <p className="text-sm font-semibold">{feedback.title}</p>
              <p className="mt-0.5 font-mono text-xs text-forest-dark">{feedback.detail}</p>
            </div>
          </div>
          <Link
            to="/anorganik"
            className="inline-flex min-h-[38px] shrink-0 items-center gap-1.5 rounded-xl bg-forest px-3.5 py-1.5 font-mono text-[11px] font-medium text-white transition-colors hover:bg-forest-dark"
          >
            <span>Lihat Grafik Anorganik</span>
            <ArrowRight className="h-3.5 w-3.5" />
          </Link>
        </div>
      )}

      <div className="grid grid-cols-1 gap-6 lg:grid-cols-12 lg:items-start">
        {/* LEFT COLUMN (7 cols): SIMPLE WEIGHT-ONLY MANUAL FORM */}
        <section
          aria-labelledby="form-anorganik-heading"
          className="rounded-3xl border border-blueprint bg-white p-5 shadow-sm sm:p-7 lg:col-span-7"
        >
          <div className="flex items-center gap-2.5 border-b border-blueprint pb-4">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-forest-mist text-forest">
              <Recycle className="h-5 w-5" />
            </div>
            <div>
              <h2 id="form-anorganik-heading" className="font-serif text-xl font-semibold text-ink">
                Input Berat Sampah Anorganik
              </h2>
              <p className="text-xs text-ink-muted">
                Masukkan tanggal, kategori, dan berat (kg). Rata-rata harian &amp; bulanan dihitung
                otomatis.
              </p>
            </div>
          </div>

          {/* Single Primary Location Card */}
          <div className="mt-5 flex flex-wrap items-center justify-between gap-2 rounded-2xl border border-blueprint bg-canvas/75 p-4">
            <div className="flex items-center gap-2.5">
              <MapPin className="h-4 w-4 text-forest" />
              <div>
                <p className="font-mono text-[10px] uppercase tracking-wider text-ink-muted">
                  LOKASI PENCATATAN UTAMA
                </p>
                <p className="text-sm font-semibold text-ink">{INORGANIC_DEFAULT_LOCATION}</p>
              </div>
            </div>
            <span className="rounded-lg bg-forest-mist px-2.5 py-1 font-mono text-[10px] font-semibold text-forest-dark">
              BERAT PER KATEGORI
            </span>
          </div>

          <form onSubmit={handleSubmit} noValidate className="mt-5 space-y-5">
            <div className="grid grid-cols-1 gap-4 sm:grid-cols-2">
              {/* Date Input */}
              <div>
                <label
                  htmlFor="inorg-date"
                  className="mb-1.5 flex items-center justify-between text-xs font-semibold text-ink"
                >
                  <span className="flex items-center gap-1.5">
                    <Calendar className="h-3.5 w-3.5 text-forest" />
                    Tanggal Penimbangan
                  </span>
                  <button
                    type="button"
                    onClick={() => setRecordedDate(getTodayDateString())}
                    className="cursor-pointer font-mono text-[10px] font-semibold text-forest underline underline-offset-2 hover:text-forest"
                  >
                    Hari ini
                  </button>
                </label>
                <input
                  id="inorg-date"
                  type="date"
                  max={getTodayDateString()}
                  value={recordedDate}
                  onChange={(e) => {
                    setRecordedDate(e.target.value);
                    if (fieldErrors.date) setFieldErrors((p) => ({ ...p, date: undefined }));
                  }}
                  aria-invalid={Boolean(fieldErrors.date)}
                  aria-describedby={fieldErrors.date ? 'inorg-date-error' : undefined}
                  className={`min-h-[46px] w-full rounded-xl border bg-white px-3.5 font-mono text-sm font-semibold text-ink transition-colors ${
                    fieldErrors.date
                      ? 'border-red-400 focus:border-red-600'
                      : 'border-blueprint focus:border-forest'
                  }`}
                />
                {fieldErrors.date && (
                  <p id="inorg-date-error" className="mt-1.5 text-xs text-red-700">
                    {fieldErrors.date}
                  </p>
                )}
              </div>

              {/* Weight Input */}
              <div>
                <label
                  htmlFor="inorg-weight"
                  className="mb-1.5 flex items-center justify-between text-xs font-semibold text-ink"
                >
                  <span className="flex items-center gap-1.5">
                    <Scale className="h-3.5 w-3.5 text-forest" />
                    Berat (kg)
                  </span>
                  <span className="font-mono text-[10px] font-normal text-ink-muted">
                    0,1 – 2.000 kg
                  </span>
                </label>
                <input
                  id="inorg-weight"
                  type="number"
                  inputMode="decimal"
                  step="0.1"
                  min="0.1"
                  max="2000"
                  placeholder="Contoh: 24.5"
                  value={weightInput}
                  onChange={(e) => {
                    setWeightInput(e.target.value);
                    if (fieldErrors.weight) setFieldErrors((p) => ({ ...p, weight: undefined }));
                  }}
                  aria-invalid={Boolean(fieldErrors.weight)}
                  aria-describedby={fieldErrors.weight ? 'inorg-weight-error' : undefined}
                  className={`min-h-[46px] w-full rounded-xl border bg-white px-3.5 font-mono text-base font-semibold tabular-nums text-ink placeholder:font-sans placeholder:text-sm placeholder:font-normal placeholder:text-ink-subtle transition-colors ${
                    fieldErrors.weight
                      ? 'border-red-400 focus:border-red-600'
                      : 'border-blueprint focus:border-forest'
                  }`}
                />
                {fieldErrors.weight && (
                  <p id="inorg-weight-error" className="mt-1.5 text-xs text-red-700">
                    {fieldErrors.weight}
                  </p>
                )}
              </div>
            </div>

            {/* Category (required by POST /api/inorganic) */}
            <fieldset aria-describedby={fieldErrors.category ? 'inorg-category-error' : undefined}>
              <legend className="mb-1.5 flex items-center gap-1.5 text-xs font-semibold text-ink">
                <Recycle className="h-3.5 w-3.5 text-forest" />
                Kategori Sampah
              </legend>
              <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
                {INORGANIC_CATEGORIES.map((item) => (
                  <label
                    key={item}
                    className={`flex min-h-[46px] cursor-pointer items-center justify-center rounded-xl border px-3 text-sm font-semibold transition-colors focus-within:ring-2 focus-within:ring-forest focus-within:ring-offset-2 ${
                      category === item
                        ? 'border-forest bg-forest text-white'
                        : fieldErrors.category
                          ? 'border-red-400 bg-white text-ink'
                          : 'border-blueprint bg-white text-ink hover:border-forest'
                    }`}
                  >
                    <input
                      type="radio"
                      name="inorg-category"
                      value={item}
                      checked={category === item}
                      onChange={() => {
                        setCategory(item);
                        setFieldErrors((p) => ({ ...p, category: undefined }));
                      }}
                      className="sr-only"
                    />
                    {INORGANIC_CATEGORY_LABELS[item]}
                  </label>
                ))}
              </div>
              {fieldErrors.category && (
                <p id="inorg-category-error" className="mt-1.5 text-xs text-red-700">
                  {fieldErrors.category}
                </p>
              )}
            </fieldset>

            {/* Quick Weight Increment Helpers */}
            <div className="flex flex-wrap items-center gap-1.5">
              <span className="mr-1 font-mono text-[10px] uppercase tracking-wider text-ink-muted">
                Tambah Cepat:
              </span>
              {[5, 10, 25].map((inc) => (
                <button
                  key={inc}
                  type="button"
                  onClick={() => handleQuickAddWeight(inc)}
                  className="min-h-[34px] cursor-pointer rounded-lg border border-forest/25 bg-white px-3 py-1 font-mono text-[11px] font-medium text-forest-dark transition-colors hover:bg-forest hover:text-white"
                >
                  +{inc} kg
                </button>
              ))}
              {weightInput && (
                <button
                  type="button"
                  onClick={() => setWeightInput('')}
                  className="min-h-[34px] cursor-pointer rounded-lg border border-blueprint bg-canvas px-2.5 py-1 font-mono text-[11px] text-ink-muted hover:text-ink"
                >
                  Bersihkan
                </button>
              )}
            </div>

            {/* Notes Input */}
            <div>
              <label
                htmlFor="inorg-notes"
                className="mb-1.5 flex items-center justify-between text-xs font-semibold text-ink"
              >
                <span className="flex items-center gap-1.5">
                  <FileText className="h-3.5 w-3.5 text-forest" />
                  Catatan Lapangan (Opsional)
                </span>
                <span className="font-mono text-[10px] font-normal text-ink-muted">
                  {notesInput.length}/255
                </span>
              </label>
              <input
                id="inorg-notes"
                type="text"
                maxLength={255}
                value={notesInput}
                onChange={(e) => setNotesInput(e.target.value)}
                placeholder="Contoh: Penimbangan sore dari pengumpulan bank sampah"
                className="min-h-[46px] w-full rounded-xl border border-blueprint bg-white px-3.5 text-sm text-ink placeholder:text-ink-subtle focus:border-forest"
              />
            </div>

            {/* Live Average Impact Preview */}
            <div className="rounded-2xl border border-forest/15 bg-ivory/85 p-4">
              <p className="font-mono text-[10px] font-semibold uppercase tracking-[0.16em] text-forest-dark">
                PRATINJAU OTOMATIS RATA-RATA ({livePreview.monthLabel.toUpperCase()})
              </p>
              <div className="mt-3 grid grid-cols-1 gap-3 sm:grid-cols-3">
                <div className="rounded-xl border border-blueprint/80 bg-white p-3">
                  <p className="font-mono text-[10px] uppercase text-ink-muted">
                    Total {formatShortDateId(recordedDate)}
                  </p>
                  <p className="mt-1 font-serif text-xl font-semibold tabular-nums text-ink">
                    {livePreview.dayTotal.toFixed(1)}{' '}
                    <span className="font-mono text-[11px] font-normal text-ink-muted">kg</span>
                  </p>
                </div>
                <div className="rounded-xl border border-blueprint/80 bg-white p-3">
                  <p className="font-mono text-[10px] uppercase text-ink-muted">Rata-Rata Harian</p>
                  <p className="mt-1 font-serif text-xl font-semibold tabular-nums text-forest-dark">
                    {livePreview.avgDailyKg.toFixed(1)}{' '}
                    <span className="font-mono text-[11px] font-normal text-ink-muted">kg/hr</span>
                  </p>
                </div>
                <div className="rounded-xl border border-blueprint/80 bg-white p-3">
                  <p className="font-mono text-[10px] uppercase text-ink-muted">
                    Rata-Rata Bulanan
                  </p>
                  <p className="mt-1 font-serif text-xl font-semibold tabular-nums text-forest">
                    {livePreview.overallMonthlyAvgKg.toFixed(1)}{' '}
                    <span className="font-mono text-[11px] font-normal text-ink-muted">kg/bln</span>
                  </p>
                </div>
              </div>
            </div>

            {saveError && (
              <div
                role="alert"
                className="flex items-start gap-2.5 rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-xs leading-relaxed text-red-900"
              >
                <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0 text-red-700" />
                <span>{saveError}</span>
              </div>
            )}

            <button
              type="submit"
              disabled={saving}
              className="disabled:cursor-wait disabled:opacity-60 flex min-h-[48px] w-full cursor-pointer items-center justify-center gap-2 rounded-xl bg-forest-deep px-5 py-3 font-mono text-xs font-medium tracking-[0.14em] text-white shadow-sm transition-all duration-200 hover:-translate-y-0.5 hover:bg-forest active:translate-y-0"
            >
              <CheckCircle2 className="h-4 w-4" />
              <span>{saving ? 'MENYIMPAN...' : 'SIMPAN DATA ANORGANIK'}</span>
            </button>
          </form>
        </section>

        {/* RIGHT COLUMN (5 cols): RECENT INORGANIC LOGS + API JSON + ADMIN */}
        <div className="space-y-5 lg:col-span-5">
          <section
            aria-labelledby="riwayat-anorganik-heading"
            className="rounded-3xl border border-blueprint bg-white p-5 shadow-sm sm:p-6"
          >
            <div className="flex items-center justify-between gap-2 border-b border-blueprint pb-3.5">
              <div>
                <h2
                  id="riwayat-anorganik-heading"
                  className="font-serif text-xl font-semibold text-ink"
                >
                  Riwayat Input Anorganik
                </h2>
                <p className="text-xs text-ink-muted">
                  Menampilkan 15 catatan penimbangan terbaru.
                </p>
              </div>
              <span className="rounded-lg bg-forest-mist px-2.5 py-1 font-mono text-[10px] font-semibold text-forest-dark">
                {logs.length} total
              </span>
            </div>

            <div className="mt-4 max-h-[400px] space-y-2.5 overflow-y-auto pr-1">
              {logs.length === 0 && (
                <p className="py-6 text-center text-sm text-ink-muted">Belum ada catatan.</p>
              )}
              {logs.slice(0, 15).map((log) => (
                <article
                  key={log.id}
                  className="rounded-2xl border border-blueprint/80 bg-canvas/65 p-3.5"
                >
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-mono text-xs font-semibold text-ink">
                      {formatShortDateId(log.recorded_date)}{' '}
                      <span className="font-normal text-ink-subtle">({log.recorded_date})</span>
                    </span>
                    <span className="font-mono text-sm font-semibold tabular-nums text-forest-dark">
                      {log.category && (
                        <span className="mr-2 font-sans text-xs font-medium text-ink-muted">
                          {INORGANIC_CATEGORY_LABELS[log.category]}
                        </span>
                      )}
                      {log.weight_kg.toFixed(1)} kg
                    </span>
                  </div>

                  <div className="mt-1.5 flex items-center justify-between gap-2">
                    <span className="inline-flex items-center gap-1 font-mono text-[11px] text-ink-muted">
                      <UserCheck className="h-3 w-3 text-forest" />
                      {log.recorded_by}
                    </span>

                    {API_ENABLED ? null : confirmDeleteId === log.id ? (
                      <div className="flex items-center gap-1.5">
                        <button
                          type="button"
                          onClick={() => {
                            deleteEntry(log.id);
                            setConfirmDeleteId(null);
                          }}
                          className="min-h-[28px] cursor-pointer rounded-md bg-red-700 px-2 py-0.5 font-mono text-[10px] font-semibold text-white hover:bg-red-800"
                        >
                          Hapus
                        </button>
                        <button
                          type="button"
                          onClick={() => setConfirmDeleteId(null)}
                          className="min-h-[28px] cursor-pointer rounded-md border border-blueprint bg-white px-2 py-0.5 font-mono text-[10px] text-ink-muted"
                        >
                          Batal
                        </button>
                      </div>
                    ) : (
                      <button
                        type="button"
                        onClick={() => setConfirmDeleteId(log.id)}
                        aria-label={`Hapus catatan tanggal ${log.recorded_date}`}
                        className="flex h-7 w-7 cursor-pointer items-center justify-center rounded-lg text-ink-subtle transition-colors hover:bg-red-50 hover:text-red-700"
                      >
                        <Trash2 className="h-3.5 w-3.5" />
                      </button>
                    )}
                  </div>

                  {log.notes && (
                    <p className="mt-1 text-xs leading-relaxed text-ink-muted">“{log.notes}”</p>
                  )}
                </article>
              ))}
            </div>
          </section>

          {/* Collapsible API Contract for Laravel Backend */}
          <section className="rounded-3xl border border-blueprint bg-white p-5 shadow-sm">
            <div className="flex items-center justify-between gap-2">
              <div>
                <p className="font-mono text-[10px] font-semibold uppercase tracking-[0.16em] text-forest">
                  KONTRAK API ANORGANIK (LARAVEL)
                </p>
                <p className="mt-0.5 text-xs text-ink-muted">
                  Data tersimpan di tabel <code className="font-mono">inorganic_records</code>.
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowApiPanel((v) => !v)}
                aria-expanded={showApiPanel}
                className="flex min-h-[40px] cursor-pointer items-center gap-1.5 rounded-xl bg-forest-deep px-3 py-1.5 font-mono text-[11px] font-medium text-white transition-colors hover:bg-forest"
              >
                <Code2 className="h-3.5 w-3.5" />
                <span>{showApiPanel ? 'Tutup' : 'Lihat JSON'}</span>
              </button>
            </div>

            {showApiPanel && (
              <div className="mt-4 rounded-2xl border border-blueprint bg-[#18221D] p-4 text-slate-100">
                <div className="flex flex-wrap items-center justify-between gap-2 border-b border-white/10 pb-2.5">
                  <div className="flex gap-1.5">
                    <button
                      type="button"
                      onClick={() => setApiTab('create')}
                      className={`min-h-[30px] cursor-pointer rounded-lg px-2.5 py-1 font-mono text-[10px] font-semibold ${
                        apiTab === 'create'
                          ? 'bg-forest text-white'
                          : 'bg-white/10 text-slate-300 hover:bg-white/20'
                      }`}
                    >
                      POST /api/inorganic
                    </button>
                    <button
                      type="button"
                      onClick={() => setApiTab('list')}
                      className={`min-h-[30px] cursor-pointer rounded-lg px-2.5 py-1 font-mono text-[10px] font-semibold ${
                        apiTab === 'list'
                          ? 'bg-forest text-white'
                          : 'bg-white/10 text-slate-300 hover:bg-white/20'
                      }`}
                    >
                      GET /api/inorganic
                    </button>
                  </div>

                  <button
                    type="button"
                    onClick={handleCopyApi}
                    className="flex min-h-[30px] cursor-pointer items-center gap-1 rounded-lg border border-white/20 bg-white/10 px-2.5 py-1 font-mono text-[10px] text-white hover:bg-white/20"
                  >
                    {copiedApi ? (
                      <Check className="h-3.5 w-3.5 text-forest-leaf" />
                    ) : (
                      <Copy className="h-3.5 w-3.5" />
                    )}
                    <span>{copiedApi ? 'Tersalin' : 'Salin'}</span>
                  </button>
                </div>

                <p className="mt-2 font-mono text-[10px] text-forest-sage">
                  {apiTab === 'create'
                    ? 'Auth: Bearer Sanctum Token (Role: admin / petugas)'
                    : 'Publik (Read-Only): Daftar catatan, contoh balasan'}
                </p>
                <pre className="mt-2 overflow-x-auto font-mono text-xs leading-relaxed text-emerald-100">
                  {apiPayloadText}
                </pre>
              </div>
            )}
          </section>

          {isAdmin && !API_ENABLED && (
            <section className="rounded-3xl border border-forest/20 bg-ivory/95 p-5">
              <div className="flex items-center gap-2">
                <ShieldCheck className="h-4 w-4 text-forest" />
                <h2 className="font-mono text-xs font-semibold uppercase tracking-[0.16em] text-forest-dark">
                  KONTROL ADMIN ANORGANIK
                </h2>
              </div>
              <p className="mt-1.5 text-xs leading-relaxed text-ink-muted">
                Data anorganik tersimpan otomatis di browser selama mode demo. Gunakan tombol di
                bawah untuk mengembalikan ke data contoh 6 bulan.
              </p>
              <button
                type="button"
                onClick={() => {
                  resetInorganicDemo();
                  setFeedback({
                    title: 'Data demo anorganik dikembalikan ke awal',
                    detail: 'Riwayat 6 bulan contoh kembali dimuat.',
                  });
                }}
                className="mt-3 flex min-h-[40px] cursor-pointer items-center gap-1.5 rounded-xl border border-blueprint bg-white px-3 py-1.5 font-mono text-[11px] font-medium text-ink transition-colors hover:border-forest"
              >
                <RotateCcw className="h-3.5 w-3.5" />
                <span>Reset Data Demo Anorganik</span>
              </button>
            </section>
          )}
        </div>
      </div>
    </div>
  );
};
