# AGENTS.md: Belajarmain

Ikuti aturan di `../../AGENTS.md`. Berkas ini hanya memuat yang khusus untuk produk ini dan tidak boleh bertentangan dengan aturan root.

## Model

Satu pemesan per instalasi, bukan multi-tenant. Penyesuaian oleh pemesan lewat konfigurasi (nama, logo, warna, isi).

## Aturan khusus produk

Belum ada. Tambahkan hanya setelah lingkup produk ditetapkan pemilik; jangan mengarang lingkup atau fitur.

## Struktur kode

- `app/`: aplikasi Flutter untuk siswa (Android).
- `backend/`: API FastAPI (paket `belajarmain_api`), dependensi lewat `uv`, tes `pytest`, lint `ruff`.

Perintah dan prasyarat ada di bagian Getting started pada `README.md`. Data anak minimum dan persetujuan orang tua adalah syarat, bukan fitur opsional.

## Pertanyaan terbuka

(Kosong. Tulis di sini bila ada keputusan produk atau keamanan yang tidak bisa dipastikan.)
