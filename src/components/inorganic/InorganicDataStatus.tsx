import React from 'react';
import { AlertTriangle, RotateCcw } from 'lucide-react';
import { useInorganic } from '../../services/inorganicContext';

/** Status pemuatan data anorganik dari server. Tidak tampil bila data sudah siap. */
export const InorganicDataStatus: React.FC = () => {
  const { loadState, loadError, refresh } = useInorganic();

  if (loadState === 'loading') {
    return (
      <p
        role="status"
        className="rounded-2xl border border-blueprint bg-white px-4 py-3 text-sm text-ink-muted"
      >
        Memuat data anorganik dari server...
      </p>
    );
  }

  if (loadState === 'error') {
    return (
      <div
        role="alert"
        className="flex flex-col justify-between gap-3 rounded-2xl border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-900 sm:flex-row sm:items-center"
      >
        <span className="flex items-start gap-2.5">
          <AlertTriangle className="mt-0.5 h-4 w-4 shrink-0 text-red-700" />
          <span>Data anorganik belum bisa dimuat. {loadError}</span>
        </span>
        <button
          type="button"
          onClick={() => void refresh()}
          className="inline-flex min-h-[38px] shrink-0 cursor-pointer items-center justify-center gap-1.5 rounded-xl border border-red-300 bg-white px-3.5 py-1.5 font-mono text-[11px] font-medium text-red-900 transition-colors hover:bg-red-100"
        >
          <RotateCcw className="h-3.5 w-3.5" />
          <span>Coba lagi</span>
        </button>
      </div>
    );
  }

  return null;
};
