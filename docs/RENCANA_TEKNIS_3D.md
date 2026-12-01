# Rencana Teknis & Koreografi 3D — Smart Composting IoT Web

Dokumen ini menjadi *blueprint* teknis untuk pengembangan web monitoring IoT komposter organik 6 bilik di proyek `d:/VsCode/KKN`, dengan **gaya visual Arsitektural / SketchUp Maquette** yang bersih, tajam, dan bernuansa mahal — serta fokus utama pada koreografi gerakan 3D Three.js dan arsitektur **IoT Data Simulator** yang siap disambungkan ke ESP32.

---

## 1. Arahan Visual: Gaya SketchUp / Arsitektural (*Architectural Maquette*)

Mengikuti referensi gaya SketchUp/arsitek yang kamu pilih, tampilan 3D Three.js tidak akan dibuat polos seperti kotak mentah, melainkan menerapkan **6 standar visual presentasi arsitektur**:

1. **Garis Tepi Teknis Tajam (`EdgesGeometry` / SketchUp Outlines):** Setiap bidang beton, bibir atas, tutup besi hijau, rangka tulangan, dan box IoT dilengkapi garis tepi grafit halus (`#2c3a47`) sehingga siluet bangunan terbaca tegas dan presisi seperti hasil *render* SketchUp/Revit.
2. **Latar Studio Terang & Alas Maquette Putih (*Section Plinth*):** Latar biru-es lembut (`#e8eef5` → `#f5f8fc`) dengan bangunan komposter berdiri di atas **alas potongan diorama beton putih** (*architectural cutaway plinth*) lengkap dengan potongan dinding bata belakang (mengikuti foto asli) dan bayangan matahari jatuh (*cast shadow*) berwarna abu-biru dingin yang lembut.
3. **Kamera Lensa Arsitektural (`FOV 28°–32°`):** Sudut pandang *low-FOV* (mendekati isometrik) agar garis vertikal bangunan tetap tegak elegan tanpa distorsi *wide-angle* murahan, namun tetap terasa dinamis saat kamera *zoom* masuk ke dalam bilik.
4. **Geometri & Tekstur Prosedural Kaya Detail (Bukan Warna Polos):**
   * **Dinding Bata Roster 1 Bidang Utuh Berlubang (`ExtrudeGeometry` + `Shape.holes`):** Dibangun sebagai **1 pelat dinding monolitik tunggal** yang dilubangi persegi secara presisi (bukan tumpukan persegi panjang yang saling silang), sehingga permukaan depan rata rapi dengan garis tepi hanya di sisi luar dan tepi setiap lubang ventilasi + ketebalan kedalaman 3D nyata. Alas beton bawah (*BasePlinth*) juga dibuat 1 bidang utuh dengan coakan lubang panen yang bersih.
   * **Tutup Besi Hijau Powder-Coated:** Tekstur metalik matte halus, lipatan plat pinggir, engsel silinder 3D di belakang, pintu inspeksi persegi timbul beserta engsel & pegangan mini, gagang pipa U di depan, serta **rangka tulangan besi di sisi bawah tutup** yang tampak jelas saat terbuka.
   * **Lapisan Kompos Berlapis (*Stratified Cutaway*):** Potongan melintang 3 lapisan organik (humus matang gelap di bawah, lapisan fermentasi aktif bertekstur butiran/daun di tengah, dan bahan segar di atas) bukan sekadar kotak cokelat polos.
   * **Perangkat IoT Bergaya MEP/CAD:** Kotak IP65 ESP32 lengkap dengan layar mini & LED status, **pipa conduit kabel rapi** menyusuri sudut dinding ke setiap sensor, probe stainless `DS18B20`, PCB `Soil Moisture`, tabung kasa `MQ-135`, kipas aerasi bercasing bundar, dan pipa nozzle tembaga/PVC.
5. **Efek X-Ray Kaca Buram Arsitektural (*Frosted Architectural Glass*):** Saat kamera *zoom* masuk, dinding roster depan berubah menjadi bidang kaca buram semi-transparan dengan garis potongan teknis yang rapi (seperti partisi kaca di referensi arsitekmu), bukan sekadar menghilang begitu saja.
6. **Pencahayaan Siang Arsitektur & Ambient Occlusion:** Cahaya matahari *directional* bersudut 45° dengan *soft PCF shadow*, cahaya langit (*HemisphereLight*), `<ContactShadows>` di pertemuan alas, dan dimensi ukuran arsitektural halus (`120 cm × 95 cm`) pada posisi awal.

---

## 2. Gambaran Arsitektur 3 Halaman

| Rute | Nama Halaman | Peran Utama | Jenis Visual 3D |
| :--- | :--- | :--- | :--- |
| `/` | **3D Scroll Showcase** | Presentasi visual cara kerja komposter & posisi alat IoT | **1 Bilik Besar** — animasi kamera & mekanik digerakkan oleh *scroll* (`0% → 100%`) |
| `/unit` | **Digital Twin 6 Bilik** | Menampilkan kondisi lapangan utuh (6 bilik berderet sesuai foto) | **6 Bilik Instanced** — kamera *orbit* bebas + klik bilik untuk buka tutup & inspeksi |
| `/dashboard` | **Dashboard Monitoring** | Pemantauan & kontrol harian yang cepat tanpa animasi *scroll* | **Tanpa 3D berat** — grafik sensor *real-time*, fase kompos, manajemen *batch*, kontrol Auto/Manual, & panel Simulator IoT |

> [!TIP]
> Navigasi atas (*navbar*) selalu menampilkan pintasan langsung ke **6 Bilik** dan **Dashboard**, sehingga pengguna harian tidak pernah dipaksa melewati animasi *scroll* 3D untuk mengecek suhu atau menyalakan kipas.

---

## 3. Rencana Gerakan 3D — Halaman Utama (`/`, 1 Bilik)

Halaman utama menggunakan kontainer *scroll* setinggi ± `450vh` dengan kanvas 3D menempel (*sticky full-viewport*) dan kamera **lensa arsitektur `FOV 30°`**. Posisi *scroll* (`0.0` sampai `1.0`) tidak menggerakkan kamera secara kaku, melainkan melewati **interpolasi halus (*damped lerp*)** agar gerakan tetap mulus meskipun pengguna *scroll* cepat di HP atau mouse wheel.

### Alur 5 Tahap Gerakan (*Scroll Choreography*)

```mermaid
flowchart LR
    S1["Tahap 1 (0-20%)<br/>Maquette Arsitek"] --> S2["Tahap 2 (20-45%)<br/>Tutup Besi Terbuka"]
    S2 --> S3["Tahap 3 (45-70%)<br/>Zoom + Kaca X-Ray"]
    S3 --> S4["Tahap 4 (70-90%)<br/>Inspeksi Pin IoT Live"]
    S4 --> S5["Tahap 5 (90-100%)<br/>Showcase + Tombol CTA"]
```

| Tahap | Rentang Scroll | Gerakan Kamera (`FOV 30°`, `pos` → `lookAt`) | Gerakan Objek 3D | Elemen UI / Narasi |
| :--- | :--- | :--- | :--- | :--- |
| **1. Maquette Arsitek** | `0% – 20%` | Sudut isometrik arsitektur 3/4 `(2.75, 2.30, 3.35)` menatap pusat maquette, lalu merapat halus ke depan. | Tutup besi hijau **tertutup rapat (`0°`)**. Dinding bata roster berlubang 3D, alas plinth putih, dinding Hebel belakang, bayangan matahari, & garis dimensi `120 × 95 cm` tampil tajam. | Judul proyek, ringkasan singkat, status *live* bilik aktif, & indikator *"Scroll untuk melihat bagian dalam"*. |
| **2. Membuka Tutup** | `20% – 45%` | Kamera naik mengintip dari atas `(1.35, 3.00, 2.75)` agar ruang dalam mulai terbaca. | Tutup hijau **berputar terbuka `0° → 92°`** pada poros **engsel belakang** (memperlihatkan rangka tulangan bawah & bayangan jatuh yang ikut bergerak di alas putih). | Kartu penjelasan singkat: *"Sistem Komposter Aerobik 6 Bilik + Kontrol Cerdas"*. |
| **3. Zoom & Kaca Buram X-Ray** | `45% – 70%` | Kamera meluncur turun-maju mendekati potongan interior `(0.95, 1.78, 2.48)`. | Tutup bertahan terbuka `95°`. **Dinding roster depan bertransisi menjadi partisi kaca buram arsitektural (*Frosted Glass X-Ray*)**, menyingkap 3 lapisan potongan kompos & jalur pipa *conduit* MEP di dalamnya. | Narasi proses biologis kompos & pelacak fase aktif (*Mesofilik / Termofilik / Matang*). |
| **4. Inspeksi Komponen IoT** | `70% – 90%` | Kamera bergeser perlahan ke sisi kiri `(-0.55, 1.62, 2.42)` menciptakan efek *parallax* kedalaman antar sensor. | Mode Kaca X-Ray aktif penuh. **Animasi reaktif hidup:** kipas aerasi berputar, semprotan kabut EM4/air aktif (jika pompa ON), serta uap hangat halus naik dari inti kompos. | **5 Pin/Hotspot HTML** bergaya label teknis arsitektur muncul di posisi 3D komponen: Box ESP32 IP65, Probe Suhu Inti, PCB Kelembapan, Gas MQ-135, dan Kipas/Nozzle — lengkap dengan angka *real-time*! |
| **5. Kesimpulan & Aksi** | `90% – 100%` | Kamera mundur lembut ke sudut isometrik kiri `(-1.45, 2.08, 2.95)` menampilkan keseluruhan maquette terbuka + isi IoT. | Semua komponen IoT tetap menyala/beranimasi secara *live*. | Panel ringkasan cepat + 2 tombol CTA utama: **"Lihat 6 Bilik Asli (`/unit`)"** dan **"Buka Dashboard (`/dashboard`)"**. |

### Penyesuaian Responsif (Desktop vs HP)
* **Desktop (Lanskap):** Model 3D diposisikan rapi di tengah-kanan/tengah agar teks narasi tidak menabrak objek; *hotspot* sensor tampil sebagai label ringkas.
* **Mobile (Potret):** Jarak kamera otomatis dikalikan faktor mundur (`~1.35×`) supaya seluruh maquette + tutup yang terbuka tetap muat penuh di layar vertikal, dan teks narasi diletakkan rapi di area bawah layar.

---

## 4. Rencana Gerakan 3D — Halaman 6 Bilik (`/unit`)

Halaman ini menampilkan **Digital Twin kondisi lapangan asli** menggunakan ulang geometri 1 bilik yang sama sebanyak 6 kali secara efisien.

1. **Tampilan Awal:** Sudut 3/4 isometrik menampilkan **Bilik #1 sampai Bilik #6** berjejer di atas lantai tanah/beton tipis + dinding belakang sebagai konteks lokasi.
2. **Kontrol Bebas Terbatas (*Clamped OrbitControls*):** Pengguna bisa memutar kamera dan *zoom* dengan mouse/jari, namun sudut vertikal dibatasi agar kamera tidak menembus lantai.
3. **Indikator Status di Atas Tiap Tutup:** Setiap bilik menampilkan titik/badge status warna *live*:
   * **Hijau:** Optimal (Fase Termofilik / aktif sehat)
   * **Kuning:** Perlu Perhatian (terlalu kering atau gas bau meningkat)
   * **Biru:** Siap Panen (Fase Pematangan)
   * **Abu-abu:** Kosong / Sedang Dibuka *(contoh: Bilik #6 dibuka tegak seperti foto referensi)*
4. **Animasi Klik Bilik:**
   * Saat pengguna mengklik salah satu bilik (misal **Bilik #2**), kamera meluncur halus (*fly-to*) mendekati bilik tersebut.
   * Tutup besi hijau Bilik #2 otomatis berputar terbuka `75°` (dan bilik sebelumnya menutup kembali).
   * Panel samping (*drawer*) muncul menampilkan data sensor bilik itu, tombol uji buka/tutup manual, serta tombol **"Kelola di Dashboard"**.

---

## 5. Animasi Reaktif Terhadap Data IoT (*Live Twin*)

Model 3D bukan hiasan statis — gerakannya bereaksi langsung terhadap data JSON sensor (baik dari Simulator sekarang maupun dari ESP32 nanti):

| Field Data IoT | Efek Visual Langsung di Model 3D |
| :--- | :--- |
| `fan_on === true` | Mesh `FanBlades` berputar halus + partikel aliran udara lembut bergerak naik keluar dari rongga atas. |
| `pump_on === true` | Partikel titik/kabut biru-emerald menyemprot ke bawah dari `MistNozzle` ke permukaan kompos. |
| `compost_temp` | Mengatur warna & intensitas cahaya/uap di inti kompos (Biru/netral `< 35°C`, Hijau-hangat `35–45°C`, Oranye-emas `45–62°C` Termofilik, Merah berkedip `> 65°C` overheat). |
| `gas_ppm > threshold` | Indikator cincin sensor `SensorGasMQ135` berubah kuning/merah dan menampilkan peringatan aerasi. |

---

## 6. Spesifikasi Model 3D & Hirarki Objek (Siap Procedural → Blender `.glb`)

Untuk mempercepat pengembangan sekaligus menjaga agar file `.glb` dari Blender nanti bisa dipasang tanpa merombak kode animasi, kita menetapkan **kontrak nama objek (*node hierarchy*)** berikut dengan skala **1 unit Three.js = 1 meter** (dimensi 1 bilik acuan: lebar `1.20 m`, kedalaman `1.05 m`, tinggi `0.95 m`):

```text
ComposterBayRoot
├── BasePlinth                 # Alas beton bawah + lubang panen persegi panjang di tengah
├── BackAndSideWalls           # Dinding beton belakang & sekat samping (selalu solid)
├── FrontRosterWall            # Dinding bata roster berlubang 4 baris (material terpisah utk efek X-Ray!)
├── TopConcreteRim             # Bibir beton halus bagian atas
├── LidHingePivot              # Pivot WAJIB tepat di engsel belakang (y = 0.96, z = -0.50)
│   ├── GreenSteelLid          # Plat tutup besi cat hijau + rangka tulangan besi di sisi bawah
│   ├── InspectionHatchPivot   # Pivot pintu inspeksi kecil di tengah tutup
│   │   └── InspectionHatch    # Pintu persegi kecil + gagang mini
│   └── FrontHandle            # Gagang tarik horizontal di sisi depan tutup
└── CompostInterior
    ├── CompostPile            # Gundukan media sampah organik/kompos
    ├── IoTControlBox          # Box waterproof ESP32 di dinding dalam atas (terlindung dari kompos)
    ├── SensorTempProbe        # Probe logam DS18B20 menancap ke inti kompos
    ├── SensorMoisture         # Sensor Capacitive Soil Moisture di lapisan kompos
    ├── SensorGasMQ135         # Sensor gas amonia/metana di rongga udara bawah tutup
    ├── AerationFanPivot       # Pivot tepat di pusat baling-baling kipas
    │   └── FanBlades          # Baling-baling yang berputar saat fan_on = true
    └── MistNozzle             # Pipa & nozzle penyemprot air/EM4
```

### Strategi Aset 2 Tahap
1. **Tahap 1 (Langsung Jalan Sekarang):** Seluruh hirarki di atas dibangun lewat kode Three.js (*procedural geometry* + tekstur kanvas ringan untuk beton roster & plat hijau). Ukuran sangat kecil, tajam, dan animasi 100% langsung bisa diuji.
2. **Tahap 2 (Opsional Tukar Model Blender):** Jika nanti dibuatkan model `.glb` di Blender (kompresi Draco, `< 3 MB`) dengan nama node & letak pivot yang sama, cukup tukar di 1 file (`ComposterBayMesh.tsx`) dan seluruh animasi *scroll*, buka tutup, X-Ray, dan pin IoT tetap bekerja otomatis.

---

## 7. Tech Stack, Struktur Folder & Kontrak Data IoT

### Pilihan Tech Stack (Ringan & Mudah Dikembangkan)
* **Frontend:** React 18 + Vite + TypeScript
* **Styling:** Tailwind CSS + `lucide-react` (ikon)
* **3D WebGL:** `three`, `@react-three/fiber`, `@react-three/drei`
* **Routing:** `react-router-dom`
* **Grafik Dashboard:** `recharts`
* **State & Data IoT:** React Context / Zustand ringan + `TelemetryAdapter` (Simulator & siap MQTT/HTTP)

### Rencana Struktur Folder (`d:/VsCode/KKN`)
```text
d:/VsCode/KKN/
├── docs/
│   ├── references/              # Salinan foto asli & blueprint 2D komposter
│   └── PROJECT_BRIEF.md         # Dokumentasi kontrak data & panduan koneksi ESP32
├── public/
│   └── models/                  # Tempat file .glb opsional di masa depan
└── src/
    ├── types/
    │   └── telemetry.ts         # Tipe data sensor, fase kompos, dan batch
    ├── services/
    │   ├── telemetryStore.ts    # State real-time 6 bilik + history grafik
    │   ├── iotSimulator.ts      # Generator data dummy + skenario uji (Kering/Panas/Bau/Matang)
    │   └── mqttAdapter.ts       # Kerangka siap pakai untuk sambungan ESP32 asli
    ├── components/
    │   ├── layout/              # Navbar, navigasi cepat, badge Mode Simulator
    │   ├── three/
    │   │   ├── ComposterBayMesh.tsx     # Model 3D 1 bilik (hirarki standar)
    │   │   ├── ScrollSceneCanvas.tsx    # Kanvas + koreografi kamera 5 tahap (/)
    │   │   ├── SixBaySceneCanvas.tsx    # Kanvas 6 bilik orbit + klik (/unit)
    │   │   ├── IoTHotspots.tsx          # Pin HTML 3D untuk 5 komponen sensor
    │   │   └── motionConfig.ts          # Keyframe posisi kamera, sudut tutup & X-Ray
    │   └── dashboard/           # Kartu KPI, grafik suhu/kelembapan, kontrol Auto/Manual, batch
    └── pages/
        ├── HomePage.tsx         # Halaman Utama (3D Scroll 1 Bilik)
        ├── UnitsPage.tsx        # Halaman Digital Twin 6 Bilik
        └── DashboardPage.tsx    # Halaman Monitoring & Kontrol Harian
```

### Kontrak Data JSON (Identik untuk Simulator & ESP32)
```json
{
  "bay_id": 2,
  "batch_name": "Batch #04 - Limbah Pasar",
  "batch_day": 11,
  "phase": "thermophilic",
  "compost_temp": 54.8,
  "ambient_temp": 30.1,
  "moisture": 51.4,
  "gas_ppm": 165,
  "fan_on": true,
  "pump_on": false,
  "auto_mode": true,
  "lid_open": false,
  "online": true,
  "timestamp": "2026-11-30T23:15:00+07:00"
}
```

---

## 8. Tahapan Eksekusi (*Implementation Roadmap*)

1. **Fase 1 — Fondasi & Simulator IoT:** Inisialisasi proyek Vite + React + Tailwind + Three.js di `d:/VsCode/KKN`, salin foto referensi & blueprint 2D ke `docs/references/`, bangun `iotSimulator.ts` untuk 6 bilik beserta skenario pengujian.
2. **Fase 2 — Model 3D 1 Bilik & Koreografi Scroll (`/`):** Bangun model 3D akurat sesuai foto (tutup hijau + pintu inspeksi + bibir beton + dinding roster 4 baris + lubang bawah + 5 komponen IoT), terapkan 5 tahap gerakan *scroll* + X-Ray + pin sensor *live*.
3. **Fase 3 — Halaman Digital Twin 6 Bilik (`/unit`):** Duplikasi efisien 6 bilik berderet, indikator status per bilik, *OrbitControls*, dan animasi *fly-to* saat klik bilik.
4. **Fase 4 — Halaman Dashboard (`/dashboard`):** Kartu KPI, pemilih Bilik #1–#6, grafik *time-series* Suhu Inti vs Suhu Ruang, pelacak fase kompos, manajemen *batch* panen, kontrol Auto/Manual, & tombol skenario Simulator IoT.
5. **Fase 5 — Uji Performa & Verifikasi Visual:** Verifikasi rendering WebGL di browser desktop & ukuran layar mobile, cek FPS, dan pastikan tidak ada error konsol.

---

## 9. Poin Konfirmasi Sebelum Mulai Pembangunan

Dengan gaya **SketchUp / Arsitektural Terang** yang sudah kamu pilih, tinggal konfirmasi 2 hal singkat ini sebelum kita mulai membangun proyek di `d:/VsCode/KKN`:

1. **Alur Gerakan 3D:** Setelah melihat simulasi bergaya SketchUp/arsitek yang baru, apakah alur 5 tahap (**Hero + garis dimensi → Buka Tutup → Zoom + Kaca Buram X-Ray → Pin IoT → CTA**) sudah sesuai, atau ingin **pintu inspeksi kecil** di tengah tutup ikut terbuka lebih dulu?
2. **Daftar Sensor & Aktuator:** Apakah 6 parameter (**Suhu Inti, Suhu Ruang, Kelembapan, Gas MQ-135, Kipas Aerasi, Pompa/Nozzle EM4**) sudah pas untuk proyek KKN-mu?
