import React, { useMemo, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import L from 'leaflet';
import { MapContainer, Marker, Popup, TileLayer } from 'react-leaflet';
import 'leaflet/dist/leaflet.css';
import { ArrowRight, Building2, Crosshair, Leaf, MapPin, Trash2 } from 'lucide-react';
import { MAP_SITES, MAP_SITES_BOUNDS, type MapSite, type MapSiteKind } from '../config/mapSites';
import { useTelemetry } from '../services/telemetryContext';
import type { CapacityStatus, OrganicDeviceTelemetry } from '../types/telemetry';

const STATUS_COLOR: Record<CapacityStatus, string> = {
  tersedia: '#3F9E45',
  hampir_penuh: '#D99A1E',
  penuh: '#C2410C',
  kosong: '#7B8C84'
};

const STATUS_LABEL: Record<CapacityStatus, string> = {
  tersedia: 'Tersedia',
  hampir_penuh: 'Hampir Penuh',
  penuh: 'Penuh',
  kosong: 'Kosong'
};

const SITE_COLOR: Record<MapSiteKind, string> = {
  organik: '#3F6B3A',
  kelurahan: '#2F5D8A',
  residu: '#6B5B4B'
};

const SITE_ICON: Record<MapSiteKind, React.ElementType> = {
  organik: Leaf,
  kelurahan: Building2,
  residu: Trash2
};

const STATUS_RANK: CapacityStatus[] = ['kosong', 'tersedia', 'hampir_penuh', 'penuh'];

interface OrganikSummary {
  total: number;
  averagePercent: number;
  counts: Record<CapacityStatus, number>;
  worst: CapacityStatus | null;
}

function summarize(bays: OrganicDeviceTelemetry[]): OrganikSummary {
  const counts: Record<CapacityStatus, number> = { tersedia: 0, hampir_penuh: 0, penuh: 0, kosong: 0 };
  let worst: CapacityStatus | null = null;
  for (const bay of bays) {
    counts[bay.capacity_status] += 1;
    if (worst === null || STATUS_RANK.indexOf(bay.capacity_status) > STATUS_RANK.indexOf(worst)) {
      worst = bay.capacity_status;
    }
  }
  const averagePercent = bays.length
    ? bays.reduce((sum, b) => sum + b.capacity_percent, 0) / bays.length
    : 0;
  return { total: bays.length, averagePercent, counts, worst };
}

/** Pin bulat berwarna dengan label, dibuat sebagai DivIcon (HTML biasa, tanpa gambar). */
function createSiteIcon(site: MapSite, statusColor: string | null, active: boolean): L.DivIcon {
  const color = SITE_COLOR[site.id];
  const ring = active ? '0 0 0 4px rgba(24,34,29,0.25),' : '';
  const statusDot = statusColor
    ? `<span style="position:absolute;top:-3px;right:-3px;width:12px;height:12px;border-radius:9999px;background:${statusColor};border:2px solid #fff"></span>`
    : '';
  return L.divIcon({
    className: '',
    iconSize: [120, 52],
    iconAnchor: [60, 26],
    popupAnchor: [0, -22],
    html: `
      <div style="display:flex;flex-direction:column;align-items:center;gap:3px;font-family:Inter,system-ui,sans-serif">
        <span style="position:relative;display:block;width:22px;height:22px;border-radius:9999px;background:${color};border:3px solid #fff;box-shadow:${ring}0 2px 6px rgba(0,0,0,0.3)">${statusDot}</span>
        <span style="padding:1px 7px;border-radius:6px;background:rgba(255,255,255,0.92);color:#18221D;font-size:11px;font-weight:600;white-space:nowrap;box-shadow:0 1px 3px rgba(0,0,0,0.15)">${site.shortLabel}</span>
      </div>`
  });
}

const formatPercent = (value: number) => `${Math.round(value)}%`;

export const PetaPage: React.FC = () => {
  const { penampunganBays, lastUpdated } = useTelemetry();
  const summary = useMemo(() => summarize(penampunganBays), [penampunganBays]);
  const [activeId, setActiveId] = useState<MapSiteKind | null>(null);
  const mapRef = useRef<L.Map | null>(null);
  const markerRefs = useRef<Partial<Record<MapSiteKind, L.Marker>>>({});

  const focusSite = (site: MapSite) => {
    setActiveId(site.id);
    mapRef.current?.flyTo(site.position, 17, { duration: 0.6 });
    // Buka popup setelah animasi peta selesai.
    window.setTimeout(() => markerRefs.current[site.id]?.openPopup(), 650);
  };

  const showAll = () => {
    setActiveId(null);
    mapRef.current?.closePopup();
    mapRef.current?.flyToBounds(MAP_SITES_BOUNDS, { padding: [60, 60], duration: 0.6 });
  };

  const statusColorFor = (site: MapSite) =>
    site.id === 'organik' && summary.worst ? STATUS_COLOR[summary.worst] : null;

  return (
    <main className="min-h-screen bg-[#F2F6F2] pb-16 pt-24 text-ink sm:pt-28">
      <div className="mx-auto max-w-[1380px] space-y-6 px-4 sm:px-6 lg:px-10">
        <section className="rounded-3xl border border-forest/15 bg-gradient-to-br from-[#E2ECE2] via-[#EBF2EB] to-[#DCE8DF] p-5 shadow-[0_12px_36px_rgba(24,34,29,0.06)] sm:p-7 lg:p-8">
          <span className="inline-flex items-center gap-1.5 rounded-full border border-white/80 bg-white/80 px-3 py-1 font-mono text-[10px] font-semibold uppercase tracking-[0.16em] text-forest-dark">
            <MapPin className="h-3.5 w-3.5 text-forest" />
            Peta Lokasi
          </span>
          <h1 className="mt-3 font-serif text-3xl font-semibold tracking-tight text-ink sm:text-4xl">
            Lokasi Pengelolaan Sampah Gempolsari
          </h1>
          <p className="mt-1.5 max-w-2xl text-sm leading-relaxed text-ink-muted">
            Tempat penampungan sampah organik, kantor kelurahan, dan TPS residu. Pilih titik di peta atau di daftar
            untuk melihat keterangannya.
          </p>
        </section>

        <div className="grid grid-cols-1 gap-6 lg:grid-cols-12">
          <section
            aria-label="Peta lokasi"
            className="relative isolate h-[440px] overflow-hidden rounded-3xl border border-forest/15 bg-white shadow-sm sm:h-[540px] lg:col-span-8"
          >
            <MapContainer
              ref={mapRef}
              bounds={MAP_SITES_BOUNDS}
              boundsOptions={{ padding: [60, 60] }}
              scrollWheelZoom
              className="h-full w-full"
            >
              <TileLayer
                attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
                url="https://tile.openstreetmap.org/{z}/{x}/{y}.png"
                maxZoom={19}
              />
              {MAP_SITES.map((site) => (
                <Marker
                  key={site.id}
                  position={site.position}
                  title={site.name}
                  icon={createSiteIcon(site, statusColorFor(site), activeId === site.id)}
                  ref={(marker) => {
                    if (marker) markerRefs.current[site.id] = marker;
                  }}
                  eventHandlers={{ click: () => setActiveId(site.id) }}
                >
                  <Popup>
                    <SitePopup site={site} summary={summary} />
                  </Popup>
                </Marker>
              ))}
            </MapContainer>

            <button
              type="button"
              onClick={showAll}
              className="absolute right-3 top-3 z-[500] inline-flex min-h-[36px] cursor-pointer items-center gap-1.5 rounded-xl border border-forest/15 bg-white/95 px-3 py-1.5 text-xs font-semibold text-ink shadow-sm hover:bg-forest-mist"
            >
              <Crosshair className="h-3.5 w-3.5 text-forest" />
              Tampilkan semua
            </button>
          </section>

          <aside className="space-y-3 lg:col-span-4" aria-label="Daftar lokasi">
            {MAP_SITES.map((site) => {
              const Icon = SITE_ICON[site.id];
              const active = activeId === site.id;
              return (
                <button
                  key={site.id}
                  type="button"
                  onClick={() => focusSite(site)}
                  aria-pressed={active}
                  className={`w-full cursor-pointer rounded-2xl border bg-white p-4 text-left shadow-sm transition-colors ${
                    active ? 'border-forest ring-2 ring-forest/20' : 'border-forest/10 hover:border-forest/40'
                  }`}
                >
                  <div className="flex items-start gap-3">
                    <span
                      className="mt-0.5 flex h-9 w-9 shrink-0 items-center justify-center rounded-xl text-white"
                      style={{ background: SITE_COLOR[site.id] }}
                    >
                      <Icon className="h-[18px] w-[18px]" aria-hidden="true" />
                    </span>
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <h2 className="font-semibold text-ink">{site.name}</h2>
                        {site.monitored ? (
                          <span className="rounded-full bg-forest-mist px-2 py-0.5 font-mono text-[10px] font-semibold text-forest-dark">
                            Dipantau
                          </span>
                        ) : (
                          <span className="rounded-full bg-[#EEF0EE] px-2 py-0.5 font-mono text-[10px] font-semibold text-ink-muted">
                            Penanda lokasi
                          </span>
                        )}
                      </div>
                      <p className="mt-1 text-sm leading-relaxed text-ink-muted">{site.description}</p>
                      {site.id === 'organik' && summary.total > 0 && (
                        <p className="mt-2 text-sm text-ink">
                          Rata-rata kapasitas{' '}
                          <strong className="font-semibold">{formatPercent(summary.averagePercent)}</strong>
                          {summary.counts.penuh > 0 && (
                            <>
                              {' · '}
                              <strong className="font-semibold" style={{ color: STATUS_COLOR.penuh }}>
                                {summary.counts.penuh} bilik penuh
                              </strong>
                            </>
                          )}
                        </p>
                      )}
                      <p className="mt-2 font-mono text-[11px] text-ink-subtle">{site.dms}</p>
                    </div>
                  </div>
                </button>
              );
            })}
            <p className="px-1 font-mono text-[11px] text-ink-subtle">
              Data organik diperbarui {lastUpdated.toLocaleTimeString('id-ID')}. Titik lingkungan warga belum
              dipetakan.
            </p>
          </aside>
        </div>
      </div>
    </main>
  );
};

const SitePopup: React.FC<{ site: MapSite; summary: OrganikSummary }> = ({ site, summary }) => {
  const mapsUrl = `https://www.google.com/maps/search/?api=1&query=${site.position[0]},${site.position[1]}`;
  return (
    <div className="min-w-[220px] max-w-[260px] font-sans text-ink">
      <p className="text-sm font-semibold">{site.name}</p>
      <p className="mt-1 text-xs leading-relaxed text-ink-muted">{site.description}</p>

      {site.id === 'organik' && summary.total > 0 && (
        <div className="mt-2 space-y-1 rounded-lg bg-forest-mist/70 p-2 text-xs">
          <p>
            {summary.total} bilik · rata-rata <strong>{formatPercent(summary.averagePercent)}</strong>
          </p>
          <p className="flex flex-wrap gap-x-2 gap-y-0.5">
            {(['tersedia', 'hampir_penuh', 'penuh', 'kosong'] as CapacityStatus[])
              .filter((s) => summary.counts[s] > 0)
              .map((s) => (
                <span key={s} className="inline-flex items-center gap-1">
                  <span className="inline-block h-2 w-2 rounded-full" style={{ background: STATUS_COLOR[s] }} />
                  {STATUS_LABEL[s]} {summary.counts[s]}
                </span>
              ))}
          </p>
        </div>
      )}

      {!site.monitored && (
        <p className="mt-2 rounded-lg bg-[#EEF0EE] p-2 text-xs text-ink-muted">Tidak ada data pemantauan di titik ini.</p>
      )}

      <div className="mt-2 flex flex-wrap items-center gap-3 text-xs">
        {site.id === 'organik' && (
          <Link to="/dashboard" className="inline-flex items-center gap-1 font-semibold text-forest hover:underline">
            Lihat 12 bilik <ArrowRight className="h-3 w-3" />
          </Link>
        )}
        <a href={mapsUrl} target="_blank" rel="noopener noreferrer" className="font-semibold text-forest hover:underline">
          Buka di Google Maps
        </a>
      </div>
    </div>
  );
};

export default PetaPage;
