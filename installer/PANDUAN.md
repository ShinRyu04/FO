# Panduan Singkat (Windows)

## 1. Extract

Extract **seluruh isi ZIP** ke folder tetap, misalnya `C:\fucking-opencode`.
Jangan hanya mengambil file `.exe`-nya.

Isi folder setelah extract:

```
fucking-opencode.exe
MULAI.cmd
PANDUAN.md
config.example.json
LICENSE
README-RELEASE.md
```

## 2. Jalankan

Double-klik `MULAI.cmd`. Jendela harus tetap terbuka dan menampilkan alamat
gateway. Tutup jendela atau tekan `Ctrl+C` untuk berhenti.

> Kalau SmartScreen muncul: More info → Run anyway.
> `MULAI.cmd` otomatis menjalankan `Unblock-File` untuk `.exe`.

## 3. Cek jalan atau tidak

Buka `http://127.0.0.1:20134/health` di browser; harus membalas
`{"status":"ok",...}`. Daftar model ada di
`http://127.0.0.1:20134/v1/models`.

Lewat cmd:

```bat
curl -s http://127.0.0.1:20134/health
```

## 4. Sambungkan ke client

Base URL:

```
http://127.0.0.1:20134/v1
```

Panel: `http://127.0.0.1:20134/`. API key opsional: atur dari panel atau lewat
`FUCKING_OPENCODE_API_KEYS`; jika belum diatur, endpoint inference terbuka di
loopback. Nama model bisa berubah, jadi ambil dari `/v1/models`.

## 5. Masalah umum

| Gejala | Solusi |
| --- | --- |
| Double-klik exe, jendela langsung hilang | Jalankan lewat `MULAI.cmd` yang menampilkan error lalu `pause` |
| `EADDRINUSE` / port terpakai | Instance lama masih jalan: tutup jendelanya, atau ganti `PORT` di `MULAI.cmd` |
| Antivirus menghapus exe | Tambahkan exclusion, extract ulang |
| `429 FreeUsageLimitError` | Kuota gratis upstream habis: tunggu lalu coba lagi, turunkan concurrency |
| `413 prompt_budget_exceeded` | Prompt terlalu besar; turunkan `MAX_PROMPT_TOKENS` |
| Daftar model kosong | Upstream belum bisa dihubungi: tunggu sebentar lalu refresh atau restart |

## 6. State dan log

Config, key, usage, dan log ada di `%USERPROFILE%\.fucking-opencode\`:

- `config.json` — konfigurasi runtime
- `settings.json` — API key dan panel password
- `models.json` — daftar model hasil discovery terakhir
- `run.log` — output launcher Windows

## 7. Port dan keamanan

`MULAI.cmd` memakai `HOST=127.0.0.1`, hanya bisa diakses dari PC itu. Kalau mau
diakses dari LAN, ubah ke `0.0.0.0` dan atur panel password terlebih dahulu.
