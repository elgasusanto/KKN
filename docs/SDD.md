# Software Design Document (SDD)
## Sistem Monitoring IoT Sampah Organik & Komposter 6 Bilik (Proyek KKN)

| Atribut | Keterangan |
| :--- | :--- |
| **Nama Sistem** | **Komposter Pintar** — Modul Monitoring Sampah Organik |
| **Versi Dokumen** | `v1.0` (2 Desember 2026) |
| **Dokumen Acuan** | [PRD.md](./PRD.md) · [RENCANA_TEKNIS_3D.md](./RENCANA_TEKNIS_3D.md) |
| **Cakupan WBS** | `1.02` (Kontrak Data IoT) · `2.03` (Database MySQL) · `4.02` (Dashboard Monitoring) |
| **Arsitektur Target** | Frontend React + Vite + Three.js (SPA / Inertia) ↔ Backend Laravel REST API ↔ MySQL |

---

## 1. Tujuan Dokumen

Dokumen *Software Design Document* (SDD) ini menerjemahkan kebutuhan produk pada [PRD.md](./PRD.md) menjadi rancangan teknis detail meliputi **arsitektur sistem**, **struktur modul frontend & 3D WebGL**, **skema database MySQL**, **spesifikasi REST API untuk tim Elektro**, serta **standar keamanan dan performa**. Dokumen ini menjadi acuan teknis bersama bagi tim KKN (>30 orang: Elektro, Organik, Anorganik, Admin) maupun asisten AI dalam pengembangan lanjutan.

---

## 2. Arsitektur Sistem Tingkat Tinggi (*High-Level Architecture*)

Sistem dirancang terpisah secara bersih (*decoupled*) menjadi 3 lapisan agar pengembangan frontend/3D tetap dapat berjalan menggunakan simulator sementara tim Elektro merakit perangkat keras ESP32.

```mermaid
flowchart LR
    subgraph Hardware["Perangkat IoT (Tim Elektro)"]
        E1["ESP32 Penampungan<br/>TMP-BILIK-01..06"]
        E2["ESP32 Lingkungan Warga<br/>WRG-TITIK-01..03"]
    end

    subgraph Backend["Backend & Database (Laravel + MySQL)"]
        API["REST API Laravel<br/>POST /api/iot/organic<br/>GET /api/organic/latest"]
        DB[("MySQL Database<br/>organic_devices<br/>organic_monitoring_logs")]
    end

    subgraph Frontend["Web Publik (React + Vite + Tailwind)"]
        CTX["TelemetryProvider<br/>(Simulator / API Adapter)"]
        P1["/ Beranda 3D<br/>Lazy Three.js (1 Bilik)"]
        P2["/unit Digital Twin<br/>Lazy Three.js (6 Bilik)"]
        P3["/dashboard Monitoring<br/>Murni 2D SVG (0 WebGL)"]
    end

    E1 -->|"HTTP POST JSON + X-API-Key"| API
    E2 -->|"HTTP POST JSON + X-API-Key"| API
    API --> DB
    DB --> API
    API -->|"HTTP GET Polling 5-10s"| CTX
    CTX --> P1
    CTX --> P2
    CTX --> P3
```

### Prinsip Pemisahan Lapisan Data (*Single Source of Telemetry*)
Seluruh halaman UI dan komponen 3D **tidak memanggil simulator maupun API secara langsung**, melainkan membaca state terpusat dari `TelemetryProvider` (`src/services/telemetryContext.tsx`). Saat backend Laravel sudah aktif, migrasi dari Mode Simulasi ke data asli cukup mengganti sumber pembaruan di satu file tersebut tanpa mengubah komponen UI maupun 3D.

---

## 3. Desain Arsitektur Frontend & Struktur Modul

### 3.1 Struktur Direktori Aktual (`d:/VsCode/KKN`)
```text
d:/VsCode/KKN/
├── docs/
│   ├── PRD.md                             # Kebutuhan produk & kriteria selesai
│   ├── SDD.md                             # Dokumen desain teknis (file ini)
│   ├── RENCANA_TEKNIS_3D.md               # Spesifikasi koreografi kamera 3D
│   └── PROJECT_BRIEF.md                   # Ringkasan cepat proyek
├── public/
│   └── images/
│       └── komposter-isometric.jpg        # Aset banner 2D statis untuk /dashboard
└── src/
    ├── main.tsx                           # Entry point React DOM
    ├── App.tsx                            # Router & React.lazy code-splitting
    ├── index.css                          # Token warna, blueprint grid, corner brackets
    ├── types/
    │   └── telemetry.ts                   # Kontrak tipe TypeScript 1:1 dengan MySQL/API
    ├── services/
    │   ├── iotSimulator.ts                # Generator data 6 bilik + 3 titik warga & skenario
    │   └── telemetryContext.tsx           # React Context state global & kontrol simulasi
    ├── components/
    │   ├── layout/
    │   │   ├── Navbar.tsx                 # Floating Glassmorphism Navbar responsif
    │   │   └── BlueprintDecor.tsx         # Dekorasi SVG grid, lingkaran & crosshair (+)
    │   ├── three/
    │   │   ├── ComposterBayMesh.tsx       # Geometri 3D monolitik 1 bilik + aktuator reaktif
    │   │   ├── ScrollSceneCanvas.tsx      # Kanvas WebGL tunggal, cahaya studio & rig kamera
    │   │   ├── IoTHotspots.tsx            # 5 pin HTML 3D interaktif
    │   │   ├── motionConfig.ts            # Keyframe 5 tahap scroll & interpolasi smoothstep
    │   │   └── textures.ts                # Generator tekstur PBR prosedural (CanvasTexture)
    │   └── dashboard/
    │       ├── CapacityGauge.tsx          # Gauge kapasitas semi-lingkaran (SVG murni)
    │       └── DashboardCharts.tsx        # Bar perbandingan & grafik tren 7 hari (SVG)
    └── pages/
        ├── HomePage.tsx                   # / — 3D Scroll 1 Bilik (lazy-loaded)
        ├── PlaceholderRoutePage.tsx       # /unit — Stub menuju Tahap 3 (6 Bilik 3D)
        └── DashboardPage.tsx              # /dashboard — Monitoring 2D Job 4.02 (0 WebGL)
```

### 3.2 Strategi *Code-Splitting* & Isolasi Bundle
Pada `src/App.tsx` dan `vite.config.ts`, bundle dipisah melalui `React.lazy()` dan `manualChunks`:
* **`index` (~15,6 kB gzip):** Router, `Navbar`, `DashboardPage` (2D), dan `TelemetryProvider`.
* **`react-vendor` (~90,9 kB gzip):** `react`, `react-dom`, `react-router-dom`.
* **`three-vendor` (~198,9 kB gzip):** `three`, `@react-three/fiber`, `@react-three/drei` — **hanya diunduh ketika pengguna membuka `/` atau `/unit`**. Pengunjung yang langsung membuka `/dashboard` tidak memuat library 3D sama sekali.

### 3.3 Desain Antarmuka Data TypeScript (`src/types/telemetry.ts`)
Setiap perangkat direpresentasikan oleh interface `OrganicDeviceTelemetry`:
* **Identitas & Metadata:** `id`, `device_code`, `name`, `source_type` (`'tempat_penampungan' | 'lingkungan_warga'`), `bay_number`, `location_detail`, `max_height_cm`, `max_weight_kg`.
* **Pengukuran Wajib (`1.02` / `2.03` / `4.02`):** `weight_kg`, `height_cm`, `capacity_percent`, `capacity_status` (`'tersedia' | 'hampir_penuh' | 'penuh' | 'kosong'`), `recorded_at`.
* **Perluasan Fleksibel:** `extra_data` (suhu, kelembapan, gas, kipas, pompa — bersifat opsional jika tim Elektro menambahkan sensor kompos) dan `history` (7 titik terakhir untuk grafik tren).

---

## 4. Desain Subsistem 3D WebGL (`src/components/three/`)

### 4.1 Geometri Monolitik Gaya SketchUp (`ComposterBayMesh.tsx`)
Untuk menghilangkan sambungan kotak tumpang tindih (*stacked rectangle seams*), elemen struktural utama dibentuk dari 1 kurva 2D yang diekstrusi:
* **`FrontRosterWall`:** `THREE.Shape` berukuran `1,20 × 0,68 m` dengan **20 `THREE.Path` lubang persegi** (4 baris × 5 kolom) diekstrusi `0,085 m` via `THREE.ExtrudeGeometry` + `<Edges threshold={18} />`.
* **`BasePlinth`:** `THREE.Shape` profil U-terbalik mengelilingi lubang panen bawah (`0,38 × 0,15 m`), diekstrusi `1,07 m`.
* **`TopConcreteRim`:** `THREE.Shape` persegi luar dengan 1 lubang tengah, diekstrusi `0,08 m`.
* **`LidHingePivot`:** Grup poros diletakkan tepat pada engsel belakang `(0, 0.965, -0.50)`. Rotasi negatif sumbu-X (`rotation.x = -lidRad`) mengangkat sisi depan tutup besi hijau secara presisi hingga `92°–95°`, memperlihatkan rangka tulangan besi di sisi bawah.
* **Ketinggian Kompos Dinamis:** Grup `compostPileRef` dipatok di lantai bilik (`y = 0,20`) dengan `scale.y` yang diinterpolasi halus mengikuti `capacity_percent` (`0.12 + (capacity_percent / 100) * 1.38`).
* **Transisi Kaca Buram X-Ray:** Saat `frontOpacity < 0,45`, mesh beton solid memudar dan digantikan mesh `MeshPhysicalMaterial` semi-transparan (`#c3e3f7`, `opacity: 0.2`) dengan garis tepi biru-abu arsitektural.

### 4.2 Koreografi Kamera & Responsif (`ScrollSceneCanvas.tsx` & `motionConfig.ts`)
* Menggunakan **1 `WebGLRenderer`** (`dpr={[1, 2]}`, `fov: 30°`) dalam kontainer *sticky* `h-screen` di dalam trek scroll `440vh`.
* Posisi kamera diinterpolasi dengan `smoothstep` antar 6 *keyframe* (`0% → 100%`) lalu diredam via `THREE.MathUtils.lerp` di `useFrame` (otomatis mematikan *damping* saat `prefers-reduced-motion: reduce`).
* **Adaptasi Mobile Potret (`aspect < 0,72`):** Skala jarak kamera mundur `1,88×` dengan sedikit geseran `lookAt.y + 0,06`, label dimensi CAD disembunyikan (`isCompactViewport`), dan overlay `HomePage.tsx` berubah ke **tata letak 3 zona vertikal** (Header + strip telemetri di atas, 3D bersih di tengah, dock `#1–#6` + CTA di bawah).

### 4.3 Kompatibilitas Aset `.glb` Blender
Jika di masa depan dibuat file `.glb` (kompresi Draco, `< 3 MB`) di `public/models/`, cukup pertahankan hirarki nama node (`ComposterBayRoot`, `FrontRosterWall`, `LidHingePivot`, `CompostInterior`, `AerationFanPivot`) agar seluruh animasi *scroll* dan interaksi data tetap berfungsi tanpa ubah logika kamera.

---

## 5. Desain Subsistem Dashboard 2D (`DashboardPage.tsx` — Job `4.02`)

Dirancang khusus agar **ringan di perangkat mobile warga (0 WebGL)**:
1. **Banner Atas (Gaya Style #1):** Memakai 1 gambar isometrik statis (`public/images/komposter-isometric.jpg`) + 3 kartu *light frosted glass* (`Total Berat`, `Rata-Rata Kapasitas`, `Perangkat Aktif & Waktu Pembaruan` + tombol Jeda & Unduh CSV).
2. **Pemisah Sumber Data (`sourceFilter`):** Tab tegas `Semua Sumber` · `Tempat Penampungan (6)` · `Lingkungan Warga (3)`, ditambah filter status (`Tersedia`, `Hampir Penuh`, `Penuh`, `Kosong`) dan pencarian teks.
3. **Visualisasi 2D SVG Aksesibel:**
   * `CapacityGauge.tsx`: Busur 180° dengan 13 *tick* arsitektural, menampilkan `% kapasitas` dan `height_cm / max_height_cm`.
   * `DashboardCharts.tsx`: Grafik batang perbandingan (dengan garis ambang `65%` & `90%`) dan grafik tren 7 hari 2 seri yang dibedakan dengan **garis solid (`Berat kg`) vs garis putus-putus (`Kapasitas %`)** serta ringkasan nilai yang dapat difokus lewat *keyboard*.
4. **Ekspor Laporan CSV:** Fungsi sisi klien menghasilkan file `monitoring-organik-kkn-YYYY-MM-DD.csv` untuk dokumentasi KKN.

---

## 6. Desain Database MySQL (`2.03` — Siap Laravel Migration)

Seluruh tabel menggunakan prefix **`organic_`** agar aman berdampingan dengan tabel kelompok Anorganik dan Admin dalam satu database MySQL yang sama.

### 6.1 Entity Relationship Diagram (ERD)
```mermaid
erDiagram
    organic_devices ||--o{ organic_monitoring_logs : "memiliki banyak log"

    organic_devices {
        bigint id PK
        varchar device_code UK "TMP-BILIK-01..06 / WRG-TITIK-01.."
        varchar name
        enum source_type "lingkungan_warga | tempat_penampungan"
        tinyint bay_number "nullable, 1-6"
        varchar location_detail
        decimal max_height_cm
        decimal max_weight_kg
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }

    organic_monitoring_logs {
        bigint id PK
        bigint device_id FK
        decimal weight_kg
        decimal height_cm
        decimal capacity_percent
        json extra_data "nullable (temp/moisture/gas opsional)"
        timestamp recorded_at
        timestamp created_at
    }
```

### 6.2 DDL SQL Acuan (MySQL 8.0+)
```sql
CREATE TABLE organic_devices (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    device_code VARCHAR(32) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    source_type ENUM('lingkungan_warga', 'tempat_penampungan') NOT NULL,
    bay_number TINYINT UNSIGNED NULL,
    location_detail VARCHAR(255) NULL,
    max_height_cm DECIMAL(6,2) NOT NULL DEFAULT 80.00,
    max_weight_kg DECIMAL(8,2) NOT NULL DEFAULT 100.00,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_source_active (source_type, is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE organic_monitoring_logs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    device_id BIGINT UNSIGNED NOT NULL,
    weight_kg DECIMAL(8,2) NOT NULL,
    height_cm DECIMAL(6,2) NOT NULL,
    capacity_percent DECIMAL(5,2) NOT NULL,
    extra_data JSON NULL,
    recorded_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_organic_logs_device
        FOREIGN KEY (device_id) REFERENCES organic_devices(id)
        ON DELETE CASCADE,
    INDEX idx_device_recorded (device_id, recorded_at DESC)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

---

## 7. Desain REST API & Alur Komunikasi (`1.02` — Acuan Tim Elektro)

### 7.1 Sequence Diagram Pengiriman & Pemantauan Data
```mermaid
sequenceDiagram
    participant ESP as ESP32 (Tim Elektro)
    participant API as Laravel REST API
    participant DB as MySQL (2.03)
    participant WEB as Web Dashboard / 3D

    ESP->>API: POST /api/iot/organic (X-API-Key + JSON weight_kg, height_cm)
    API->>API: Validasi API Key, device_code, rentang angka
    API->>DB: Lookup organic_devices (ambil max_height_cm)
    API->>API: Hitung capacity_percent = clamp(height_cm / max_height_cm * 100)
    API->>DB: INSERT organic_monitoring_logs
    API-->>ESP: 201 Created { status: "ok", capacity_percent }

    loop Setiap 5-10 detik
        WEB->>API: GET /api/organic/latest
        API->>DB: Query pembacaan terakhir per device + tren 7 hari
        API-->>WEB: 200 OK { devices: [...] }
        WEB->>WEB: Update gauge, kartu, grafik & tinggi tumpukan 3D
    end
```

### 7.2 Kontrak Endpoint

#### A. `POST /api/iot/organic` *(Dipanggil oleh ESP32)*
* **Header Wajib:** `Content-Type: application/json`, `X-API-Key: <IOT_ORGANIC_API_KEY>`
* **Request Body:**
  ```json
  {
    "device_code": "TMP-BILIK-02",
    "weight_kg": 52.6,
    "height_cm": 57.6,
    "recorded_at": "2026-12-02T14:00:00Z",
    "extra_data": {
      "temp_c": 54.8,
      "moisture_pct": 51.4,
      "gas_ppm": 165
    }
  }
  ```
* **Aturan Validasi Backend:**
  * `device_code`: wajib ada dan terdaftar aktif di `organic_devices`.
  * `weight_kg`: numerik, `0 <= weight_kg <= 500`.
  * `height_cm`: numerik, `0 <= height_cm <= 250` *(tinggi tumpukan dari dasar wadah; bila ultrasonik mengirim jarak kosong `distance_cm`, konversi menjadi `max_height_cm - distance_cm`)*.
  * `recorded_at`: opsional; bila kosong diisi `now()` server.
  * `extra_data`: opsional; objek JSON valid.
* **Kode Status:** `201 Created` (tersimpan), `401 Unauthorized` (API key salah), `422 Unprocessable Entity` (validasi field gagal), `429 Too Many Requests` (melebihi *rate limit*).

#### B. `GET /api/organic/latest` *(Dipanggil oleh Web Monitoring)*
* Mengembalikan daftar seluruh perangkat aktif (`tempat_penampungan` dan `lingkungan_warga`) beserta pembacaan terbaru, status kapasitas (`tersedia`, `hampir_penuh`, `penuh`, `kosong`), dan ringkasan tren 7 hari.

---

## 8. Keamanan, Performa & Strategi Verifikasi

| Aspek | Standar Implementasi |
| :--- | :--- |
| **Keamanan IoT & Secrets** | Endpoint `POST /api/iot/organic` wajib memverifikasi header `X-API-Key` dari `.env` (tidak pernah di-*hardcode* di repo) + *rate limit* (`throttle:60,1` per IP/device). File `.env` diblokir oleh `.gitignore`. |
| **Keamanan Database** | Seluruh query memakai *Prepared Statement* / Laravel Eloquent (anti SQL Injection) dan validasi tipe ketat pada `weight_kg` serta `height_cm`. |
| **Performa Web & Mobile** | 0 WebGL pada `/dashboard` (`React.lazy` + `manualChunks`), maksimal 1 *WebGLRenderer* pada `/` & `/unit`, partikel 3D ≤ 30 mesh, tekstur prosedural di-*cache* 1 kali. |
| **Aksesibilitas & UI** | Kontras teks ≥ 4,5:1, status memadukan warna + ikon + teks, tombol mobile ≥ `44×44px`, mendukung `prefers-reduced-motion`, dan bebas warna ungu/violet. |
| **Verifikasi Wajib** | 1) `npm run build` (`tsc -b && vite build`, exit code 0); 2) Uji responsif mobile (`390px`) & desktop (`1440px`); 3) Uji integrasi API `POST`/`GET` dengan Postman sebelum uji langsung bersama ESP32 tim Elektro. |
