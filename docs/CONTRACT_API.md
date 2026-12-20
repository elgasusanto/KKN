# Kontrak API & Integrasi Data Telemetri IoT (Subtask 3.01 — Revisi Aktual)
**Sistem Monitoring Pengelolaan Bank Sampah & Kompos Pintar Terpadu**

---

## 1. Latar Belakang & Tujuan Penyusunan Kontrak API
Dalam pengembangan Sistem Monitoring Pengelolaan Sampah Terpadu (Kompos Pintar), seluruh sub-tim bekerja secara paralel menggunakan arsitektur teknologi yang telah disepakati pada repositori proyek:

* **Divisi Teknik Elektro (IoT):** Mengoperasikan perangkat keras mikrokontroler ESP32 yang mengirimkan telemetri sensor secara berkala ke **ThingSpeak Cloud** (serta pencadangan log otomatis ke Google Spreadsheet).
* **Divisi Backend & Database (Task 2 & Task 3):** Membangun layanan REST API menggunakan **Laravel (PHP)** dan basis data **MySQL** untuk menarik data dari ThingSpeak, menyaring anomali sensor, menyimpan riwayat pembacaan, serta mengelola pencatatan manual bank sampah.
* **Divisi Frontend Web & Mobile (Task 4):** Membangun antarmuka pengguna menggunakan **React + TypeScript + Vite** pada folder `/src` untuk dasbor web dan **Flutter** pada folder `/mobile` untuk aplikasi mobile Android.

Dokumen **Subtask 3.01 (Revisi Aktual)** ini berfungsi sebagai acuan baku (*API Contract*) yang mengatur pemetaan data dari 3 Channel ThingSpeak milik tim Elektro ke skema database MySQL, aturan sanitasi anomali sensor, serta standar endpoint JSON yang dikonsumsi secara seragam oleh Web dan Flutter.

---

## 2. Arsitektur Aliran Data & Pemetaan Perangkat Lapangan
Berdasarkan hasil audit integrasi data lapangan tim Teknik Elektro, perangkat ESP32 tidak mengirimkan paket `HTTP POST` langsung ke server lokal, melainkan menggunakan pola arsitektur **Cloud-to-Server Polling**:

1. **Tahap 1 — ESP32 ke ThingSpeak Cloud:** Tiga unit node sensor di lapangan mengirimkan pembacaan tiap ±15–30 detik ke masing-masing Channel ThingSpeak yang terhubung ke Google Spreadsheet.
2. **Tahap 2 — ThingSpeak ke Laravel Worker:** Layanan penarik data terjadwal (*Scheduled Fetcher*) pada backend Laravel memanggil **ThingSpeak Read API**, menormalisasi nilai sensor, lalu menyimpannya ke tabel MySQL.
3. **Tahap 3 — Laravel API ke Web & Flutter:** Aplikasi Web React dan Mobile Flutter membaca data terpadu melalui satu pintu endpoint REST API Laravel.

| Kode Perangkat (`device_id`) | Nama / Lokasi Unit | Channel ID ThingSpeak | Parameter Sensor Aktual (`field1`–`field4`) | Tabel Tujuan MySQL |
| :--- | :--- | :--- | :--- | :--- |
| `NODE_01` | Tong Sampah Organik 1 | `3620156` | `Berat (kg)`, `Jarak (cm)`, `Isi (%)`, `Status` | `telemetry_logs` |
| `NODE_02` | Tong Sampah Organik 2 | `3618247` | `Berat (kg)`, `Jarak (cm)`, `Isi (%)`, `Status` | `telemetry_logs` |
| `NODE_03` | Tong Sampah Organik 3 | `3620683` | `Berat (kg)`, `Jarak (cm)`, `Isi (%)`, `Status` | `telemetry_logs` |
| `MANUAL_BS` | Input Bank Sampah Anorganik | *(Input Form Petugas)* | Kategori sampah, berat timbangan (kg), lokasi, petugas | `inorganic_records` |

> **Keamanan Kredensial & Read API Keys:** Seluruh *Channel ID* dan *Read API Key* ThingSpeak wajib disimpan di dalam file konfigurasi `.env` server Laravel (`THINGSPEAK_CHANNEL_1`, `THINGSPEAK_KEY_1`, dst.) dan dilarang keras ditulis langsung (*hardcode*) di dalam kode sumber repositori GitHub.

---

## 3. Spesifikasi Penarikan Data ThingSpeak (Ingestion Contract)

### 3.1 Endpoint Sumber Data (ThingSpeak Read API)
Backend Laravel menarik entri terbaru dari setiap channel ThingSpeak menggunakan permintaan `HTTP GET` terjadwal dengan parameter berikut:

| Parameter Teknis | Spesifikasi Implementasi Laravel |
| :--- | :--- |
| **Metode HTTP** | `GET` (via Laravel HTTP Client / Guzzle) |
| **URL Endpoint Read API** | `[https://api.thingspeak.com/channels/](https://api.thingspeak.com/channels/){CHANNEL_ID}/feeds.json?api_key={READ_API_KEY}&results=1` |
| **Interval Penarikan** | Setiap 15–30 detik melalui Laravel Task Scheduler (`php artisan iot:fetch-thingspeak`) |
| **Pencegahan Duplikasi** | Validasi kombinasi `device_id` dan `external_entry_id` (`entry_id` ThingSpeak) sebelum `INSERT` ke MySQL |

### 3.2 Kamus Pemetaan Field (*Field Mapping* & Aturan Sanitasi)
Berdasarkan hasil audit log aktual Elektro, pembacaan sensor di lapangan mengandung anomali berupa teks string `"ERROR"` pada sensor jarak ultrasonik serta nilai negatif pada *load cell* saat kalibrasi nol. Backend Laravel menjalankan sanitasi berikut sebelum data disimpan:

| Sumber ThingSpeak | Kolom MySQL | Key JSON API | Tipe Data | Aturan Validasi & Sanitasi Otomatis (Subtask 3.03) |
| :--- | :--- | :--- | :--- | :--- |
| ID Channel | `device_id` | `device_id` | `String` | Dipetakan menjadi kode standar `NODE_01`, `NODE_02`, atau `NODE_03`. |
| `entry_id` | `external_entry_id` | `entry_id` | `Integer` | Kunci unik per channel untuk mencegah penyimpanan data ganda. |
| `field1` (`Berat (kg)`) | `berat_kg` | `berat` | `Float` | Jika nilai `< 0` (misal `-0.19` kg saat kalibrasi nol), dinormalisasi ke `0.0`. Jika non-numerik, set `null`. |
| `field2` (`Jarak (cm)`) | `jarak_cm` | `jarak` | `Float / Null` | Jika berisi string `"ERROR"` atau non-numerik, dikonversi menjadi `null` tanpa membatalkan penyimpanan baris. |
| `field3` (`Isi (%)`) | `persentase_isi` | `ketinggian` | `Float / Null` | Rentang valid `0–100`. Jika berisi string `"ERROR"` atau non-numerik, dikonversi menjadi `null`. |
| `field4` (`Status`) | `status_tong` | `status` | `String` | Nilai standar: `KOSONG`, `HAMPIR PENUH`, `PENUH`. Jika jarak/isi bernilai `"ERROR"`, status otomatis ditandai `GANGGUAN`. |
| `created_at` | `recorded_at` | `timestamp` | `DateTime` | Dikonversi ke format standar ISO-8601 zona waktu WIB (`+07:00`). |

---

## 4. Kontrak Endpoint REST API Laravel (Untuk Web & Flutter)
Seluruh antarmuka klien—baik dasbor Web React (`/src`) maupun aplikasi Mobile Flutter (`/mobile`)—mengonsumsi satu pintu REST API Laravel yang sama dengan spesifikasi berikut:

| Metode & Path Endpoint | Parameter / Body | Kegunaan & Konsumen Utama |
| :--- | :--- | :--- |
| `GET /api/dashboard/summary` | Query: `date` (opsional) | Menyajikan ringkasan KPI utama: total berat organik & anorganik hari ini, status kapasitas 3 node, dan jumlah tong penuh/gangguan. |
| `GET /api/organic/latest` | Query: `device_id` (opsional) | Mengambil pembacaan sensor paling mutakhir dari ketiga tong sampah organik beserta status koneksi (`online`/`offline`). |
| `GET /api/organic/history` | Query: `device_id`, `limit`, `date` | Mengambil data deret waktu (*time-series*) untuk grafik tren kapasitas pada dasbor Web dan daftar riwayat di Flutter. |
| `GET /api/inorganic` | Query: `category`, `start_date`, `end_date` | Mengambil riwayat transaksi penimbangan sampah anorganik (Plastik, Kertas, Logam, Kaca) berdasarkan lokasi/kategori. |
| `POST /api/inorganic` | Body JSON + Bearer Token | Endpoint input transaksi penimbangan bank sampah anorganik oleh petugas lapangan melalui Web maupun Flutter. |
| `POST /api/login` | Body: `email`, `password` | Autentikasi akun admin dan petugas lapangan menggunakan token Laravel Sanctum. |

### 4.1 Contoh Standar Respon JSON (`GET /api/organic/latest`)
Tim Frontend Web dan API Flutter wajib menggunakan nama key JSON berikut agar sinkron dengan model data aplikasi:

```json
{
  "status": "success",
  "updated_at": "2026-12-15T19:45:00+07:00",
  "data": [
    {
      "device_id": "NODE_01",
      "lokasi": "Titik Pantau RT 01",
      "kategori": "Organik",
      "berat": 14.25,
      "jarak": 18.5,
      "ketinggian": 75,
      "status": "HAMPIR PENUH",
      "timestamp": "2026-12-15T19:44:45+07:00"
    }
  ]
}
```

---

## 5. Daftar Kode Status Respons HTTP API Laravel

| Kode HTTP | Status | Keterangan & Penanganan di Client (Web / Flutter) |
| :--- | :--- | :--- |
| `200 OK` | Berhasil | Permintaan data `GET` berhasil diproses dan mengembalikan payload JSON standar. |
| `201 Created` | Tersimpan | Pencatatan input manual petugas (`POST /api/inorganic`) berhasil disimpan ke database MySQL. |
| `401 Unauthorized` | Ditolak | Token autentikasi petugas (`Bearer Token`) tidak valid atau sesi login telah kedaluwarsa. |
| `422 Unprocessable Entity` | Validasi Gagal | Input form petugas tidak lengkap atau format angka tidak valid (misalnya berat `<= 0`). |
| `500 Internal Server Error` | Gangguan Server | Terjadi kendala koneksi ke basis data MySQL atau kesalahan internal pada server Laravel. |

---

## 6. Catatan Tindak Lanjut Lintas Tim Sebelum Uji Integrasi Penuh
1. **Tim Teknik Elektro:** Membuka akses lihat (*Viewer*) pada file Google Spreadsheet pencadangan Node 2 (Channel `3618247`) serta memastikan format `field1`–`field4` pada Channel `3618247` identik dengan Channel `3620156` dan `3620683`.
2. **Tim Backend & Database (Task 2 & Task 3):** Mengeksekusi tabel migrasi `telemetry_logs` dan `inorganic_records` di MySQL, mengaktifkan perintah penarik data `iot:fetch-thingspeak`, serta menggantikan respon *dummy/cache* menjadi query database produksi.
3. **Tim Frontend Web & API Flutter (Task 4):** Mengganti sumber simulasi lokal (`iotSimulator.ts` di Web dan model *dummy* di Flutter) ke endpoint `GET /api/organic/latest` dan `GET /api/dashboard/summary` menggunakan struktur JSON pada Bagian 4.1.