<div align="right">

[English](README.md) · **Bahasa Indonesia**

</div>

# Belajarmain: permainan belajar adaptif untuk siswa sekolah dasar

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)](#tech-stack)
[![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)](#tech-stack)
[![FastAPI](https://img.shields.io/badge/FastAPI-009688?style=flat-square&logo=fastapi&logoColor=white)](#tech-stack)
[![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white)](#tech-stack)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat-square&logo=postgresql&logoColor=white)](#tech-stack)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=white)](#tech-stack)

Belajarmain mengubah latihan matematika dan bahasa kelas 1 sampai 6 menjadi petualangan berjenjang di ponsel Android. **Mesin adaptif** memperkirakan kemampuan anak per topik dan memilih soal berikutnya sesuai perkiraan itu. Aplikasi bekerja **offline-first**: soal tersimpan di perangkat dan jawaban antre sampai sinyal kembali. Guru dan orang tua melihat topik mana yang sudah dikuasai tiap anak dan mana yang masih perlu dibantu. Dibangun sebagai proyek skripsi dengan eksperimen terkontrol (urutan adaptif melawan urutan tetap).

**Bentuk produk:** aplikasi Android untuk siswa (Flutter), layanan FastAPI dengan database PostgreSQL, dan panel kecil berbasis server untuk guru dan orang tua.

## Daftar isi

- [Latar belakang](#latar-belakang)
- [Peran dan hak akses](#peran-dan-hak-akses)
- [Fitur](#fitur)
- [Manfaat](#manfaat)
- [Referensi desain](#referensi-desain)
- [Arsitektur](#arsitektur)
- [Tech stack](#tech-stack)
- [Model data](#model-data)
- [Alur utama](#alur-utama)
- [Keamanan dan keandalan](#keamanan-dan-keandalan)
- [Pengujian](#pengujian)
- [Fase pengembangan](#fase-pengembangan)
- [Penyesuaian](#penyesuaian)
- [Status](#status)
- [Memulai](#memulai)
- [Penulis](#penulis)

## Latar belakang

Satu lembar latihan untuk seluruh kelas membosankan anak yang cepat dan mengecilkan hati anak yang lambat. Guru dan orang tua jarang tahu topik mana yang benar-benar belum dikuasai: nilai ujian yang bagus bisa menyembunyikan subtopik yang lemah. Banyak anak belajar di tempat sinyalnya buruk atau kuota habis, sehingga aplikasi yang butuh internet untuk setiap soal tidak terjangkau bagi mereka.

Pembelajaran adaptif dan gamifikasi punya dasar teori yang kuat dan terukur, cocok untuk skripsi dengan eksperimen kelompok kontrol. Aplikasi offline-first menjangkau anak tanpa koneksi stabil, dan data yang sama (jawaban, waktu, perkiraan per topik) menjadi bahan analisis statistik.

## Peran dan hak akses

Satu pemesan per instalasi, bukan multi-tenant: satu sekolah, satu bimbel, atau satu keluarga memiliki satu instalasi. Peran adalah kontrol akses di dalam satu pemesan itu dan ditegakkan di server. Menyembunyikan layar di aplikasi bukan kontrol akses.

| Peran | Siapa | Boleh | Tidak boleh |
| --- | --- | --- | --- |
| **Siswa** | Anak kelas 1 sampai 6 | Memainkan level, mendapat poin dan lencana, melihat kemajuan dan streak sendiri, memakai aplikasi offline | Melihat data siswa lain, mengubah kurikulum, mengubah batas main sendiri, melihat kunci jawaban sebelum menjawab |
| **Orang tua** | Wali yang tertaut ke satu atau lebih siswa | Memberi atau menarik persetujuan, mengatur batas main harian dan jam tenang, melihat peta penguasaan dan riwayat anaknya, mengekspor atau menghapus data anaknya | Melihat anak yang tidak tertaut, mengubah soal, mengubah skor |
| **Guru** | Guru yang ditugaskan ke satu atau lebih kelas | Melihat penguasaan per anak dan topik untuk kelasnya, memberi tugas topik, mengekspor laporan kelas, menandai soal yang keliru | Melihat kelas yang tidak ditugaskan, mengubah jawaban tercatat siswa, mengubah bank soal |
| **Admin konten** | Pengelola bank soal (sering kepala kurikulum sekolah atau penulis skripsi) | Membuat, mengubah, menarik, dan meninjau soal, topik, prasyarat, dan lencana, mengelola pengguna dan kelas, menjalankan kelompok eksperimen, melihat log audit | Mengubah atau menghapus jawaban tercatat, menghapus log audit |

Aksi yang mengubah data tentang anak (persetujuan, permintaan penghapusan, penempatan kelompok, tugas topik, penarikan soal) ditulis ke log audit: siapa, apa, dan kapan.

## Fitur

**Permainan belajar**
- Peta level per mata pelajaran dan topik. Level baru terbuka hanya setelah topik prasyarat mencapai penguasaan minimum (bawaan 0,6, dapat diatur); level terkunci menampilkan prasyarat mana yang kurang, bukan sekadar gembok.
- Jenis soal: pilihan ganda, isian angka, urutan, dan pasangan. Tiap jenis punya aturan skor tetap yang terdokumentasi: isian angka menerima pemisah desimal yang diatur dan memangkas spasi; urutan dan pasangan memberi nilai sebagian hanya bila admin konten mengaktifkannya untuk soal itu.
- Satu level adalah sesi pendek 8 sampai 12 soal. Selesai dengan skor lulus minimum memberi bintang (satu sampai tiga) dan membuka level berikutnya. Gagal membiarkan level tetap terbuka, dan ulangannya menarik soal lain dari topik dan pita kesulitan yang sama; soal yang sama tidak tampil dua kali berturut-turut.
- Petunjuk: satu soal boleh membawa hingga dua petunjuk. Memakai petunjuk menurunkan poin soal itu dan dicatat, dan mesin adaptif menganggap jawaban benar dengan petunjuk sebagai bukti yang lebih lemah daripada jawaban benar tanpa bantuan.
- Poin, lencana, dan streak harian. Hari yang terlewat memutus streak, tetapi satu "hari istirahat" per minggu menjaganya tetap hidup agar streak tidak menghukum anak yang sakit atau bepergian. Lencana diberikan menurut aturan (level pertama, sepuluh benar beruntun, topik dikuasai) dan hanya bisa didapat sekali.
- Batas main harian yang diatur orang tua. Saat waktu habis, aplikasi menawarkan berhenti setelah soal yang sedang dikerjakan; tidak pernah memotong soal di tengah dan tidak pernah menghapus kemajuan yang belum selesai. Jam tenang (misalnya saat sekolah atau setelah jam tidur) mencegah memulai level baru.
- Bacakan soal pada perangkat yang punya suara text-to-speech, untuk anak yang masih belajar membaca; ini pilihan, dan aplikasi tetap berfungsi tanpanya.

**Mesin adaptif**
- Perkiraan kemampuan per topik memakai model Elo sederhana atau IRT satu parameter (1PL). Kesulitan soal mula-mula ditetapkan admin konten, lalu diperbarui dari jawaban nyata setelah soal punya cukup percobaan (minimum dapat diatur). Sebelum itu soal memakai kesulitan awalnya.
- Soal berikutnya ditarik dari topik pada pita kesulitan terdekat dengan perkiraan anak, sehingga peluang menjawab benar yang diharapkan sekitar 70 persen.
- Pengaman: tiga jawaban salah beruntun menurunkan kesulitan soal berikutnya; satu topik tidak mengulang lebih dari lima soal berturut-turut tanpa perubahan format; jawaban salah yang sangat cepat dianggap tebakan dan bobotnya lebih kecil; soal yang dilihat anak dalam tujuh hari terakhir dihindari bila bank soalnya cukup besar.
- Awal dingin untuk siswa baru dengan set penempatan singkat per mata pelajaran, supaya level awal tidak terlalu mudah atau terlalu sulit.
- Cadangan tanpa model: selama data belum cukup, atau saat mesin dimatikan lewat konfigurasi, aplikasi mengikuti urutan kurikulum tetap. Ini juga kondisi kontrol pada eksperimen.
- Mesin berjalan di server dan versi ringan aturan pemilihan berjalan di perangkat, sehingga satu level bisa dimainkan sepenuhnya offline memakai perkiraan terakhir yang diunduh.

**Offline dan sinkronisasi**
- Semua soal aktif untuk kelas anak disimpan di perangkat dalam database SQLite lokal; versi konten diperiksa tiap sinkronisasi dan hanya soal yang berubah yang diunduh.
- Setiap jawaban ditulis ke lokal lebih dulu dengan id unik yang dibuat di perangkat, lalu diantrekan dan diunggah saat terhubung. Unggahan berulang diabaikan berdasarkan id, sehingga tidak ada yang terhitung dua kali.
- Konflik mengikuti aturan tetap: jawaban dengan cap waktu perangkat yang lebih awal yang dicatat, dan tidak ada yang ditimpa. Jam perangkat yang jauh berbeda dari jam server dideteksi dan jawaban diberi cap waktu terima server beserta tanda.
- Pengiriman gagal dicoba ulang dengan backoff eksponensial; antrean bertahan setelah aplikasi dipaksa tutup dan ponsel dihidupkan ulang. Bila penyimpanan lokal hampir penuh, aplikasi memberi tahu orang tua dan berhenti mengunduh konten baru, bukan gagal diam-diam.

**Panel guru dan orang tua**
- Peta penguasaan per anak dan topik (belum mulai, belajar, hampir, dikuasai) dan daftar topik lemah beserta soal yang paling sering salah.
- Riwayat belajar: waktu bermain, level selesai, streak, dan berapa lama anak bertahan di satu topik.
- Tugas topik: guru memberi satu topik ke kelas atau anak dengan tenggat; aplikasi menampilkan tugas di layar beranda dan guru melihat penyelesaiannya.
- Ekspor laporan per kelas dan per anak (CSV dan PDF). Tampilan tingkat kelas hanya menampilkan jumlah dan rata-rata bila kurang dari tiga anak akan dapat dikenali dalam satu kelompok.

**Persetujuan dan data anak**
- Akun siswa baru aktif setelah orang tua memberi persetujuan. Teks persetujuan dan waktu pemberiannya disimpan; menarik persetujuan menghentikan sinkronisasi dan memulai masa penghapusan.
- Orang tua dapat mengekspor seluruh data anaknya atau meminta penghapusan; penghapusan dilaksanakan dan dicatat, dan agregat anonim yang dipakai eksperimen tidak menyimpan tautan ke anak.

**Pengelolaan konten**
- Bank soal dengan topik, kelas, jenis, kesulitan, petunjuk, penjelasan, dan berkas gambar atau audio bila perlu. Soal melewati draf, ditinjau, dan terbit; soal terbit bisa ditarik tetapi tidak dihapus, karena jawaban merujuk padanya.
- Impor soal dari CSV dengan pratinjau, validasi per baris, dan laporan baris gagal; mengimpor ulang berkas yang sama tidak membuat duplikat.
- Soal yang ditandai keliru oleh guru atau karena tingkat salah yang tinggi masuk antrean tinjauan dan dapat langsung dikeluarkan dari rotasi.

**Eksperimen dan paket dokumentasi skripsi**
- Siswa ditempatkan ke kelompok adaptif atau kelompok urutan tetap lewat pembagian acak yang tercatat dan dapat diulang, seimbang per kelas; penempatan tidak dapat diubah setelah pre-test.
- Set pre-test dan post-test memakai bentuk soal tetap dengan kesulitan setara dan terpisah dari bank latihan.
- Ekspor hasil anonim untuk analisis (pandas dan SciPy), dengan uji (misalnya uji-t independen atau Mann-Whitney U, tergantung pemeriksaan distribusi) dan ukuran efek yang diuraikan di dokumen skripsi.
- Rancangan eksperimen, instrumen, dan rencana analisis adalah dokumen skripsi, bukan fitur yang memutuskan sesuatu di dalam aplikasi.

## Manfaat

**Untuk mahasiswa (penulis skripsi):** aplikasi belajar lengkap dengan mesin adaptif yang dapat diuji dan dibandingkan secara terukur, dengan data untuk eksperimen terkontrol terkumpul sebagai hasil sampingan pemakaian normal.

**Untuk pengguna akhir:** anak belajar sesuai levelnya dan tetap bisa bermain tanpa internet; orang tua mengendalikan waktu dan persetujuan; guru dan orang tua tahu topik mana yang perlu dibantu.

## Referensi desain

Mengikuti `../../refrensi-design/mobile/mobile-padelisto-tournament.png`. Isi gambar: layar sambutan dengan ilustrasi penuh di atas dan kartu putih membulat di bawah berisi judul tebal (satu kata diberi aksen biru) dan tombol pil hitam ("Continue"); layar masuk dengan dua tombol berdampingan (Sign up berupa teks, Login hitam); beranda "Discover" dengan judul besar, deretan "live matches" berupa kartu kecil dengan tombol penanda, kartu turnamen dengan gambar banner, lencana bulat dan deretan chip angka (Category, Team, Match); tombol tambah hitam melayang; dan bilah bawah empat tab (Discover, Tournaments, Prize, Profile). Yang dipinjam di sini: layar sambutan berilustrasi dengan satu tombol pil hitam; beranda dengan kartu "tantangan hari ini" dan kartu topik dengan banner dan chip angka (soal, lencana, skor); tab bawah Jelajah, Level, Hadiah, dan Profil; dasar putih dengan satu aksen biru. Acuan gaya, bukan salinan.

## Arsitektur

```mermaid
flowchart LR
    A["Aplikasi Flutter<br/>Drift/SQLite: soal, antrean jawaban"] -- "sinkron saat online" --> B["FastAPI"]
    B --> C[("PostgreSQL")]
    B --> D["Mesin adaptif<br/>kemampuan per topik"]
    B --> E["Panel guru dan orang tua<br/>Jinja2 + HTMX"]
    B -. "adaptor opsional" .-> F["Pengingat FCM"]
    C --> G["Ekspor analisis<br/>pandas, SciPy"]
```

## Tech stack

Pemakainya anak dengan ponsel Android kelas bawah dan sinyal tidak stabil, jadi aplikasi harus ringan, mulus, dan sepenuhnya bisa dipakai offline. Skripsi butuh satu bahasa untuk mesin dan statistiknya.

| Lapisan | Teknologi | Alasan |
| --- | --- | --- |
| Aplikasi siswa | Flutter (Android) | Animasi permainan mulus di perangkat murah dan satu basis kode. |
| Penyimpanan lokal | SQLite lewat Drift | Soal dan antrean jawaban tinggal di perangkat, dengan kueri bertipe dan migrasi. |
| Backend | Python, FastAPI | Mesin adaptif dan analisis data satu bahasa; model permintaan bertipe memvalidasi setiap muatan. |
| Database | PostgreSQL, satu database per pemesan | Data relasional siswa, soal, dan jawaban, dengan transaksi untuk endpoint sinkronisasi. Bukan multi-tenant. |
| Panel guru | Jinja2 dan HTMX | Halaman laporan sederhana tanpa membangun aplikasi satu halaman. |
| Analisis | pandas dan SciPy | Uji statistik untuk bab hasil skripsi. |
| Notifikasi | Firebase Cloud Messaging lewat adaptor | Pengingat belajar tanpa data anak di dalam pesan; dapat dimatikan lewat konfigurasi. |
| Mutu | pytest, ruff, flutter analyze, flutter test | Satu perintah per bagian, dijalankan di CI. |

## Model data

User, Student, ParentLink, Consent, Class, ClassTeacher, Subject, Topic, TopicPrerequisite, Question, QuestionVersion, Level, Attempt, Answer, TopicAbility, PlayLimit, Badge, BadgeAward, Streak, Assignment, ExperimentGroup, TestSet, ContentVersion, SyncOperation, DeletionRequest, AuditLog.

## Alur utama

- **Memainkan level:** pilih level, mesin memilih soal (adaptif atau urutan tetap), siswa menjawab, skor dan umpan balik tampil, kemampuan topik diperbarui, lalu jawaban diantrekan untuk sinkronisasi. Level: `terkunci`, `terbuka`, `berjalan`, `selesai`, dengan cabang `gagal` (ulang dengan soal lain).
- **Pemilihan adaptif:** perkirakan kemampuan, pilih pita kesulitan, saring soal terbaru dan format yang berulang, tarik satu, dan kembali ke urutan tetap bila data belum cukup.
- **Sinkronisasi:** `antre`, `terkirim`, `terkonfirmasi`; kirim gagal masuk `ulang` dengan backoff; id ganda dikonfirmasi tanpa tulis kedua; konten yang berubah diunduh setelah jawaban diterima.
- **Persetujuan:** akun siswa `menunggu`, lalu `aktif` setelah persetujuan orang tua, `ditangguhkan` bila persetujuan ditarik, dan `dihapus` setelah masa penghapusan.
- **Batas harian:** aplikasi memeriksa sisa waktu sebelum memulai level, memperingatkan mendekati akhir, dan menyelesaikan soal yang berjalan sebelum berhenti.
- **Streak:** dievaluasi pada batas hari di zona waktu anak; satu hari istirahat per minggu terpakai otomatis sebelum streak putus.
- **Tinjauan soal:** `draf`, `ditinjau`, `terbit`, `ditarik`; soal terbit yang ditandai kembali ke tinjauan.

## Keamanan dan keandalan

- Data anak seminimal mungkin: nama panggilan, kelas, dan hasil belajar. Tidak ada foto, lokasi, atau kontak anak yang dikumpulkan.
- Persetujuan orang tua sebelum akun siswa aktif; orang tua dapat mengekspor atau meminta penghapusan data anaknya.
- Akses data siswa diperiksa di server per peran dan per tautan (orang tua ke anak, guru ke kelas). Data siswa lain tidak pernah dikembalikan, bahkan lewat id tebakan.
- Token autentikasi berumur pendek; perangkat siswa memakai token yang terikat pada siswa itu, dan orang tua atau guru masuk dengan kata sandi yang disimpan sebagai hash kuat.
- Pesan ke layanan luar (pengingat) tidak pernah memuat nama atau hasil anak, dan tidak ada data anak yang dikirim ke layanan AI tier gratis.
- Jawaban hanya ditambah; koreksi berupa catatan baru. Log audit hanya ditambah.
- Sinkronisasi idempoten per id jawaban, dan antrean offline bertahan setelah aplikasi dipaksa tutup dan dihidupkan ulang.
- Cadangan database terenkripsi harian dengan retensi dan pemulihan yang benar-benar diuji.

## Pengujian

- Siswa simulasi (kemampuan tinggi, rendah, dan acak) menjalani mesin adaptif agar kesulitan konvergen dan perkiraan mendekati kemampuan sebenarnya; tes regresi mengunci seed acak.
- Tes unit untuk aturan skor per jenis soal, aturan lulus dan bintang level, aturan lencana, dan streak dengan hari istirahat pada batas hari dan zona waktu.
- Tes sinkronisasi offline: jaringan putus di tengah unggahan, unggahan ganda, dua perangkat untuk satu siswa, dan jam yang jauh dari jam server.
- Aturan batas main: berhenti setelah soal yang berjalan, jam tenang, dan batas yang diubah saat level berjalan.
- Tes hak akses untuk setiap peran terhadap setiap endpoint yang mengembalikan data anak.
- Tes eksperimen: pembagian acak dapat diulang dan seimbang, dan kelompok tidak bisa berubah setelah pre-test.
- Performa pada ponsel Android kelas bawah: waktu mulai, laju bingkai dalam level, dan ukuran database lokal.
- Tes pemulihan cadangan database.

## Fase pengembangan

1. Satu mata pelajaran dengan soal tetap dan penyimpanan lokal.
2. Poin, lencana, dan peta level.
3. Sinkronisasi offline, persetujuan, serta panel guru dan orang tua.
4. Mesin adaptif dan eksperimen pembanding, dengan ekspor analisis.

## Penyesuaian

Nama aplikasi, logo, dan warna aksen; bank soal dan topik lewat unggah konten; bawaan batas waktu harian dan jam tenang; ambang penguasaan pembuka level dan skor lulus; jumlah soal per level; apakah petunjuk dan bacakan soal aktif; apakah mesin adaptif hidup atau mati; serta bahasa antarmuka, semuanya lewat konfigurasi dan unggah konten.

## Status

Kerangka proyek terpasang: aplikasi Flutter (`app/`) dan backend FastAPI (`backend/`) dengan tes awal yang lulus, linting, dan CI. Fitur belum diimplementasikan. Build Android (APK) sejauh ini belum dibangun atau dijalankan di perangkat maupun emulator di repositori ini.

## Memulai

### Prasyarat

- Flutter 3.44+ (Dart 3.12+)
- Python 3.12+ dan [uv](https://docs.astral.sh/uv/)
- PostgreSQL belum diperlukan; kerangka belum memuat kode database

### 1. Backend (API)

```bash
cd backend
uv venv .venv
VIRTUAL_ENV=.venv uv sync --active
cp .env.example .env
.venv/bin/uvicorn belajarmain_api.main:app --reload     # http://127.0.0.1:8000  (cek kesehatan: /health)
```

### 2. Aplikasi

```bash
cd app
flutter pub get
flutter run                                              # butuh emulator atau perangkat Android
```

### Tes

```bash
cd backend && .venv/bin/ruff check . && .venv/bin/pytest
cd app && flutter analyze && flutter test
```

### Penerapan

Jalankan API di belakang reverse proxy dengan database PostgreSQL dan bangun rilis Android dengan `flutter build apk`. Kontainerisasi dibuat manual di VPS dan bukan bagian repositori ini.

## Penulis

**Rizky Eka Haryadi**  
[GitHub](https://github.com/Rizky28eka) · [LinkedIn](https://www.linkedin.com/in/rizky28eka/) · [Portfolio](https://heyeka.io)
