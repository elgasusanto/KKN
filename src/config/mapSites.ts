/**
 * Titik lokasi pengelolaan sampah di Kelurahan Gempolsari untuk halaman Peta.
 *
 * Koordinat dari survei lapangan Tim KKN (format DMS asli disimpan di `dms`).
 * - organik:   Tempat Penampungan (12 bilik komposter) — data dipantau sistem.
 * - kelurahan: Kantor Kelurahan — penanda lokasi saja, tanpa data sampah.
 * - residu:    TPS Residu — penanda lokasi saja, belum dipantau sistem.
 */

export type MapSiteKind = 'organik' | 'kelurahan' | 'residu';

export interface MapSite {
  id: MapSiteKind;
  name: string;
  shortLabel: string;
  description: string;
  /** Koordinat desimal [lat, lng]. */
  position: [number, number];
  /** Koordinat asli dalam format derajat-menit-detik. */
  dms: string;
  /** Apakah lokasi ini punya data pemantauan di sistem. */
  monitored: boolean;
}

/** Ubah derajat-menit-detik ke desimal. Selatan/Barat bernilai negatif. */
export function dmsToDecimal(
  degrees: number,
  minutes: number,
  seconds: number,
  hemisphere: 'N' | 'S' | 'E' | 'W'
): number {
  const value = degrees + minutes / 60 + seconds / 3600;
  return hemisphere === 'S' || hemisphere === 'W' ? -value : value;
}

export const MAP_SITES: MapSite[] = [
  {
    id: 'organik',
    name: 'Tempat Penampungan Organik',
    shortLabel: 'Organik',
    description: '12 bilik komposter (Blok A #1–#6 & Blok B #7–#12) untuk mengolah sampah organik warga.',
    position: [dmsToDecimal(6, 56, 14.2, 'S'), dmsToDecimal(107, 33, 14.3, 'E')],
    dms: `6°56'14.2"S 107°33'14.3"E`,
    monitored: true
  },
  {
    id: 'kelurahan',
    name: 'Kantor Kelurahan Gempolsari',
    shortLabel: 'Kelurahan',
    description: 'Kantor pelayanan kelurahan. Penanda lokasi, tidak ada data sampah di titik ini.',
    position: [dmsToDecimal(6, 55, 44.9, 'S'), dmsToDecimal(107, 33, 33.3, 'E')],
    dms: `6°55'44.9"S 107°33'33.3"E`,
    monitored: false
  },
  {
    id: 'residu',
    name: 'TPS Residu',
    shortLabel: 'Residu',
    description: 'Tempat pembuangan sampah residu. Lokasi ini belum dipantau oleh sistem.',
    position: [dmsToDecimal(6, 55, 50.9, 'S'), dmsToDecimal(107, 32, 54.1, 'E')],
    dms: `6°55'50.9"S 107°32'54.1"E`,
    monitored: false
  }
];

/** Batas peta yang mencakup semua titik (dipakai untuk fitBounds). */
export const MAP_SITES_BOUNDS: [[number, number], [number, number]] = [
  [
    Math.min(...MAP_SITES.map((s) => s.position[0])),
    Math.min(...MAP_SITES.map((s) => s.position[1]))
  ],
  [
    Math.max(...MAP_SITES.map((s) => s.position[0])),
    Math.max(...MAP_SITES.map((s) => s.position[1]))
  ]
];
