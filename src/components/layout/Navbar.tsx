import React, { useState } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { ArrowRight, Box, Cuboid, LayoutDashboard, Menu, Pause, Play, X } from 'lucide-react';
import { useTelemetry } from '../../services/telemetryContext';

const NAV_ITEMS = [
  { to: '/', label: 'Beranda 3D', icon: Cuboid },
  { to: '/unit', label: '6 Bilik 3D', icon: Box },
  { to: '/dashboard', label: 'Dashboard 2D', icon: LayoutDashboard }
];

export const Navbar: React.FC = () => {
  const location = useLocation();
  const { isRunning, toggleRunning } = useTelemetry();
  const [menuOpen, setMenuOpen] = useState(false);

  const isOnDashboard = location.pathname === '/dashboard';

  return (
    <header className="pointer-events-none fixed inset-x-0 top-3 z-50 px-3 sm:px-6 lg:px-10">
      <div className="pointer-events-auto relative mx-auto flex h-14 max-w-[1380px] items-center justify-between rounded-2xl border border-white/80 bg-white/74 px-3.5 shadow-[0_10px_34px_rgba(24,34,29,0.08)] ring-1 ring-forest/10 backdrop-blur-xl transition-all duration-300 sm:h-16 sm:px-5">
        {/* Specular top glass highlight */}
        <span
          aria-hidden="true"
          className="pointer-events-none absolute inset-x-6 top-0 h-px bg-gradient-to-r from-transparent via-white to-transparent"
        />

        {/* Brand Identity */}
        <Link
          to="/"
          className="group flex items-center gap-2.5 rounded-lg px-1.5 py-1 focus-visible:outline-forest"
          aria-label="Beranda Komposter Pintar"
        >
          <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-forest text-white shadow-sm transition-transform duration-200 group-hover:scale-105">
            <span className="font-serif text-base font-bold tracking-tight">KP</span>
          </span>
          <div className="leading-tight">
            <span className="block font-serif text-base font-semibold tracking-tight text-ink transition-colors group-hover:text-forest sm:text-lg">
              Komposter<span className="italic font-normal text-forest">Pintar</span>
            </span>
            <span className="hidden font-mono text-[10px] uppercase tracking-[0.18em] text-ink-muted sm:block">
              MONITORING ORGANIK KKN
            </span>
          </div>
        </Link>

        {/* Center Segmented Glass Navigation Pills */}
        <nav
          aria-label="Navigasi utama"
          className="hidden items-center gap-1 rounded-xl border border-forest/10 bg-forest-mist/55 p-1 backdrop-blur-md md:flex"
        >
          {NAV_ITEMS.map((item) => {
            const active = location.pathname === item.to;
            const Icon = item.icon;
            return (
              <Link
                key={item.to}
                to={item.to}
                className={`flex min-h-[38px] items-center gap-2 rounded-lg px-3.5 py-1.5 font-sans text-xs font-medium transition-all duration-200 ${
                  active
                    ? 'bg-forest text-white shadow-sm'
                    : 'text-ink-muted hover:bg-white/80 hover:text-ink'
                }`}
              >
                <Icon className="h-3.5 w-3.5" />
                <span>{item.label}</span>
              </Link>
            );
          })}
        </nav>

        {/* Right Controls: Transparent Simulation Toggle + Contextual Primary CTA */}
        <div className="hidden items-center gap-2.5 md:flex">
          <button
            type="button"
            onClick={toggleRunning}
            className="flex min-h-[38px] cursor-pointer items-center gap-2 rounded-xl border border-forest/15 bg-white/75 px-3 py-1.5 font-mono text-[11px] font-medium tracking-wider text-ink-muted shadow-sm backdrop-blur-md transition-all duration-200 hover:border-forest/40 hover:bg-white hover:text-ink"
            aria-label={isRunning ? 'Jeda simulator IoT' : 'Jalankan simulator IoT'}
            title={
              isRunning
                ? 'Mode Simulasi berjalan — klik untuk menjeda'
                : 'Mode Simulasi dijeda — klik untuk melanjutkan'
            }
          >
            <span
              className={`h-2 w-2 rounded-full ${isRunning ? 'bg-forest-leaf' : 'bg-ink-subtle'}`}
            />
            <span>{isRunning ? 'SIMULASI' : 'DIJEDA'}</span>
            {isRunning ? <Pause className="h-3 w-3" /> : <Play className="h-3 w-3" />}
          </button>

          <Link
            to={isOnDashboard ? '/' : '/dashboard'}
            className="group flex min-h-[38px] items-center gap-1.5 rounded-xl bg-forest-deep px-3.5 py-1.5 font-mono text-[11px] font-medium tracking-[0.12em] text-white shadow-sm transition-all duration-200 hover:-translate-y-0.5 hover:bg-forest active:translate-y-0"
          >
            <span>{isOnDashboard ? 'LIHAT 3D' : 'MONITORING'}</span>
            <ArrowRight className="h-3.5 w-3.5 transition-transform duration-200 group-hover:translate-x-0.5" />
          </Link>
        </div>

        {/* Mobile Glass Menu Trigger (44x44px touch target) */}
        <button
          type="button"
          onClick={() => setMenuOpen((v) => !v)}
          aria-expanded={menuOpen}
          aria-label={menuOpen ? 'Tutup menu navigasi' : 'Buka menu navigasi'}
          className="flex h-11 w-11 cursor-pointer items-center justify-center rounded-xl border border-forest/15 bg-white/80 text-ink shadow-sm transition-colors hover:bg-white md:hidden"
        >
          {menuOpen ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
        </button>
      </div>

      {/* Floating Frosted Glass Mobile Drawer */}
      {menuOpen && (
        <div className="pointer-events-auto mx-auto mt-2 max-w-[1380px] rounded-2xl border border-white/80 bg-white/88 p-3 shadow-[0_14px_38px_rgba(24,34,29,0.12)] ring-1 ring-forest/10 backdrop-blur-xl md:hidden">
          <div className="flex flex-col gap-1.5">
            {NAV_ITEMS.map((item) => {
              const active = location.pathname === item.to;
              const Icon = item.icon;
              return (
                <Link
                  key={item.to}
                  to={item.to}
                  onClick={() => setMenuOpen(false)}
                  className={`flex min-h-[44px] items-center justify-between rounded-xl px-3.5 text-sm font-medium transition-colors ${
                    active
                      ? 'bg-forest text-white shadow-sm'
                      : 'text-ink-muted hover:bg-forest-mist/70 hover:text-ink'
                  }`}
                >
                  <span className="flex items-center gap-2.5">
                    <Icon className="h-4 w-4" />
                    {item.label}
                  </span>
                  <ArrowRight className="h-4 w-4" />
                </Link>
              );
            })}

            <button
              type="button"
              onClick={toggleRunning}
              className="mt-1.5 flex min-h-[44px] cursor-pointer items-center justify-between rounded-xl border border-forest/15 bg-ivory/90 px-3.5 font-mono text-xs text-ink"
            >
              <span className="flex items-center gap-2">
                <span
                  className={`h-2 w-2 rounded-full ${isRunning ? 'bg-forest-leaf' : 'bg-ink-subtle'}`}
                />
                {isRunning ? 'Mode Simulasi: Aktif' : 'Mode Simulasi: Dijeda'}
              </span>
              {isRunning ? (
                <Pause className="h-4 w-4 text-forest" />
              ) : (
                <Play className="h-4 w-4 text-forest" />
              )}
            </button>
          </div>
        </div>
      )}
    </header>
  );
};
