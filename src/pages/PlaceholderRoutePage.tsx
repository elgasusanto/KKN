import React from 'react';
import { Link } from 'react-router-dom';
import { ArrowLeft, Box } from 'lucide-react';
import { useTelemetry } from '../services/telemetryContext';
import { CAPACITY_STATUS_LABELS } from '../types/telemetry';

export const UnitsPlaceholderPage: React.FC = () => {
  const { penampunganBays } = useTelemetry();

  return (
    <main className="architectural-canvas min-h-screen pb-16 pt-28">
      <div className="mx-auto max-w-[1380px] px-4 sm:px-6 lg:px-10">
        <Link
          to="/"
          className="inline-flex min-h-[40px] items-center gap-2 font-mono text-xs tracking-[0.14em] text-ink-muted transition-colors hover:text-forest"
        >
          <ArrowLeft className="h-3.5 w-3.5" />
          <span>KEMBALI KE BERANDA 3D</span>
        </Link>

        <div className="bracket-box mt-5 max-w-3xl rounded-2xl bg-white/90 p-6 shadow-sm backdrop-blur-md sm:p-8">
          <div className="bracket-inner">
            <div className="flex items-center gap-2.5 text-forest">
              <Box className="h-5 w-5" />
              <span className="font-mono text-xs uppercase tracking-[0.18em]">
                TAHAP 3 — DIGITAL TWIN 6 BILIK PENAMPUNGAN
              </span>
            </div>

            <h1 className="mt-3 font-serif text-3xl font-semibold text-ink sm:text-4xl">
              Halaman 6 Bilik 3D siap dibangun berikutnya.
            </h1>

            <p className="mt-3 text-sm leading-relaxed text-ink-muted">
              Halaman ini akan menampilkan 6 bilik komposter berderet bergaya SketchUp dengan
              kontrol orbit 360° dan animasi buka tutup saat tiap bilik diklik. Sementara itu, data
              lengkap sudah dapat dipantau di halaman{' '}
              <Link to="/dashboard" className="font-medium text-forest underline">
                Dashboard 2D
              </Link>
              .
            </p>

            <div className="mt-6 grid grid-cols-2 gap-3 sm:grid-cols-3">
              {penampunganBays.map((b) => (
                <div
                  key={b.device_code}
                  className="rounded-xl border border-blueprint bg-canvas/80 p-3 font-mono text-xs"
                >
                  <div className="flex items-center justify-between font-semibold text-ink">
                    <span>BILIK #{b.bay_number}</span>
                    <span className="text-[10px] text-forest">
                      {CAPACITY_STATUS_LABELS[b.capacity_status]}
                    </span>
                  </div>
                  <p className="mt-2 tabular-nums text-ink">
                    {b.weight_kg.toFixed(1)} kg · {b.height_cm.toFixed(0)} cm ({b.capacity_percent.toFixed(0)}%)
                  </p>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </main>
  );
};
