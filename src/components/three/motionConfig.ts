export interface MotionKeyframe {
  t: number;
  cam: [number, number, number];
  look: [number, number, number];
  lidDeg: number;
  frontOpacity: number;
  pinsOpacity: number;
  dimsOpacity: number;
}

export interface ScrollStageMeta {
  index: number;
  code: string;
  label: string;
  scrollTarget: number;
  range: [number, number];
  title: string;
  summary: string;
}

/**
 * Low-FOV (30 deg) architectural SketchUp camera choreography.
 * Distances are tuned for crisp isometric-feel architectural framing without wide-angle distortion.
 */
export const MOTION_KEYFRAMES: MotionKeyframe[] = [
  {
    t: 0.0,
    cam: [2.75, 2.28, 3.35],
    look: [0.0, 0.48, -0.02],
    lidDeg: 0,
    frontOpacity: 1.0,
    pinsOpacity: 0.0,
    dimsOpacity: 1.0
  },
  {
    t: 0.2,
    cam: [2.05, 2.38, 3.18],
    look: [0.0, 0.52, -0.02],
    lidDeg: 10,
    frontOpacity: 1.0,
    pinsOpacity: 0.0,
    dimsOpacity: 0.0
  },
  {
    t: 0.45,
    cam: [1.35, 3.05, 2.75],
    look: [0.0, 0.64, -0.06],
    lidDeg: 92,
    frontOpacity: 0.96,
    pinsOpacity: 0.0,
    dimsOpacity: 0.0
  },
  {
    t: 0.7,
    cam: [0.95, 1.72, 2.48],
    look: [0.0, 0.52, -0.04],
    lidDeg: 95,
    frontOpacity: 0.16,
    pinsOpacity: 0.35,
    dimsOpacity: 0.0
  },
  {
    t: 0.9,
    cam: [-0.6, 1.56, 2.44],
    look: [0.0, 0.5, -0.04],
    lidDeg: 95,
    frontOpacity: 0.15,
    pinsOpacity: 1.0,
    dimsOpacity: 0.0
  },
  {
    t: 1.0,
    cam: [-1.52, 2.08, 3.02],
    look: [0.0, 0.54, -0.02],
    lidDeg: 92,
    frontOpacity: 0.22,
    pinsOpacity: 1.0,
    dimsOpacity: 0.0
  }
];

export const SCROLL_STAGES: ScrollStageMeta[] = [
  {
    index: 0,
    code: '01',
    label: 'Maquette',
    scrollTarget: 0.0,
    range: [0.0, 0.2],
    title: 'Komposter Permanen 6 Bilik',
    summary:
      'Struktur dinding roster berlubang 20 ventilasi, tutup besi hijau berengsel belakang, dan lubang panen bawah untuk pengomposan aerobik.'
  },
  {
    index: 1,
    code: '02',
    label: 'Buka Tutup',
    scrollTarget: 0.38,
    range: [0.2, 0.45],
    title: 'Akses Atas & Rangka Besi',
    summary:
      'Tutup besi hijau terbuka 92° pada poros engsel belakang untuk pengisian bahan organik, lengkap dengan pintu inspeksi cepat di tengah.'
  },
  {
    index: 2,
    code: '03',
    label: 'Kaca X-Ray',
    scrollTarget: 0.65,
    range: [0.45, 0.7],
    title: 'Potongan 3 Lapisan Kompos',
    summary:
      'Tampilan kaca buram arsitektural menyingkap lapisan humus matang, inti fermentasi termofilik, hingga bahan organik baru beserta jalur conduit IoT.'
  },
  {
    index: 3,
    code: '04',
    label: 'Pin IoT',
    scrollTarget: 0.86,
    range: [0.7, 0.9],
    title: '5 Sensor & Aktuator Aktif',
    summary:
      'Box ESP32 IP65 membaca suhu inti DS18B20, kelembapan media, dan gas MQ-135 lalu menggerakkan kipas aerasi serta nozzle EM4 secara otomatis.'
  },
  {
    index: 4,
    code: '05',
    label: 'Lanjut',
    scrollTarget: 1.0,
    range: [0.9, 1.01],
    title: 'Siap Terhubung ke ESP32',
    summary:
      'Saat ini berjalan di Mode Simulasi dengan format JSON identik perangkat keras. Jelajahi kondisi asli 6 bilik atau buka Dashboard harian.'
  }
];

function lerp(a: number, b: number, t: number): number {
  return a + (b - a) * t;
}

function smoothstep(t: number): number {
  const c = Math.max(0, Math.min(1, t));
  return c * c * (3 - 2 * c);
}

export interface SampledMotion {
  cam: [number, number, number];
  look: [number, number, number];
  lidRad: number;
  lidDeg: number;
  frontOpacity: number;
  pinsOpacity: number;
  dimsOpacity: number;
  stageIndex: number;
}

export function sampleMotion(progress: number, xrayEnabled = true): SampledMotion {
  const p = Math.max(0, Math.min(1, progress));
  let a = MOTION_KEYFRAMES[0];
  let b = MOTION_KEYFRAMES[MOTION_KEYFRAMES.length - 1];

  for (let i = 0; i < MOTION_KEYFRAMES.length - 1; i++) {
    if (p >= MOTION_KEYFRAMES[i].t && p <= MOTION_KEYFRAMES[i + 1].t) {
      a = MOTION_KEYFRAMES[i];
      b = MOTION_KEYFRAMES[i + 1];
      break;
    }
  }

  const span = Math.max(0.0001, b.t - a.t);
  const local = smoothstep((p - a.t) / span);
  const lidDeg = lerp(a.lidDeg, b.lidDeg, local);
  const frontOpacity = xrayEnabled ? lerp(a.frontOpacity, b.frontOpacity, local) : 1.0;

  let stageIndex = 0;
  for (let i = 0; i < SCROLL_STAGES.length; i++) {
    const [min, max] = SCROLL_STAGES[i].range;
    if (p >= min && p <= max) {
      stageIndex = i;
      break;
    }
  }

  return {
    cam: [
      lerp(a.cam[0], b.cam[0], local),
      lerp(a.cam[1], b.cam[1], local),
      lerp(a.cam[2], b.cam[2], local)
    ],
    look: [
      lerp(a.look[0], b.look[0], local),
      lerp(a.look[1], b.look[1], local),
      lerp(a.look[2], b.look[2], local)
    ],
    lidRad: (lidDeg * Math.PI) / 180,
    lidDeg,
    frontOpacity,
    pinsOpacity: lerp(a.pinsOpacity, b.pinsOpacity, local),
    dimsOpacity: lerp(a.dimsOpacity, b.dimsOpacity, local),
    stageIndex
  };
}
