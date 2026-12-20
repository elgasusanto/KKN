# Software Design Document (SDD)
## Sistem Monitoring IoT Sampah Organik & Komposter 12 Bilik (Proyek KKN)

| Atribut | Keterangan |
| :--- | :--- |
| **Nama Sistem** | **Komposter Pintar** — Modul Monitoring Sampah Organik |
| **Versi Dokumen** | `v1.5` (19 Desember 2026 — Perancangan alur sistem `1.03` (kondisi aktual & target) dan ERD `2.01` sesuai 4 node ThingSpeak & lokasi survei) |
| **Dokumen Acuan** | [PRD.md](./PRD.md) · [RENCANA_TEKNIS_3D.md](./RENCANA_TEKNIS_3D.md) |
| **Cakupan WBS** | `1.02` (Kontrak Data IoT) · `1.03` (Alur Sistem) · `2.01` (ERD & Struktur Database) · `4.02` (Dashboard Monitoring & Input Petugas) |
| **Arsitektur Target** | Frontend React + Vite + Three.js (SPA / Inertia) ↔ Backend Laravel REST API + Sanctum ↔ MySQL |

---

## 1. Tujuan Dokumen

Dokumen *Software Design Document* (SDD) ini menerjemahkan kebutuhan produk pada [PRD.md](./PRD.md) menjadi rancangan teknis detail meliputi **arsitektur sistem**, **struktur modul frontend & 3D WebGL**, **skema database MySQL**, **spesifikasi REST API untuk tim Elektro**, serta **standar keamanan dan performa**. Dokumen ini menjadi acuan teknis bersama bagi tim KKN (>30 orang: Elektro, Organik, Anorganik, Admin) maupun asisten AI dalam pengembangan lanjutan.

---

## 2. Perancangan Alur Sistem (`1.03`)

Bagian ini menggambarkan alur data dari perangkat di lapangan sampai ke dashboard web dan aplikasi Flutter. Ada dua gambar: **kondisi aktual** (yang sudah berjalan di repositori per 19 Desember 2026) dan **rancangan target** (yang harus dicapai agar data sensor asli tampil di dashboard).

### 2.1 Kondisi Aktual (per 19 Desember 2026)

```mermaid
flowchart LR
    subgraph Lapangan["Lapangan (Tim Elektro)"]
        N1["NODE_01 · NODE_03<br/>Tong organik<br/>berat, jarak, isi %, status"]
        N2["NODE_02<br/>Pengomposan<br/>suhu, tanah, kelembapan"]
        N4["NODE_04<br/>Timbangan bank sampah<br/>jenis, berat"]
    end

    TS[("ThingSpeak Cloud<br/>4 channel")]

    subgraph IOT["iot-service (Python FastAPI)"]
        W["Penarik terjadwal<br/>sanitasi + dedup"]
        MEM[("Memori proses<br/>hilang saat restart")]
    end

    subgraph BE["Backend Laravel"]
        API["REST API<br/>/api/iot/organic · /api/organic/latest<br/>/api/login · /api/inorganic"]
        CACHE[("Cache Laravel<br/>bukan tabel database")]
    end

    PTG["Petugas<br/>input manual anorganik"]
    WEB["Web React<br/>memakai simulator"]
    FL["Flutter<br/>membaca /api/organic/latest"]

    N1 --> TS
    N2 --> TS
    N4 --> TS
    TS -->|"GET Read API"| W
    W --> MEM
    MEM -.->|"BELUM ADA"| API
    PTG -->|"POST /api/inorganic + token"| API
    API <--> CACHE
    API --> FL
    API -.->|"BELUM ADA"| WEB
```

**Masalah utama yang terlihat:**
1. **Data sensor tidak pernah sampai ke Laravel.** iot-service sudah berhasil menarik dan membersihkan data ThingSpeak, tetapi hanya menyimpannya di memori. Endpoint Laravel `POST /api/iot/organic` tidak dipanggil oleh siapa pun.
2. **Kode perangkat tidak sama.** Hardware memakai `NODE_01`–`NODE_04`, sedangkan Laravel hanya mengenal `TMP-BILIK-01..12` dan `WRG-TITIK-01..03`.
3. **Data belum disimpan di tabel database.** Laravel menyimpan pembacaan di cache, sehingga data hilang saat `php artisan cache:clear` dan anorganik hanya menyimpan 100 catatan terakhir.
4. **Web belum memanggil API.** Seluruh halaman web masih memakai simulator; Flutter sudah membaca `GET /api/organic/latest`.

### 2.2 Rancangan Target

```mermaid
flowchart LR
    subgraph Lapangan["Lapangan (Tim Elektro)"]
        N1["NODE_01 · NODE_03<br/>Tong organik"]
        N2["NODE_02<br/>Pengomposan"]
        N4["NODE_04<br/>Timbangan bank sampah"]
    end

    TS[("ThingSpeak Cloud")]

    subgraph IOT["iot-service (Python)"]
        W["1. Tarik data tiap 30-300 detik<br/>2. Sanitasi + dedup entry_id<br/>3. Teruskan ke Laravel"]
    end

    subgraph BE["Backend Laravel (satu pintu data)"]
        IN["Endpoint IoT<br/>X-API-Key"]
        MAN["Endpoint input petugas<br/>Sanctum + role"]
        OUT["Endpoint baca publik<br/>latest + riwayat"]
        DB[("MySQL<br/>lihat ERD bagian 6")]
    end

    PTG["Petugas / Admin"]
    WEB["Web React"]
    FL["Flutter"]

    N1 --> TS
    N2 --> TS
    N4 --> TS
    TS -->|"GET Read API<br/>(key di .env)"| W
    W -->|"POST JSON + X-API-Key"| IN
    PTG -->|"POST + Bearer token"| MAN
    IN --> DB
    MAN --> DB
    DB --> OUT
    OUT -->|"GET polling 5-10 detik"| WEB
    OUT -->|"GET polling 5 detik"| FL
```

**Urutan alur data:**
1. **ESP32 → ThingSpeak.** Setiap node mengirim pembacaan ke channel ThingSpeak masing-masing (NODE_01/03 tiap ±30 detik, NODE_02 tiap ±300 detik, NODE_04 tiap ±60 detik).
2. **ThingSpeak → iot-service.** iot-service memanggil ThingSpeak Read API, membuang nilai tidak wajar (teks `"ERROR"`, berat negatif, persen di luar 0–100), lalu mengabaikan `entry_id` yang sudah pernah diproses.
3. **iot-service → Laravel.** Setiap pembacaan bersih dikirim ke endpoint IoT Laravel dengan header `X-API-Key`. `external_entry_id` ikut dikirim agar Laravel menolak data ganda (endpoint organik sudah menerima field ini).
4. **Petugas → Laravel.** Input manual (anorganik, dan organik bila sensor rusak) lewat login Sanctum dengan role `admin`/`petugas`.
5. **Laravel → MySQL.** Laravel memvalidasi, lalu menyimpan ke tabel database (bukan cache).
6. **Laravel → Web & Flutter.** Kedua aplikasi hanya membaca dari endpoint Laravel. Tidak ada aplikasi yang membaca ThingSpeak atau iot-service secara langsung.

**Mengapa iot-service meneruskan ke Laravel (bukan Laravel menarik ThingSpeak sendiri):** iot-service sudah selesai dan teruji (31 test), sedangkan endpoint penerimaan Laravel juga sudah ada. Cukup menambah satu langkah "teruskan" di iot-service, tanpa menulis ulang penarik data di PHP.

### 2.3 Keputusan Rancangan

| No | Keputusan | Status |
| :--- | :--- | :--- |
| K1 | iot-service meneruskan data ke Laravel; Laravel menjadi satu-satunya sumber data untuk Web dan Flutter. | Diusulkan |
| K2 | Kode perangkat di database memakai kode hardware (`NODE_01` dst.), bukan `TMP-BILIK-xx`. | Diusulkan |
| K3 | Dashboard hanya menampilkan perangkat yang benar-benar punya sensor. "12 bilik" tetap menjadi keterangan fisik lokasi Tempat Penampungan, bukan 12 perangkat. Data contoh untuk bilik tanpa sensor dihapus dari tampilan. | Diusulkan |
| K4 | Riwayat dan tren dihitung dari tabel pembacaan (query berdasarkan waktu), tanpa tabel riwayat terpisah. | Diusulkan |
| K5 | Read API Key ThingSpeak dan `IOT_ORGANIC_API_KEY` hanya disimpan di `.env` server, tidak di database maupun repositori. | Sudah berlaku |

### 2.4 Menunggu Konfirmasi Tim Elektro

| Node | Channel ThingSpeak | Dibaca iot-service sebagai | Lokasi fisik | Catatan |
| :--- | :--- | :--- | :--- | :--- |
| `NODE_01` | `3620156` | Tong organik (berat, jarak, isi %, status) | *Diisi Elektro* | |
| `NODE_02` | `3618247` | Pengomposan (suhu, nilai ADC tanah, kelembapan) | *Diisi Elektro* | `CONTRACT_API.md` menyebut node ini "Tong Sampah Organik 2" dengan berat/jarak. Mohon dipastikan mana yang benar. |
| `NODE_03` | `3620683` | Tong organik (berat, jarak, isi %, status) | *Diisi Elektro* | |
| `NODE_04` | `3619489` | Timbangan bank sampah (jenis sampah, berat) | *Diisi Elektro* | Belum tercantum di `CONTRACT_API.md`. Mohon daftar nilai `field1` (jenis sampah) agar bisa dipetakan ke kategori `plastik`, `kertas`, `logam`, `kaca`. |

Pertanyaan tambahan untuk Elektro:
* Berapa **tinggi maksimum** (cm) dan **berat maksimum** (kg) wadah NODE_01 dan NODE_03? Dibutuhkan untuk menghitung kapasitas.
* Apakah channel ThingSpeak bersifat publik, atau wajib memakai Read API Key?

### 2.5 Prinsip Pemisahan Lapisan Data (*Single Source of Telemetry*)
Di sisi web, seluruh halaman dan komponen 3D **tidak memanggil simulator maupun API secara langsung**, melainkan membaca state terpusat dari `TelemetryProvider` (`src/services/telemetryContext.tsx`). Saat berpindah dari simulator ke data asli, cukup mengganti sumber pembaruan di file tersebut tanpa mengubah komponen UI maupun 3D.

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
    │   ├── authContext.tsx                # Konteks autentikasi Admin/Petugas (siap Sanctum)
    │   ├── iotSimulator.ts                # Generator data 6 bilik + 3 titik warga & log awal
    │   └── telemetryContext.tsx           # React Context state global, input manual & riwayat
    ├── components/
    │   ├── layout/
    │   │   ├── Navbar.tsx                 # Floating Pill Glassmorphism + Shrink-on-Scroll Navbar
    │   │   └── BlueprintDecor.tsx         # Dekorasi SVG grid, lingkaran & crosshair (+)
    │   ├── three/
    │   │   ├── ComposterBayMesh.tsx       # Geometri 3D monolitik 1 bilik + aktuator reaktif
    │   │   ├── ScrollSceneCanvas.tsx      # Kanvas WebGL tunggal, optimasi mobile & rig kamera
    │   │   ├── IoTHotspots.tsx            # 5 pin HTML 3D interaktif
    │   │   ├── motionConfig.ts            # Keyframe 5 tahap scroll & interpolasi smoothstep
    │   │   └── textures.ts                # Generator tekstur PBR prosedural (CanvasTexture)
    │   └── dashboard/
    │       ├── CapacityGauge.tsx          # Gauge kapasitas semi-lingkaran (SVG murni)
    │       └── DashboardCharts.tsx        # Bar perbandingan & grafik tren 7 hari (SVG)
    └── pages/
        ├── HomePage.tsx                   # / — 3D Scroll 1 Bilik (lazy-loaded)
        ├── DashboardPage.tsx              # /dashboard — Monitoring Publik Read-Only 2D (0 WebGL)
        ├── LoginPage.tsx                  # /login — Login khusus Admin & Petugas (0 WebGL)
        └── PetugasPage.tsx                # /petugas — Form Input Manual & Riwayat (0 WebGL)
```

### 3.2 Strategi *Code-Splitting* & Isolasi Bundle
Pada `src/App.tsx` dan `vite.config.ts`, bundle dipisah melalui `React.lazy()` dan `manualChunks`:
* **`index`:** Router, `Navbar`, `DashboardPage`, `LoginPage`, `PetugasPage` (seluruhnya 2D), `AuthProvider`, dan `TelemetryProvider`.
* **`react-vendor`:** `react`, `react-dom`, `react-router-dom`.
* **`three-vendor`:** `three`, `@react-three/fiber`, `@react-three/drei` — **hanya diunduh ketika pengguna membuka `/`**. Pengunjung yang langsung membuka `/dashboard`, `/login`, atau `/petugas` tidak memuat library 3D sama sekali.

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

### 4.2 Koreografi Kamera, Responsif & Optimasi Mobile (`ScrollSceneCanvas.tsx`, `ComposterBayMesh.tsx`, & `motionConfig.ts`)
* Menggunakan **1 `WebGLRenderer`** (`fov: 30°`) dalam kontainer *sticky* `h-screen` di dalam trek scroll `440vh`.
* Posisi kamera diinterpolasi dengan `smoothstep` antar 6 *keyframe* (`0% → 100%`) lalu diredam via `THREE.MathUtils.lerp` di `useFrame` (otomatis mematikan *damping* saat `prefers-reduced-motion: reduce`).
* **Adaptasi Mobile Potret (`aspect < 0,72`):** Skala jarak kamera mundur `1,88×` dengan sedikit geseran `lookAt.y + 0,06`, label dimensi CAD disembunyikan (`isCompactViewport`), dan overlay `HomePage.tsx` berubah ke **tata letak 3 zona vertikal** (Header + strip telemetri di atas, 3D bersih di tengah, dock `#1–#6` + CTA di bawah).
* **Optimasi GPU Mobile (Tanpa Mengurangi Kualitas PC):**
  * `<ContactShadows frames={1} />` dirender 1× saja untuk semua perangkat.
  * `IntersectionObserver` menjeda `frameloop="never"` otomatis saat kanvas 3D berada di luar layar.
  * Khusus layar mobile (`< 768px`): `dpr` dibatasi `[1, 1.25]` (`[0.85, 1]` saat `<PerformanceMonitor>` mendeteksi penurunan FPS / perangkat *low-end*), `shadow-mapSize` diturunkan ke `512×512` (PC tetap `2048×2048`), kaca X-Ray beralih ke `MeshStandardMaterial`, `<Edges>` difokuskan pada siluet utama, efek *glassmorphism* memakai `backdrop-blur-sm`, serta tersedia tombol **Mode Ringan (2D)** yang mengganti WebGL dengan gambar statis `komposter-isometric.jpg`.

### 4.3 Kompatibilitas Aset `.glb` Blender
Jika di masa depan dibuat file `.glb` (kompresi Draco, `< 3 MB`) di `public/models/`, cukup pertahankan hirarki nama node (`ComposterBayRoot`, `FrontRosterWall`, `LidHingePivot`, `CompostInterior`, `AerationFanPivot`) agar seluruh animasi *scroll* dan interaksi data tetap berfungsi tanpa ubah logika kamera.

---

## 5. Desain Subsistem Dashboard 2D (`DashboardPage.tsx` — Job `4.02`)

Dirancang khusus agar **ringan di perangkat mobile warga (0 WebGL)**:
1. **Banner Atas (Gaya Style #1):** Memakai 1 gambar isometrik statis (`public/images/komposter-isometric.jpg`) + 3 kartu *light frosted glass* (`Total Berat`, `Rata-Rata Kapasitas`, `Perangkat Aktif & Waktu Pembaruan` + tombol Jeda & Unduh CSV).
2. **Pemisah Sumber Data & Blok (`sourceFilter` + `blockFilter`):** Tab tegas `Semua Sumber (15)` · `Tempat Penampungan (12)` · `Lingkungan Warga (3)`, ditambah sub-filter `Blok A (#1–#6)` & `Blok B (#7–#12)`, filter status (`Tersedia`, `Hampir Penuh`, `Penuh`, `Kosong`), dan pencarian teks.
3. **Visualisasi 2D SVG Aksesibel:**
   * `CapacityGauge.tsx`: Busur 180° dengan 13 *tick* arsitektural, menampilkan `% kapasitas` dan `height_cm / max_height_cm`.
   * `DashboardCharts.tsx`: Grafik batang perbandingan (dengan garis ambang `65%` & `90%`) dan grafik tren 7 hari 2 seri yang dibedakan dengan **garis solid (`Berat kg`) vs garis putus-putus (`Kapasitas %`)** serta ringkasan nilai yang dapat difokus lewat *keyboard*.
4. **Ekspor Laporan CSV:** Fungsi sisi klien menghasilkan file `monitoring-organik-kkn-YYYY-MM-DD.csv` untuk dokumentasi KKN.

---

## 6. Perancangan ERD dan Struktur Database (`2.01`)

Rancangan ini menggantikan draf sebelumnya (`organic_devices`, `organic_monitoring_logs`, `inorganic_monitoring_logs`) agar sesuai dengan perangkat yang benar-benar terpasang (4 node ThingSpeak) dan lokasi hasil survei. Tabel dibuat lewat Laravel Migration pada subtask `2.02`–`2.05`.

### 6.1 Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    locations ||--o{ devices : "memiliki"
    locations ||--o{ inorganic_records : "lokasi penimbangan"
    devices ||--o{ organic_readings : "mencatat"
    devices ||--o{ compost_readings : "mencatat"
    devices |o--o{ inorganic_records : "timbangan (opsional)"
    users |o--o{ organic_readings : "input manual"
    users |o--o{ inorganic_records : "input manual"

    users {
        bigint id PK
        varchar name
        varchar email UK
        varchar password
        enum role "admin | petugas | viewer"
        timestamp created_at
        timestamp updated_at
    }

    locations {
        bigint id PK
        varchar code UK "ORGANIK, KELURAHAN, RESIDU, ..."
        varchar name
        enum kind "penampungan_organik | kantor | tps_residu | lingkungan_warga | bank_sampah"
        decimal latitude "10,7"
        decimal longitude "10,7"
        varchar description "nullable"
        boolean is_monitored
        timestamp created_at
        timestamp updated_at
    }

    devices {
        bigint id PK
        varchar device_code UK "NODE_01 .. NODE_04"
        varchar name
        enum type "organic_bin | compost | scale"
        bigint location_id FK "nullable sampai dikonfirmasi Elektro"
        varchar thingspeak_channel_id "nullable"
        decimal max_height_cm "nullable, untuk organic_bin"
        decimal max_weight_kg "nullable"
        boolean is_active
        timestamp created_at
        timestamp updated_at
    }

    organic_readings {
        bigint id PK
        bigint device_id FK
        bigint external_entry_id "nullable, entry_id ThingSpeak"
        decimal weight_kg
        decimal distance_cm "nullable"
        decimal height_cm "nullable"
        decimal fill_percent "nullable"
        varchar status "nullable: KOSONG, PENUH, GANGGUAN, ..."
        json extra_data "nullable: temp_c, moisture_pct, gas_ppm"
        enum input_source "iot | manual"
        bigint created_by FK "nullable"
        varchar notes "nullable"
        timestamp recorded_at
        timestamp created_at
    }

    compost_readings {
        bigint id PK
        bigint device_id FK
        bigint external_entry_id
        decimal temperature_c "nullable"
        decimal soil_adc "nullable"
        decimal humidity_pct "nullable"
        timestamp recorded_at
        timestamp created_at
    }

    inorganic_records {
        bigint id PK
        bigint location_id FK "nullable"
        varchar location_name "nama lokasi dari form petugas"
        bigint device_id FK "nullable, NODE_04 bila dari timbangan"
        bigint external_entry_id "nullable"
        enum category "plastik | kertas | logam | kaca"
        decimal weight_kg
        enum input_source "iot | manual"
        bigint created_by FK "nullable"
        varchar operator_name "nullable"
        varchar notes "nullable"
        date recorded_date
        timestamp recorded_at
        timestamp created_at
    }
```

### 6.2 Penjelasan Entitas

| Entitas | Isi | Asal data |
| :--- | :--- | :--- |
| `users` | Akun admin, petugas, dan viewer. Tabel bawaan Laravel + kolom `role`. | Seeder `StaffUserSeeder` (dari `.env`) |
| `locations` | Titik lokasi di peta, termasuk yang tidak dipantau (Kantor Kelurahan, TPS Residu). | Seeder dari survei lapangan |
| `devices` | Satu baris per node ThingSpeak. Menghubungkan node ke lokasinya. | Seeder, dilengkapi setelah konfirmasi Elektro (bagian 2.4) |
| `organic_readings` | Riwayat pembacaan tong organik (NODE_01, NODE_03) dan input manual organik. | iot-service, petugas |
| `compost_readings` | Riwayat suhu, nilai tanah, dan kelembapan pengomposan (NODE_02). | iot-service |
| `inorganic_records` | Riwayat penimbangan anorganik, baik dari timbangan NODE_04 maupun input petugas. | iot-service, petugas |

### 6.3 Kunci, Relasi, dan Aturan

**Primary key:** setiap tabel memakai `id BIGINT UNSIGNED AUTO_INCREMENT`.

**Foreign key:**

| Kolom | Merujuk ke | Saat data induk dihapus |
| :--- | :--- | :--- |
| `devices.location_id` (boleh kosong sampai lokasi node dikonfirmasi) | `locations.id` | `RESTRICT` (lokasi berperangkat tidak boleh dihapus) |
| `organic_readings.device_id` | `devices.id` | `RESTRICT` (riwayat tidak ikut terhapus) |
| `compost_readings.device_id` | `devices.id` | `RESTRICT` |
| `inorganic_records.location_id` (boleh kosong; form petugas mengisi `location_name`) | `locations.id` | `RESTRICT` |
| `inorganic_records.device_id` | `devices.id` | `SET NULL` |
| `organic_readings.created_by`, `inorganic_records.created_by` | `users.id` | `SET NULL` |

Perangkat yang tidak dipakai lagi dinonaktifkan dengan `is_active = false`, bukan dihapus, agar riwayatnya tetap utuh.

**Unique dan index:**
* `UNIQUE (device_id, external_entry_id)` pada ketiga tabel pembacaan, untuk menolak data ThingSpeak yang terkirim dua kali. Input manual mengisi `external_entry_id = NULL` (MySQL mengizinkan banyak `NULL` pada unique index).
* `INDEX (device_id, recorded_at)` pada ketiga tabel pembacaan, untuk "pembacaan terbaru per perangkat" dan grafik riwayat.
* `INDEX (recorded_date, category)` pada `inorganic_records`, untuk rekap harian dan bulanan.

**Aturan nilai** (mengikuti sanitasi iot-service dan validasi Laravel yang sudah ada):
* `weight_kg >= 0`; `fill_percent` antara 0 dan 100 atau `NULL`; `distance_cm >= 0` atau `NULL`.
* Bila sensor jarak gagal, `distance_cm` dan `fill_percent` disimpan `NULL` dengan `status = 'GANGGUAN'`. Baris tetap disimpan agar gangguan terlihat di riwayat.
* `recorded_at` disimpan dalam UTC; tampilan memakai WIB (`Asia/Jakarta`).
* `input_source = 'iot'` selalu `created_by = NULL`; `input_source = 'manual'` selalu terisi `created_by`.
* Tong organik wajib punya `max_height_cm`. Bila kosong, data dari tong tersebut ditolak (422) karena kapasitas (%) tidak bisa dihitung.

### 6.4 Data Awal Lokasi (Seeder)

| `code` | Nama | `kind` | Latitude | Longitude | Dipantau |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `ORGANIK` | Tempat Penampungan Organik | `penampungan_organik` | -6.9372778 | 107.5539722 | Ya |
| `KELURAHAN` | Kantor Kelurahan Gempolsari | `kantor` | -6.9291389 | 107.5592500 | Tidak |
| `RESIDU` | TPS Residu | `tps_residu` | -6.9308056 | 107.5483611 | Tidak |

Lokasi Bank Sampah (untuk NODE_04 dan input anorganik) dan titik lingkungan warga ditambahkan setelah koordinatnya diketahui.

### 6.5 Dampak ke Kode yang Sudah Ada

| Bagian | Perubahan yang dibutuhkan | Subtask |
| :--- | :--- | :--- |
| `OrganicReadingStore`, `AnorganicReadingStore` (cache) | Diganti model Eloquent yang membaca/menulis tabel di atas. | `2.03`–`2.05` |
| `config/iot.php` (`TMP-BILIK-01..12`, `WRG-TITIK-01..03`) | Diganti data `devices` dari seeder. | `2.02` |
| Endpoint IoT Laravel | Tambah endpoint penerimaan untuk pengomposan dan timbangan; endpoint organik menerima `device_code` `NODE_xx`. | `3.02`, `3.04` |
| iot-service | Tambah langkah "teruskan ke Laravel" setelah sanitasi. | `3.04` |
| `/api/v1/monitoring/*` | Riwayat dan ringkasan diambil dari tabel, bukan data contoh. | `3.04` |
| Web dan Flutter | Membaca endpoint Laravel; menampilkan perangkat sesuai tabel `devices`. | `4.04` |

---

## 7. Desain REST API, Autentikasi & Alur Komunikasi (`1.02`)

### 7.1 Sequence Diagram Pengiriman IoT, Input Manual & Pemantauan Publik (Rancangan Target)
```mermaid
sequenceDiagram
    participant ESP as ESP32 (Tim Elektro)
    participant TS as ThingSpeak
    participant IOT as iot-service
    participant PTG as Admin / Petugas
    participant API as Laravel REST API
    participant DB as MySQL
    participant APP as Web / Flutter (publik)

    ESP->>TS: Kirim pembacaan (field1-field4)
    loop Tiap 30-300 detik per node
        IOT->>TS: GET /channels/{id}/feeds.json
        TS-->>IOT: feeds + entry_id
        IOT->>IOT: Sanitasi + abaikan entry_id lama
        IOT->>API: POST /api/iot/... (X-API-Key, external_entry_id)
        API->>DB: INSERT pembacaan (input_source='iot')
        API-->>IOT: 201 Created / 200 sudah tercatat
    end

    PTG->>API: POST /api/login (email, password)
    API-->>PTG: 200 OK (token Sanctum + role)
    PTG->>API: POST /api/inorganic (Bearer token)
    API->>DB: INSERT inorganic_records (input_source='manual', created_by=user)
    API-->>PTG: 201 Created

    loop Tiap 5-10 detik (tanpa login)
        APP->>API: GET /api/organic/latest
        API->>DB: Pembacaan terbaru per perangkat
        API-->>APP: 200 OK { devices: [...] }
    end
```

### 7.2 Kontrak Endpoint

> **Catatan (19 Des 2026):** Endpoint yang sudah berjalan tercatat di [CONTRACT_API.md](./CONTRACT_API.md) bagian 4 dan `backend/routes/api.php`. Beberapa rancangan awal di bawah berbeda dengan implementasi: login di `/api/login` (bukan `/api/auth/login`), input anorganik di `POST /api/inorganic` dengan field `category` (bukan `/api/inorganic/manual`), dan belum ada `/api/organic/manual` maupun `/api/inorganic/summary`. Bagian ini perlu diselaraskan setelah keputusan pada bagian 2.3 disetujui.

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
  * Server otomatis mengisi `input_source = 'iot'` dan `created_by = null`.
* **Kode Status:** `201 Created` (tersimpan), `401 Unauthorized` (API key salah), `422 Unprocessable Entity` (validasi field gagal), `429 Too Many Requests` (melebihi *rate limit*).

#### B. Autentikasi Admin & Petugas (`/api/auth/*`)
* `POST /api/auth/login` — menerima `email` dan `password`, mengembalikan profil user (`id`, `name`, `role`: `'admin' | 'petugas'`) + token/session Laravel Sanctum.
* `POST /api/auth/logout` — mencabut token/session aktif.
* `GET /api/auth/me` — mengecek sesi login aktif saat halaman `/petugas` dimuat ulang.

#### C. `POST /api/organic/manual` *(Khusus Admin & Petugas Terautentikasi)*
* **Middleware Wajib:** `auth:sanctum` + `role:admin,petugas` *(masyarakat / pengguna tanpa login ditolak dengan `401`/`403`)*.
* **Request Body:**
  ```json
  {
    "device_code": "WRG-TITIK-02",
    "weight_kg": 24.5,
    "height_cm": 38.0,
    "notes": "Input manual petugas — sensor ultrasonic sedang dikalibrasi"
  }
  ```
* **Perilaku Server:** Menghitung `capacity_percent` berdasarkan `max_height_cm` di `organic_devices`, lalu menyimpan ke `organic_monitoring_logs` dengan `input_source = 'manual'` dan `created_by = auth()->id()`.

#### D. `GET /api/organic/latest` *(Publik — Dipanggil oleh Web Monitoring Tanpa Login)*
* Mengembalikan daftar seluruh perangkat aktif (`tempat_penampungan` dan `lingkungan_warga`) beserta pembacaan terbaru, `input_source` (`'iot' | 'manual'`), status kapasitas (`tersedia`, `hampir_penuh`, `penuh`, `kosong`), dan ringkasan tren 7 hari.

#### E. Endpoint Monitoring Sampah Anorganik (`/api/inorganic/*`)
* `POST /api/inorganic/manual` *(Middleware `auth:sanctum` + `role:admin,petugas`)* — menerima `recorded_date` (`YYYY-MM-DD`), `weight_kg` (`0.1 – 2000`), `location_name`, dan `notes` (opsional), menyimpan ke `inorganic_monitoring_logs` dengan `created_by = auth()->id()`.
* `GET /api/inorganic/summary` *(Publik — Read-Only)* — mengembalikan agregasi total berat per hari, **rata-rata berat harian (`SUM(weight_kg) / COUNT(DISTINCT recorded_date)`)** per bulan, total berat per bulan, **rata-rata bulanan**, dan riwayat catatan terbaru.

---

## 8. Keamanan, Performa & Strategi Verifikasi

| Aspek | Standar Implementasi |
| :--- | :--- |
| **Autentikasi & Otorisasi** | Masyarakat mengakses `/` dan `/dashboard` secara publik (*read-only*). Halaman `/petugas` dan endpoint `POST /api/organic/manual` dilindungi Laravel Sanctum + middleware role (`admin`, `petugas`). Password wajib di-hash (`bcrypt`/`argon2`). Validasi frontend tidak pernah dijadikan pengganti otorisasi backend. |
| **Keamanan IoT & Secrets** | Endpoint `POST /api/iot/organic` wajib memverifikasi header `X-API-Key` dari `.env` (tidak pernah di-*hardcode* di repo) + *rate limit* (`throttle:60,1` per IP/device). File `.env` diblokir oleh `.gitignore`. |
| **Keamanan Database** | Seluruh query memakai *Prepared Statement* / Laravel Eloquent (anti SQL Injection) dan validasi tipe ketat pada `weight_kg` serta `height_cm`. |
| **Performa Web & Mobile** | 0 WebGL pada `/dashboard`, `/login`, & `/petugas` (`React.lazy` + `manualChunks`), maksimal 1 *WebGLRenderer* pada `/`, `<ContactShadows frames={1} />`, penyesuaian `dpr`/shadow khusus mobile, dan Mode Ringan 2D di layar HP. |
| **Aksesibilitas & UI** | Kontras teks ≥ 4,5:1, status memadukan warna + ikon + teks, tombol mobile ≥ `44×44px`, mendukung `prefers-reduced-motion`, dan bebas warna ungu/violet. |
| **Verifikasi Wajib** | 1) `npm run build` (`tsc -b && vite build`, exit code 0); 2) Uji responsif Mobile (`390px`) & desktop (`1440px`); 3) Uji integrasi API `POST`/`GET` dan penolakan `401`/`403` untuk akses non-petugas sebelum uji langsung bersama ESP32 tim Elektro. |
