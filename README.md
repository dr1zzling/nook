# Nook

Sudut tenang untuk belajar. Timer fokus, pembatas aplikasi, dan suara latar — Android-first, Flutter + Kotlin + Supabase.

## Jalan cepat

```bash
flutter pub get
flutter run                      # mode lokal, tanpa backend
```

Mode lokal menyimpan semua data di perangkat (SharedPreferences). Tanpa `--dart-define`, layar welcome menampilkan tombol "Mulai tanpa akun".

### Dengan Supabase

```bash
flutter run --dart-define-from-file=dart_defines.json
```

`dart_defines.json` sudah berisi URL dan publishable key proyek. Kunci ini memang untuk klien, bukan service role key. Untuk proyek lain, ganti isinya atau pakai cara manual:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...
```

Skema ada di `supabase/migrations/` (jalankan berurutan `0001`–`0004` lewat SQL editor atau `supabase db push`). Tabel: `profiles`, `focus_sessions`, `study_tasks`, `user_settings`, `blocked_apps`, `subjects`, `recall_notes`, semua dengan RLS `auth.uid() = user_id`.

Riwayat sesi, mata pelajaran, dan jawaban active recall di-upsert ke cloud setelah login. Saat masuk di perangkat baru, data cloud digabungkan kembali ke penyimpanan lokal.

## Struktur

```
lib/
  app/           providers (Riverpod), router, shell, app
  core/          tema, warna, env, formatter, widget bersama, layanan notifikasi
  features/
    auth/        welcome, login/register/forgot
    onboarding/  3 layar perkenalan
    focus/       engine timer + UI ring + preset metode + active recall
    blocker/     MethodChannel + UI pemilihan aplikasi
    sounds/      generator WAV prosedural + player
    subjects/    CRUD mata pelajaran + chip pemilih
    recall/      model catatan active recall
    tasks/       CRUD tugas
    stats/       agregasi statistik + halaman
    settings/    setelan lengkap
    legal/       privasi & ketentuan in-app
    home/        dashboard
android/…/blocker/  AppBlockerChannel.kt, AppBlockerService.kt, BlockerPrefs.kt
```

## Metode fokus

| Metode | Fokus | Istirahat | Catatan |
| --- | --- | --- | --- |
| Pomodoro | 25m | 5m | 4 blok, istirahat panjang 15m |
| 52/17 | 52m | 17m | 3 blok |
| Flowtime | bebas | 5m | hitung naik, diakhiri manual |
| Deep Work | 90m | 20m | 2 blok |
| Custom | 5–180m | 1–60m | jumlah blok bebas |

Timer berjalan dengan timestamp absolut, jadi tutup app atau matikan layar tidak menggeser waktu. Notifikasi dijadwalkan di OS, bukan di Dart. Saat fase berganti, app memberi haptic dan audio fokus ikut berhenti/berbunyi lagi.

Di akhir sesi, layar ringkasan meminta **active recall**: tiga hal yang masih diingat tanpa membuka catatan. Jawaban disimpan lokal dan, bila login, ke tabel `recall_notes`.

Mata pelajaran bisa dikelola di Setelan → Mata pelajaran atau langsung dari layar Fokus. Sesi yang tercatat membawa nama mapel sehingga statistik bisa dipecah per mapel; target pomodoro harian ditampilkan di beranda.

## Pembatas aplikasi (Android)

Memakai `AccessibilityService` + overlay `TYPE_ACCESSIBILITY_OVERLAY`. Alur:

1. Setelan → Pembatas aplikasi → aktifkan izin aksesibilitas.
2. Pilih aplikasi yang dibatasi (atau yang selalu diizinkan).
3. Saat fase fokus berjalan, aplikasi itu tertahan overlay; saat istirahat otomatis lepas.

Telepon, kontak darurat, jam, dan alarm selalu diizinkan di level native, meskipun pengguna memasukkannya ke daftar blokir. Layar pembatas juga menampilkan panduan optimasi baterai (Unrestricted) agar proses tidak dimatikan pabrikan. Bila izin aksesibilitas dicabut di tengah sesi, sesi otomatis berhenti dan dicatat sebagai `permission_revoked`.

Izin yang dipakai: `QUERY_ALL_PACKAGES`, `BIND_ACCESSIBILITY_SERVICE`, `POST_NOTIFICATIONS`, `USE_EXACT_ALARM`.

**Kebijakan Play:** `QUERY_ALL_PACKAGES` dan `AccessibilityService` untuk pemblokiran butuh justifikasi saat rilis publik. Ini POC untuk MVP, bukan jaminan lolos review.

## Batasan yang disengaja

- Persistensi lokal JSON di SharedPreferences — cukup untuk volume MVP; ganti ke sqflite bila data melewati ~2k baris.
- Timer di Dart, bukan foreground service native. Notifikasi tetap terjadwal, tapi presisi sub-detik setelah app dibunuh bergantung pada OS.
- Audio disintesis prosedural (20 detik, loop) — tanpa aset, tanpa masalah lisensi; bukan katalog audio produksi.
- Sinkronisasi Supabase bersifat best effort; sumber kebenaran tetap perangkat. Merge dilakukan per id UUID, jadi sesi lama yang dibuat sebelum migrasi id tidak ikut terunggah.
- Google Sign-In dan crash reporting belum disiapkan karena butuh konfigurasi/kunci eksternal.

## Verifikasi

```bash
flutter analyze
flutter test
flutter build apk --debug
```

## Kredit

Font [Kanit](https://fonts.google.com/specimen/Kanit) (SIL Open Font License), dibundel di `assets/fonts/`.
