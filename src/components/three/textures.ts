import * as THREE from 'three';

export interface ArchitecturalTextureSet {
  concreteMap: THREE.CanvasTexture;
  concreteBump: THREE.CanvasTexture;
  plinthMap: THREE.CanvasTexture;
  hebelMap: THREE.CanvasTexture;
  hebelBump: THREE.CanvasTexture;
  greenSteelMap: THREE.CanvasTexture;
  greenSteelBump: THREE.CanvasTexture;
  compostMap: THREE.CanvasTexture;
  compostBump: THREE.CanvasTexture;
  walkwayMap: THREE.CanvasTexture;
}

function seededNoise(x: number, y: number, seed = 1): number {
  const n = Math.sin(x * 127.1 + y * 311.7 + seed * 74.7) * 43758.5453123;
  return n - Math.floor(n);
}

function configureTexture(
  canvas: HTMLCanvasElement,
  isColor: boolean,
  repeatX = 1,
  repeatY = 1
): THREE.CanvasTexture {
  const tex = new THREE.CanvasTexture(canvas);
  tex.wrapS = THREE.RepeatWrapping;
  tex.wrapT = THREE.RepeatWrapping;
  tex.repeat.set(repeatX, repeatY);
  tex.anisotropy = 4;
  if (isColor) {
    tex.colorSpace = THREE.SRGBColorSpace;
  }
  tex.needsUpdate = true;
  return tex;
}

function makeConcreteTextures(): { map: THREE.CanvasTexture; bump: THREE.CanvasTexture } {
  const size = 256;
  const colorCanvas = document.createElement('canvas');
  colorCanvas.width = size;
  colorCanvas.height = size;
  const ctx = colorCanvas.getContext('2d')!;

  const bumpCanvas = document.createElement('canvas');
  bumpCanvas.width = size;
  bumpCanvas.height = size;
  const bctx = bumpCanvas.getContext('2d')!;

  // Base architectural warm gray-beige concrete
  ctx.fillStyle = '#c6bfb2';
  ctx.fillRect(0, 0, size, size);
  bctx.fillStyle = '#808080';
  bctx.fillRect(0, 0, size, size);

  // Fine mineral aggregate & plaster grain
  for (let y = 0; y < size; y += 2) {
    for (let x = 0; x < size; x += 2) {
      const n = seededNoise(x, y, 3);
      const n2 = seededNoise(x * 0.25, y * 0.25, 11);
      const delta = (n - 0.5) * 18 + (n2 - 0.5) * 12;
      const r = Math.min(255, Math.max(0, Math.round(198 + delta)));
      const g = Math.min(255, Math.max(0, Math.round(191 + delta)));
      const b = Math.min(255, Math.max(0, Math.round(178 + delta)));
      ctx.fillStyle = `rgb(${r},${g},${b})`;
      ctx.fillRect(x, y, 2, 2);

      const bv = Math.min(255, Math.max(0, Math.round(128 + delta * 2.2)));
      bctx.fillStyle = `rgb(${bv},${bv},${bv})`;
      bctx.fillRect(x, y, 2, 2);
    }
  }

  // Subtle horizontal concrete formwork bands (very refined architectural feel)
  ctx.strokeStyle = 'rgba(92, 85, 74, 0.12)';
  ctx.lineWidth = 1;
  for (let y = 32; y < size; y += 64) {
    ctx.beginPath();
    ctx.moveTo(0, y);
    ctx.lineTo(size, y);
    ctx.stroke();
  }

  // Very subtle organic patina near the base edge
  const mossGrad = ctx.createLinearGradient(0, size * 0.72, 0, size);
  mossGrad.addColorStop(0, 'rgba(90, 118, 72, 0)');
  mossGrad.addColorStop(1, 'rgba(90, 118, 72, 0.14)');
  ctx.fillStyle = mossGrad;
  ctx.fillRect(0, size * 0.72, size, size * 0.28);

  return {
    map: configureTexture(colorCanvas, true, 1, 1),
    bump: configureTexture(bumpCanvas, false, 1, 1)
  };
}

function makePlinthTexture(): THREE.CanvasTexture {
  const size = 256;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;

  ctx.fillStyle = '#dde6de';
  ctx.fillRect(0, 0, size, size);

  for (let y = 0; y < size; y += 3) {
    for (let x = 0; x < size; x += 3) {
      const d = (seededNoise(x, y, 19) - 0.5) * 10;
      const r = Math.round(221 + d);
      const g = Math.round(230 + d);
      const b = Math.round(222 + d);
      ctx.fillStyle = `rgb(${r},${g},${b})`;
      ctx.fillRect(x, y, 3, 3);
    }
  }

  return configureTexture(canvas, true, 1, 1);
}

function makeHebelTextures(): { map: THREE.CanvasTexture; bump: THREE.CanvasTexture } {
  const size = 256;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;

  const bCanvas = document.createElement('canvas');
  bCanvas.width = size;
  bCanvas.height = size;
  const bctx = bCanvas.getContext('2d')!;

  ctx.fillStyle = '#eef2f5';
  ctx.fillRect(0, 0, size, size);
  bctx.fillStyle = '#909090';
  bctx.fillRect(0, 0, size, size);

  const rows = 8;
  const rowH = size / rows;
  for (let r = 0; r < rows; r++) {
    const y = r * rowH;
    const offset = (r % 2) * 64;
    for (let x = -64; x < size + 64; x += 128) {
      const shade = Math.round((seededNoise(x, r, 7) - 0.5) * 8);
      ctx.fillStyle = `rgb(${238 + shade},${242 + shade},${245 + shade})`;
      ctx.fillRect(x + offset + 2, y + 2, 124, rowH - 3);
    }
    // Clean architectural mortar line
    ctx.fillStyle = '#cbd5df';
    ctx.fillRect(0, y, size, 2);
    bctx.fillStyle = '#404040';
    bctx.fillRect(0, y, size, 2);
    for (let x = offset; x < size; x += 128) {
      ctx.fillRect(x, y, 2, rowH);
      bctx.fillRect(x, y, 2, rowH);
    }
  }

  return {
    map: configureTexture(canvas, true, 1.4, 1.1),
    bump: configureTexture(bCanvas, false, 1.4, 1.1)
  };
}

function makeGreenSteelTextures(): { map: THREE.CanvasTexture; bump: THREE.CanvasTexture } {
  const size = 256;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;

  const bCanvas = document.createElement('canvas');
  bCanvas.width = size;
  bCanvas.height = size;
  const bctx = bCanvas.getContext('2d')!;

  // Matte architectural leaf-green powder-coated steel
  ctx.fillStyle = '#56b658';
  ctx.fillRect(0, 0, size, size);
  bctx.fillStyle = '#808080';
  bctx.fillRect(0, 0, size, size);

  for (let y = 0; y < size; y += 2) {
    for (let x = 0; x < size; x += 2) {
      const d = (seededNoise(x, y, 29) - 0.5) * 9;
      ctx.fillStyle = `rgb(${Math.round(86 + d)},${Math.round(182 + d)},${Math.round(88 + d)})`;
      ctx.fillRect(x, y, 2, 2);

      const bv = Math.round(128 + d * 1.4);
      bctx.fillStyle = `rgb(${bv},${bv},${bv})`;
      bctx.fillRect(x, y, 2, 2);
    }
  }

  // Soft sheet-metal edge highlight bevel
  ctx.strokeStyle = 'rgba(255, 255, 255, 0.16)';
  ctx.lineWidth = 4;
  ctx.strokeRect(4, 4, size - 8, size - 8);

  return {
    map: configureTexture(canvas, true, 1, 1),
    bump: configureTexture(bCanvas, false, 1, 1)
  };
}

function makeCompostTextures(): { map: THREE.CanvasTexture; bump: THREE.CanvasTexture } {
  const size = 256;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;

  const bCanvas = document.createElement('canvas');
  bCanvas.width = size;
  bCanvas.height = size;
  const bctx = bCanvas.getContext('2d')!;

  ctx.fillStyle = '#63462c';
  ctx.fillRect(0, 0, size, size);
  bctx.fillStyle = '#707070';
  bctx.fillRect(0, 0, size, size);

  // Rich organic humus & chopped foliage flecks
  for (let i = 0; i < 1600; i++) {
    const x = seededNoise(i, 1, 41) * size;
    const y = seededNoise(1, i, 43) * size;
    const r = 1.5 + seededNoise(i, i, 47) * 4;
    const pick = seededNoise(i, 3, 53);

    if (pick < 0.35) ctx.fillStyle = '#47301d';
    else if (pick < 0.72) ctx.fillStyle = '#7b5838';
    else if (pick < 0.88) ctx.fillStyle = '#997546';
    else ctx.fillStyle = '#5e7334'; // subtle organic leaf fragments

    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fill();

    const bv = Math.round(70 + pick * 150);
    bctx.fillStyle = `rgb(${bv},${bv},${bv})`;
    bctx.beginPath();
    bctx.arc(x, y, r, 0, Math.PI * 2);
    bctx.fill();
  }

  return {
    map: configureTexture(canvas, true, 1.5, 1.5),
    bump: configureTexture(bCanvas, false, 1.5, 1.5)
  };
}

function makeWalkwayTexture(): THREE.CanvasTexture {
  const size = 256;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;

  ctx.fillStyle = '#e5dccb';
  ctx.fillRect(0, 0, size, size);

  for (let y = 0; y < size; y += 3) {
    for (let x = 0; x < size; x += 3) {
      const d = (seededNoise(x, y, 61) - 0.5) * 11;
      ctx.fillStyle = `rgb(${Math.round(229 + d)},${Math.round(220 + d)},${Math.round(203 + d)})`;
      ctx.fillRect(x, y, 3, 3);
    }
  }

  // Crisp subtle paver seam lines
  ctx.strokeStyle = 'rgba(120, 110, 96, 0.22)';
  ctx.lineWidth = 2;
  for (let x = 64; x < size; x += 64) {
    ctx.beginPath();
    ctx.moveTo(x, 0);
    ctx.lineTo(x, size);
    ctx.stroke();
  }

  return configureTexture(canvas, true, 2, 1);
}

let cachedSet: ArchitecturalTextureSet | null = null;

export function getArchitecturalTextures(): ArchitecturalTextureSet {
  if (cachedSet) return cachedSet;
  const concrete = makeConcreteTextures();
  const hebel = makeHebelTextures();
  const greenSteel = makeGreenSteelTextures();
  const compost = makeCompostTextures();

  cachedSet = {
    concreteMap: concrete.map,
    concreteBump: concrete.bump,
    plinthMap: makePlinthTexture(),
    hebelMap: hebel.map,
    hebelBump: hebel.bump,
    greenSteelMap: greenSteel.map,
    greenSteelBump: greenSteel.bump,
    compostMap: compost.map,
    compostBump: compost.bump,
    walkwayMap: makeWalkwayTexture()
  };
  return cachedSet;
}
