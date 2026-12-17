# Kyy AI (v3.0 — Liquid Glass & Animated Themes Edition)

Aplikasi pencatat keuangan offline berbasis Flutter + `sqflite` dengan **Gemini AI**, antarmuka **Liquid Glass**, **8 tema unik dengan animasi bergerak berbeda**, serta **menu kontrol animasi lengkap di Pengaturan**.

## Kontrol Animasi Lengkap di Pengaturan
- **Live Mini Preview** untuk melihat perubahan tema, kecepatan, ikon, dan mode gerak secara langsung
- **Toggle Terpisah**: Animasi Wallpaper 60 FPS & Ikon/Partikel Bergerak
- **Kecepatan Animasi**: Slider `0.4x – 2.5x` + tombol cepat (`Pelan 0.5x`, `Normal 1.0x`, `Cepat 1.6x`, `Turbo 2.2x`)
- **Jumlah Ikon Bergerak**: Slider `2 – 16` ikon
- **Transparansi Ikon**: Slider `6% – 40%`
- **6 Gaya Gerak Ikon**: *Ikuti Tema (Otomatis)*, *Melayang Bebas*, *Jatuh Diagonal*, *Naik Mengapung*, *Orbit Melingkar*, *Memantul Halus*
- **Efek Liquid Glass**: Toggle ON/OFF + Slider tingkat blur kaca (`6 – 28 px`)
- **8 Efek Transisi Halaman**: Toggle ON/OFF + Picker 8 gaya (*Kaca Cair, Cyber Glitch, Anime Slash, Fade Halus, Zoom Pulse, Geser Samping, Naik Halus, Flip 3D*)
- **Reset Animasi** ke bawaan tema aktif

## 8 Tema Bawaan (Wallpaper, Animasi & Ikon Unik)
1. **Liquid Glass** — Aurora & gelembung refraksi melayang
2. **Klasik** — Geometri emerald-emas & crest berputar orbit
3. **Cyber** — Grid pulse, dual scanline laser & hujan ikon neon
4. **Fullcolor** — Bokeh spektrum, pita konfeti & ikon memantul
5. **Doraemon** — Awan biru-putih bergerak & lonceng emas berayun
6. **Naylong** — Ombak hangat ganda & gelembung/bintang naik
7. **Bubu Dudu** — Halo pastel lembut & hati naik mengapung
8. **Anime** — Bulan sabit, diagonal speedline & hujan kelopak sakura

## Cara Build APK di GitHub Actions
1. Upload seluruh isi ZIP ini ke repositori GitHub kamu (branch `main`).
2. Buka **Settings -> Secrets and variables -> Actions -> New repository secret**, buat secret `GEMINI_API_KEY`.
3. Buka tab **Actions** -> jalankan **Build Kyy AI APK**.
4. Unduh APK dari **Artifacts -> Kyy-AI-v3-release**.
