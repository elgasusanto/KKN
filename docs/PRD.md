# Product Requirements Document (PRD)
## Sistem Monitoring IoT Sampah Organik & Komposter 6 Bilik (Proyek KKN)

| Atribut | Keterangan |
| :--- | :--- |
| **Nama Produk** | **Komposter Pintar** — Modul Monitoring Sampah Organik |
| **Versi Dokumen** | `v1.0` (Disepakati 1 Desember 2026) |
| **Konteks Organisasi** | Proyek besar KKN (>30 orang, lintas kelompok: Elektro/IoT, Organik, Anorganik, Admin/Web) |
| **Ruang Lingkup Pemilik** | Job **`1.02`** (Kebutuhan Data IoT), **`2.03`** (Database MySQL), **`4.02`** (Dashboard Monitoring Organik) |
| **Arsitektur Halaman** | **Pilihan B (3 Halaman):** `/` (3D Scroll 1 Bilik), `/unit` (3D 6 Bilik), `/dashboard` (Murni 2D Ringan) |
| **Target Pengguna** | Masyarakat umum (pemantauan mudah dipahami) & Tim Pengelola KKN |

---

## 1. Latar Belakang & Tujuan

Di lokasi KKN terdapat **Tempat Penampungan** berupa bak komposter permanen bersekat **6 bilik berderet** yang seluruhnya digunakan untuk mengolah sampah organik warga menjadi kompos, serta titik pengumpulan di **Lingkungan Warga**.

### Tujuan Utama
1. Menyediakan **kontrak data IoT standar (`1.02`)** yang jelas untuk disepakati bersama tim Elektro (hardware ESP32/ESP8266).
2. Menyediakan **penyimpanan database MySQL (`2.03`)** yang mencatat berat dan ketinggian sampah organik secara terpisah menurut perangkat dan sumber lokasi.
3. Menyediakan **antarmuka web publik (`4.02`)** agar masyarakat dapat memantau kondisi sampah organik (berat, tingkat kapasitas/ketinggian, status, dan waktu pembaruan terakhir) dengan tampilan visual 3D yang edukatif namun tetap ringan diakses di ponsel.

### Batasan Ruang Lingkup (*Out of Scope*)
* Modul pemantauan **sampah anorganik** dikerjakan oleh kelompok lain (sistem organik harus mudah digabung ke ekosistem database/repo yang sama).
* Perakitan perangkat keras mikrokontroler dan sensor dikerjakan oleh **tim Elektro**. Selama perangkat keras belum selesai, web berjalan penuh menggunakan **IoT Data Simulator** dengan struktur JSON identik perangkat keras.

---

## 2. Pemetaan Job Desk Resmi & Kriteria Selesai (*Acceptance Criteria*)

| Kode | Kategori & Nama Job | Deskripsi Tugas | Kriteria Selesai (*Acceptance Criteria*) |
| :--- | :--- | :--- | :--- |
| **`1.02`** | **Analisis Kebutuhan & Perencanaan Sistem** — Identifikasi kebutuhan data IoT | Mencatat format data dari kelompok hardware, ID perangkat, satuan, lokasi, dan frekuensi pengiriman. | Tersedia dokumen spesifikasi JSON, daftar ID perangkat (`Lingkungan Warga` & `Tempat Penampungan`), definisi satuan berat & ketinggian, serta kesepakatan protokol (`HTTP POST`) bersama tim Elektro. |
| **`2.03`** | **Pengembangan Database** — Pembuatan tabel monitoring organik | Menyimpan data berat dan ketinggian dari lingkungan warga serta tempat penampungan di MySQL. | Tabel `organic_devices` dan `organic_monitoring_logs` terbentuk di MySQL (siap Laravel Migration), dapat menyimpan log sensor secara akurat, dan memisahkan data berdasarkan perangkat serta kategori lokasi. |
| **`4.02`** | **Pengembangan Dashboard Monitoring** — Tampilan monitoring organik | Menampilkan berat dan ketinggian dari titik lingkungan warga dan tempat penampungan serta waktu pembaruan. | Halaman monitoring organik (`/dashboard`) menampilkan berat (`kg`), ketinggian (`cm` dan `%` kapasitas), status bahasa masyarakat, dan waktu pembaruan terakhir dengan pemisahan/filter sumber yang jelas, responsif di HP & desktop. |

---

## 3. Pengguna & Kebutuhan Informasi

### A. Masyarakat Umum (Pengguna Utama)
* Ingin melihat secara cepat: **berapa berat sampah saat ini (`kg`)**, **seberapa penuh wadah/bilik (`%` kapasitas)**, dan **kapan data terakhir diperbarui**.
* Membutuhkan bahasa status yang ramah awam, bukan istilah teknis mikrokontroler:
  * **`Tersedia`** (kapasitas `< 65%`)
  * **`Hampir Penuh`** (kapasitas `65% – 89%`)
  * **`Penuh`** (kapasitas `≥ 90%`)
  * **`Kosong / Persiapan`** (bilik sedang dibuka / belum diisi, misal Bilik #6)

### B. Tim Pengelola KKN & Tim Elektro
* Membutuhkan **Mode Simulasi** sebelum alat jadi untuk demonstrasi dan uji tampilan.
* Membutuhkan endpoint API yang jelas dan mudah diuji (Postman / `HTTPClient` ESP32) serta skema MySQL yang tidak perlu dibongkar apabila tim Elektro menambahkan sensor kompos tambahan di kemudian hari.

---

## 4. Arsitektur 3 Halaman (Pilihan B)

### 1. Halaman Utama (`/`) — *3D Scroll Showcase (1 Bilik)*
* **Tujuan:** Mengenalkan cara kerja bak komposter organik dan letak perangkat IoT secara visual melalui animasi *scroll*.
* **Gaya Visual:** *Blueprint Editorial* (Referensi #4: latar putih ber-grid tipis, *crosshair* `+`, panel *corner-bracket*, `SCROLL TO ZOOM IN`) dipadukan palet hijau organik (Referensi #2: `#3F6B3A`, `#58B95A`, `#A8C97A`, `#F8FAF7`, `#E6F0F8`).
* **Model 3D (Three.js Gaya SketchUp / Arsitektural):**
  * 1 bilik komposter berproporsi nyata (`120 × 105 × 95 cm`): **dinding depan 1 bidang monolitik utuh berlubang 20 ventilasi** (`ExtrudeGeometry` + `Shape.holes`), alas beton monolitik + lubang panen bawah, bibir atas tanpa sambungan, garis tepi `<Edges>`, tutup besi hijau berengsel belakang + pintu inspeksi tengah + rangka tulangan bawah, alas maquette putih, dan potongan dinding Hebel belakang.
  * **Tinggi tumpukan organik di dalam 3D bergerak dinamis** mengikuti persentase `height_cm` bilik yang dipilih!
  * **5 Tahap Koreografi Scroll (`0% → 100%`):**
    1. `0%–20%` — Maquette Arsitektural + garis dimensi + hero panel (Berat, Kapasitas %, Waktu Pembaruan, pemilih Bilik `#1–#6`).
    2. `20%–45%` — Tutup besi hijau terbuka `0° → 92°` pada engsel belakang.
    3. `45%–70%` — Kamera *zoom* masuk + dinding depan bertransisi ke **Kaca Buram Arsitektural (X-Ray)**.
    4. `70%–90%` — Pin interaktif komponen IoT (Box ESP32, Sensor Ketinggian/Ultrasonik, Sensor Berat/Load Cell, + sensor kompos opsional jika ada) dengan data *live*.
    5. `90%–100%` — Sudut showcase akhir + tombol navigasi ke **6 Bilik 3D (`/unit`)** dan **Dashboard 2D (`/dashboard`)**.

### 2. Halaman Instalasi Penampungan (`/unit`) — *Digital Twin 6 Bilik 3D*
* **Tujuan:** Menampilkan kondisi lapangan asli (**6 bilik berderet utuh** di Tempat Penampungan) dengan menggunakan ulang 1 komponen geometri bilik.
* **Fitur Utama:**
  * Kontrol `OrbitControls` bebas namun terbatas sudutnya (tidak menembus lantai).
  * Penanda status warna di atas tiap tutup bilik (`Tersedia`, `Hampir Penuh`, `Penuh`, `Kosong`).
  * **Interaksi Klik Bilik:** Kamera meluncur halus (*fly-to*) ke bilik terpilih, tutupnya terbuka, dan muncul panel *Light Frosted Glass* berisi **Berat (`kg`)**, **Ketinggian (`cm` / `%`)**, **Status**, **Waktu Pembaruan**, dan tombol menuju Dashboard.

### 3. Halaman Dashboard Monitoring Organik (`/dashboard` — Job `4.02`) — *Murni 2D Super Ringan*
* **Tujuan:** Pemantauan harian cepat untuk masyarakat di HP maupun laptop **tanpa memuat WebGL/3D sama sekali**.
* **Gaya Visual:** Kartu putih solid ber kontras tinggi (≥ 4,5:1) terinspirasi palet & kerapian Referensi #1 (*Intelligent Eco System*) + **Gauge Kapasitas (`%`)** & navigasi ramah HP dari Referensi #3 (*SolarSync*).
* **Komponen Wajib:**
  * **Tab / Filter Sumber Data:** `Semua Sumber` · `Tempat Penampungan (6 Bilik)` · `Lingkungan Warga`.
  * **Kartu Ringkasan (KPI):** Total Berat Terkumpul (`kg`), Rata-Rata Kapasitas (`%`), Perangkat Aktif (`Online`), dan Waktu Pembaruan Terakhir.
  * **Kartu / Grid Monitoring Per Titik:** Menampilkan nama lokasi/bilik, badge sumber (`Penampungan` / `Warga`), **Berat (`kg`)**, **Ketinggian (`cm`)** + **Gauge/Bar Kapasitas (`%`)**, status masyarakat (`Tersedia / Hampir Penuh / Penuh`), dan stempel waktu (*"Diperbarui 5 detik lalu"*).
  * **Grafik Tren 2D:** Grafik perbandingan berat & tingkat isi per titik / riwayat harian (ringan, memakai SVG/Recharts).
  * **Indikator & Kontrol Simulasi:** Label jelas **`MODE SIMULASI`** (dapat dijeda atau diuji skenarionya) yang otomatis berganti menjadi **`LIVE ESP32`** saat terhubung ke API Laravel.

---

## 5. Kontrak Data IoT & Spesifikasi API (`1.02` — Acuan Tim Elektro)

### Konvensi ID Perangkat (`device_code`)
* **Tempat Penampungan (6 Bilik):** `TMP-BILIK-01` s.d. `TMP-BILIK-06`
* **Lingkungan Warga:** `WRG-TITIK-01`, `WRG-TITIK-02`, dst. (menyesuaikan jumlah titik RT/RW dari tim KKN)

### Aturan Parameter & Satuan
| Field JSON | Tipe | Satuan | Wajib? | Keterangan Kesepakatan Tim Elektro |
| :--- | :--- | :--- | :---: | :--- |
| `device_code` | `string` | — | **Wajib** | ID unik perangkat (misal `TMP-BILIK-02` atau `WRG-TITIK-01`). |
| `weight_kg` | `number` | `kg` | **Wajib** | Berat sampah organik (2 angka desimal; jika sensor kirim gram, konversi di ESP32 atau sepakati `weight_g`). |
| `height_cm` | `number` | `cm` | **Wajib** | **Tinggi tumpukan sampah dari dasar wadah.** *(Catatan wajib ke Elektro: jika ultrasonik mengukur jarak kosong `d` dari tutup atas, hitung `height_cm = max_height_cm - d` agar kapasitas tidak terbalik.)* |
| `recorded_at` | `string` | ISO-8601 | Opsional | Waktu pembacaan alat; jika tidak dikirim ESP32 (tanpa RTC/NTP), server otomatis mengisi waktu penerimaan (`now()`). |
| `extra_data` | `object` | Variatif | Opsional | Menampung sensor tambahan bila Elektro memasangnya nanti (misal `temp_c`, `moisture_pct`, `gas_ppm`, `fan_on`, `pump_on`). |

### Protokol & Endpoint REST API (Laravel)
* **Protokol:** **HTTP REST API (JSON)** — dipilih agar ringan di `HTTPClient` ESP32, tanpa server broker MQTT terpisah, dan mudah diuji via Postman.
* **Frekuensi Pengiriman Disarankan:** Setiap `10 – 60 detik` (hemat daya & kuota internet lokasi penampungan).
* **Keamanan Minimum:** Header `X-API-Key: <token-perangkat>`.

#### 1. Kirim Data dari ESP32 (`POST /api/iot/organic`)
```json
{
  "device_code": "TMP-BILIK-02",
  "weight_kg": 42.5,
  "height_cm": 58.0,
  "extra_data": {
    "temp_c": 54.2,
    "moisture_pct": 52.0
  }
}
```

#### 2. Ambil Data Terbaru untuk Web (`GET /api/organic/latest`)
Mengembalikan daftar seluruh perangkat (`lingkungan_warga` & `tempat_penampungan`) beserta bacaan terakhir (`weight_kg`, `height_cm`, `capacity_percent`, `status`, `recorded_at`, `extra_data`).

---

## 6. Rancangan Database MySQL (`2.03` — Siap Laravel Migration)

Database menggunakan **2 tabel relasional** agar data selalu dibedakan berdasarkan perangkat dan sumber lokasi, serta fleksibel menghadapi penambahan sensor:

### Tabel 1: `organic_devices` (Master Perangkat & Lokasi)
| Kolom | Tipe MySQL | Keterangan |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED PK AUTO_INCREMENT` | Primary key |
| `device_code` | `VARCHAR(32) UNIQUE NOT NULL` | Contoh: `TMP-BILIK-01`, `WRG-TITIK-01` |
| `name` | `VARCHAR(100) NOT NULL` | Contoh: `Bilik Komposter #1`, `Titik Warga RT 02` |
| `source_type` | `ENUM('lingkungan_warga','tempat_penampungan')` | Pembeda utama sumber data |
| `bay_number` | `TINYINT UNSIGNED NULL` | Nomor bilik `1–6` (khusus `tempat_penampungan`) |
| `location_detail` | `VARCHAR(255) NULL` | Keterangan alamat/blok penempatan |
| `max_height_cm` | `DECIMAL(6,2) NOT NULL DEFAULT 80.00` | Tinggi maksimal efektif wadah (untuk hitung `% kapasitas`) |
| `max_weight_kg` | `DECIMAL(8,2) NOT NULL DEFAULT 100.00` | Batas kapasitas berat acuan |
| `is_active` | `BOOLEAN NOT NULL DEFAULT TRUE` | Status aktif perangkat |
| `created_at` / `updated_at` | `TIMESTAMP` | Standar Laravel |

### Tabel 2: `organic_monitoring_logs` (Riwayat Pembacaan Sensor)
| Kolom | Tipe MySQL | Keterangan |
| :--- | :--- | :--- |
| `id` | `BIGINT UNSIGNED PK AUTO_INCREMENT` | Primary key |
| `device_id` | `BIGINT UNSIGNED FK -> organic_devices.id` | Relasi ke master perangkat (`ON DELETE CASCADE`) |
| `weight_kg` | `DECIMAL(8,2) NOT NULL` | Berat sampah organik (`kg`) |
| `height_cm` | `DECIMAL(6,2) NOT NULL` | Tinggi tumpukan sampah organik (`cm`) |
| `capacity_percent` | `DECIMAL(5,2) NOT NULL` | Persentase terisi (`0.00 – 100.00`) |
| `extra_data` | `JSON NULL` | Sensor opsional tambahan dari tim Elektro |
| `recorded_at` | `TIMESTAMP NOT NULL` | Waktu pembaruan data |
| `created_at` | `TIMESTAMP` | Waktu simpan server |

* **Indeks Wajib:** `INDEX idx_device_recorded (device_id, recorded_at DESC)` agar query data terbaru & grafik harian tetap super cepat.

---

## 7. Standar Teknis, Desain & Performa (*Non-Functional Requirements*)

1. **Arsitektur Tech Stack & Kesiapan Integrasi Laravel:**
   * **Frontend:** React 18 + Vite 6 + TypeScript + Tailwind CSS + Three.js (`@react-three/fiber`, `@react-three/drei`) + React Router v7 + Lucide Icons.
   * **Backend & DB Integrasi Tim:** Laravel + MySQL + REST API. Seluruh komponen React/Three.js dirancang modular agar bisa langsung dimuat lewat **Laravel Vite / Inertia.js** atau mengonsumsi API Laravel tanpa ubah kode 3D.
2. **Panduan Gaya Visual (*Design System*):**
   * **Palet Warna:** Latar `#F8FAF7`, permukaan lembut `#F7F9EE` / `#FFFFFF`, aksen utama hijau organik `#3F6B3A`, hijau tutup `#58B95A`, sage `#A8C97A`, langit studio 3D `#E6F0F8`. **Tanpa warna ungu/violet.**
   * **Glassmorphism Terkontrol (*Hybrid Architectural Glass*):** Hanya dipakai tipis (`bg-white/75 backdrop-blur-md`) pada navbar dan HUD yang melayang di atas kanvas 3D; seluruh kartu data di `/dashboard` tetap putih solid demi kontras ≥ 4,5:1.
   * **Tipografi:** `Playfair Display` (judul editorial), `Inter` (teks UI & masyarakat), `JetBrains Mono` (`tabular-nums` untuk angka sensor & waktu pembaruan).
3. **Performa & Aksesibilitas:**
   * Hanya **1 WebGLRenderer aktif per halaman** pada `/` dan `/unit`; **0 WebGL** pada `/dashboard` (`React.lazy` code-splitting agar `/dashboard` tidak memuat bundle Three.js).
   * Target sentuh tombol minimal `44×44px` di mobile, mendukung `prefers-reduced-motion`, dan responsif di lebar `390px`, `768px`, `1024px`, `1440px`.

---

## 8. Status Progres & Tahapan Pengerjaan Berikutnya

| Tahap | Pekerjaan | Status |
| :--- | :--- | :--- |
| **Tahap 1** | Setup Vite + React + Three.js + Skill UI/UX + Model 3D SketchUp 1 Bilik Monolitik + Halaman Utama (`/`) + Navbar Glassmorphism | **Selesai** |
| **Tahap 2** | **Penyelarasan Data Resmi (`1.02`/`4.02`):** Simulator & Halaman Utama (`/`) diselaraskan ke **Berat (`kg`), Ketinggian (`cm`/`%`), Waktu Pembaruan, & sumber `Lingkungan Warga` vs `Tempat Penampungan`** + animasi tinggi tumpukan 3D dinamis + tata letak 3 zona mobile | **Selesai** |
| **Tahap 3** | **Halaman 6 Bilik 3D (`/unit`):** Digital Twin 6 bilik berderet + klik bilik + panel *light frosted glass* | Berikutnya |
| **Tahap 4** | **Halaman Dashboard 2D (`/dashboard` — Job `4.02`):** Murni 2D tanpa WebGL (ilustrasi isometrik Style #1 + Gauge Style #3), pemisah sumber Penampungan vs Warga, grafik SVG, unduh CSV, & format JSON Elektro (`1.02`) | **Selesai** |
| **Tahap 5** | **Paket Integrasi Tim (`1.02` & `2.03`):** Dokumen kesepakatan tim Elektro + Migration/Seeder/API Controller Laravel + MySQL | Belum |
