# Komposter Pintar KKN — Ringkasan Proyek & Kontrak Data IoT

## 1. Ringkasan Sistem
Aplikasi web monitoring IoT untuk **bak komposter organik permanen 6 bilik aerobik** dengan tampilan 3D *Digital Twin* bergaya **SketchUp / Arsitektural** (`Three.js` + `@react-three/fiber`) dan desain antarmuka bergaya *Blueprint Editorial* berpalet hijau organik (`#3F6B3A`, `#A8C97A`, `#DDECC8`, `#F8FAF7`, `#E6F0F8`).

## 2. Arsitektur 3 Halaman
- **`/` (Selesai — Fase 1 & 2):** Halaman Utama *3D Scroll-to-Zoom* 1 Bilik (5 tahap gerakan kamera: Maquette → Buka Tutup Engsel Belakang → Zoom + Kaca Buram X-Ray → 5 Pin Komponen IoT → CTA) dilengkapi pemilih Bilik #1–#6 dan panel uji reaksi aktuator 3D.
- **`/unit` (Rencana — Fase 3):** *Digital Twin* 6 bilik berderet utuh sesuai kondisi lapangan dengan kontrol orbit 360° dan klik bilik untuk buka tutup & inspeksi.
- **`/dashboard` (Rencana — Fase 4):** Dashboard operasional harian dengan grafik *time-series* suhu inti vs suhu ruang, pelacak fase kompos, manajemen *batch* panen, serta pengaturan batas ambang (*threshold*).

## 3. Kontrak Payload JSON (Simulator ↔ ESP32)
Saat hardware ESP32 selesai dirakit, arahkan mikrokontroler untuk mengirim payload JSON berikut ke broker MQTT atau REST endpoint (interval 2–5 detik per bilik):

```json
{
  "bay_id": 2,
  "batch_name": "Batch #04 — Limbah Pasar Organik",
  "batch_day": 11,
  "compost_temp": 54.8,
  "ambient_temp": 30.1,
  "moisture": 51.4,
  "gas_ppm": 165,
  "fan_on": true,
  "pump_on": false,
  "auto_mode": true,
  "lid_open": false,
  "online": true,
  "timestamp": "2026-12-01T00:15:00.000Z"
}
```

## 4. Menjalankan Proyek Secara Lokal
```bash
npm install
npm run dev
```
Lalu buka `http://127.0.0.1:5173` di browser.
