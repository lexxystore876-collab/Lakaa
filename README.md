# AutoClicker (Android)

Aplikasi auto clicker untuk HP Android: **merekam tap & swipe**, menampilkan **dot bulat kecil**
di layar, lalu bisa **diedit** (hapus aksi, ubah jeda, drag & drop urutan) dan **di-replay**.

- Menu mengambang (overlay di atas semua aplikasi, bisa digeser): 🔴 Rekam · ⏹ Stop · ▶ Replay · ✏️ Edit · ✕ Tutup
- Dot merah radius 4dp, muncul 350 ms lalu memudar; swipe digambar dengan garis trail
- Auto-save ke `/data/data/com.autoclicker/files/actions.json`
- Notifikasi foreground service saat rekam / replay aktif
- Kotlin, XML layout, Min SDK 24 (Android 7.0), Target SDK 34 (Android 14)

## Cara kerja singkat

- **Rekam**: layar ditutup overlay transparan yang menangkap sentuhan (diberi tint merah tipis sebagai penanda).
  Tap = sentuhan singkat tanpa gerakan berarti (< 10dp); swipe = sentuhan dengan gerakan. Setelah jari diangkat,
  gestur **diteruskan ke aplikasi di bawahnya** lewat Accessibility Service, jadi Anda tetap bisa memakai aplikasi
  seperti biasa selama merekam. Tanpa Accessibility, sentuhan hanya direkam (tidak sampai ke aplikasi).
- **Replay**: aksi dijalankan berurutan sesuai waktu aslinya dengan `AccessibilityService.dispatchGesture()`.

## Cara install APK

1. Unduh APK (lihat bagian *Download APK dari GitHub Actions* di bawah).
2. Aktifkan **Install unknown apps** (APK debug tidak lewat Play Store):
   - Android 8+: *Pengaturan → Aplikasi → Akses khusus → Instal aplikasi tidak dikenal* → pilih aplikasi yang
     Anda pakai untuk membuka APK (Chrome / File Manager) → izinkan.
   - Android 7: *Pengaturan → Keamanan → Sumber tidak dikenal*.
3. Buka file `app-debug.apk`, ketuk **Instal**.

## Cara aktifkan izin overlay

1. Buka AutoClicker → ketuk **Mulai (beri izin)**.
2. Android 13+: izinkan notifikasi bila diminta.
3. Di layar *Tampilkan di atas aplikasi lain* → aktifkan **AutoClicker**, lalu kembali.
4. Status di layar utama berubah menjadi ✅ Izin overlay: aktif.

## Cara aktifkan Accessibility Service

1. Ketuk **Aktifkan Accessibility** (membuka *Pengaturan → Aksesibilitas*).
2. Pilih **AutoClicker** (kadang di dalam *Aplikasi terinstal / Installed services*) → **aktifkan** → setujui.
3. **Android 13+ (APK dari luar Play Store):** jika tombol aktif berwarna abu-abu / muncul *"Pengaturan terbatas"*:
   *Pengaturan → Aplikasi → AutoClicker → ⋮ (menu titik tiga di kanan atas) → Izinkan pengaturan terbatas*,
   lalu ulangi langkah 1–2.
4. Status berubah menjadi ✅ Accessibility: aktif.

> Layanan ini hanya dipakai untuk mengirim tap/swipe. `canRetrieveWindowContent=false`, aplikasi tidak membaca isi layar.

## Cara pakai

1. Ketuk **Tampilkan Menu Mengambang**. Menu muncul di atas semua aplikasi; geser dengan menyeret area kosong/handle di atasnya.
2. Buka aplikasi yang ingin diotomatisasi, ketuk **🔴 Rekam**, lalu tap / swipe seperti biasa. Dot merah muncul
   di tiap tap; swipe menampilkan trail + dot kuning di ujungnya.
3. Ketuk **⏹ Stop**. Timeline editor terbuka:
   - Ketuk baris untuk memilih (bisa banyak) → **Hapus** atau **Ubah Jeda** (0–60000 ms)
   - Tahan lalu geser baris untuk mengubah urutan
   - **Simpan** atau **Batal**
4. Ketuk **▶ Replay**. Menu disembunyikan sebentar, lalu semua aksi diputar sesuai urutan dan timing.
   Hentikan lewat tombol **Stop** di notifikasi "Replay...".
5. **✏️ Edit** membuka timeline editor kapan saja. **✕ Tutup** menutup menu dan semua layanan.

Item timeline: `⏱ 0.50s  👆 Tap  (640, 512)` — angka detik adalah **jeda** sebelum aksi itu.

### Format data (`actions.json`)

```json
[
  {"t": 1200, "type": "tap",   "x": 640, "y": 512, "x2": 0,   "y2": 0,   "duration": 50},
  {"t": 2500, "type": "swipe", "x": 540, "y": 1600, "x2": 540, "y2": 600, "duration": 320}
]
```

## Build

Butuh JDK 17 dan Android SDK 34 (atau cukup buka di Android Studio).

```bash
./gradlew assembleDebug
```

APK: `app/build/outputs/apk/debug/app-debug.apk`

> **Catatan Gradle Wrapper:** file `gradle/wrapper/gradle-wrapper.jar` adalah file biner dan tidak ikut
> di paket ini. Buat dengan `gradle wrapper --gradle-version 8.7` (butuh Gradle terpasang) atau salin dari proyek
> Android lain. Membuka proyek di Android Studio tidak memerlukan jar tersebut. Workflow GitHub Actions membuatnya
> otomatis jika belum ada.

## Upload ke GitHub

```bash
cd AutoClicker
git init
git add .
git commit -m "Initial commit: AutoClicker Android v0.1.0"
git branch -M main
git remote add origin https://github.com/<username>/AutoClicker.git
git push -u origin main

# memicu build otomatis
git tag v0.1.0
git push origin v0.1.0
```

(Buat dulu repo kosong `AutoClicker` di github.com → **New repository**, tanpa README/LICENSE.)

## Download APK dari GitHub Actions

1. Buka repo → tab **Actions** → workflow **Build APK**.
2. Build otomatis jalan saat push tag `v*`, atau manual: **Run workflow** → pilih branch → **Run workflow**.
3. Setelah hijau ✅, klik run-nya → scroll ke **Artifacts** → unduh **AutoClicker-apk** (zip).
4. Ekstrak zip → `app-debug.apk` → pindahkan ke HP dan instal.

## Struktur project

```
AutoClicker/
├── .github/workflows/build.yml
├── app/
│   ├── build.gradle.kts
│   └── src/main/
│       ├── AndroidManifest.xml
│       ├── java/com/autoclicker/
│       │   ├── MainActivity.kt                    # izin & tombol awal
│       │   ├── FloatingMenuService.kt             # menu mengambang
│       │   ├── OverlayService.kt                  # dot/trail + penangkap sentuhan
│       │   ├── RecorderService.kt                 # klasifikasi tap/swipe + simpan
│       │   ├── ReplayerService.kt                 # replay berurutan
│       │   ├── AutoClickerAccessibilityService.kt # dispatchGesture
│       │   ├── Action.kt / ActionStorage.kt       # model & JSON
│       │   ├── NotificationHelper.kt              # notifikasi foreground
│       │   └── TimelineActivity.kt                # editor timeline
│       └── res/ (layout, drawable, values, xml)
├── build.gradle.kts / settings.gradle.kts / gradle.properties
├── gradle/wrapper/gradle-wrapper.properties, gradlew, gradlew.bat
├── .gitignore / LICENSE / README.md
```

## Keterbatasan & troubleshooting

- Aplikasi yang memblokir gestur/overlay (mis. layar dengan `FLAG_SECURE`, sebagian aplikasi perbankan/game
  dengan anti-cheat) bisa menolak tap hasil replay atau menyembunyikan overlay.
- Saat merekam, hanya **satu jari** yang dicatat; swipe diputar ulang sebagai garis lurus dengan durasi yang sama.
- Selama sepersekian detik setelah jari diangkat, sentuhan diteruskan ke aplikasi (bukan real-time); sentuhan baru
  pada jeda itu tidak terekam.
- Bila menu hilang sendiri di HP Xiaomi/Oppo/Vivo/Samsung: matikan optimasi baterai untuk AutoClicker dan
  izinkan "Autostart / berjalan di latar belakang".
- Replay dan rekam tidak bisa berjalan bersamaan.
- Gunakan hanya pada aplikasi/game yang mengizinkan otomatisasi input.

## Lisensi

MIT — lihat `LICENSE`.
