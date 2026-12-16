# Isolir Pelanggan OpenWrt

Menu LuCI **Isolir Pelanggan** untuk OpenWrt: pelanggan yang belum bayar dikelompokkan per rumah, dengan mode Aktif / Batasi / Isolir untuk semua perangkat rumah itu, limit speed per perangkat, dan tombol Kirim Pengingat WA per kelompok. Kelompok yang belum lunas diisolir otomatis 3 hari setelah jatuh tempo.

Dibuat untuk pengelola WiFi RT/RW Net yang melayani pelanggan rumahan dari satu router OpenWrt, tanpa server billing terpisah. Semua data tersimpan di router itu sendiri.

## Pembaruan v70

- **Ringkasan Pemakaian Kuota + Riwayat Total Global gaya vnStat** — header biru gelap, tabel rapat minim ruang kosong, kop judul beku saat scroll, garis pemisah kolom, angka Download/Upload/Total rata kanan, tanggal format tahun-bulan-hari, per jam tanggal yang sama ditulis sekali lalu jam saja rata tengah, tanpa kata berjalan/belum berjalan, periode kosong tampil 0, tampilan pertama riwayat langsung Per Jam, pas 1 layar pada browser 100% dan tetap konsisten saat zoom diperbesar.
- **Keterangan versi yang berjalan** tampil di judul menu, jadi langsung kelihatan versi berapa yang terpasang.
- **Logo Isolir + shortcut di barisan atas LuCI**, otomatis terpasang sesuai tema (Material, Argon, Bootstrap), termasuk saat memasang lewat file `.ipk`.
- **Live Trafik** — pemakaian hari ini saja dengan pemakaian bulan ini di dalam kurung, ranking semua perangkat per halaman 10 teratas langsung tampil saat Live Trafik dibuka, tabel rapi dan bisa digeser kanan-kiri.
- **Riwayat speedtest per halaman**, 1 halaman menampilkan 5 hasil.
- **Riwayat kuota per perangkat** format dan stylenya sama dengan ringkasan global, pas 1 layar, yang belum ada data tampil 0.
- **Daftar kelompok pelanggan dan Belum Dikelompokkan** tanpa geser kanan-kiri, pas selebar layar.
- Keterangan penjelasan panjang dihilangkan, tombol Lihat Riwayat dan Tutup Ranking berwarna hitam.
- Tombol **Reset Statistik** pindah ke Pengaturan & Backup, di atas Backup Export/Import. Keterangan Deteksi Perangkat Otomatis dihilangkan.
- Data tetap sama, dari satu database kanonis yang sama.

## Fitur utama

- **Kelompok per rumah** — satu rumah bisa punya banyak perangkat (HP, TV, laptop). Mode per kelompok: Aktif, Batasi, atau Isolir. Nama kelompok bebas, boleh kembar.
- **Jatuh tempo bulanan** tanggal 1–31, dengan tanda warna: merah hari ini/lewat, kuning 1–3 hari lagi. Tombol Tandai Lunas per periode bulan.
- **Isolir otomatis** 3 hari setelah jatuh tempo bila belum lunas, bisa dimatikan lewat saklar utama.
- **Halaman isolir** — perangkat terisolir diarahkan ke halaman pemberitahuan di router (port 8088). Alasan bisa Tagihan Bulanan atau Perbaikan Jaringan, dengan kolom catatan.
- **Pengingat WhatsApp** — nomor WA per kelompok, tombol Kirim Pengingat WA membuka wa.me dengan pesan sesuai mode dan jatuh tempo.
- **Limit speed per perangkat** lewat ikon gerigi: upload + download manual KB/s, 0 = unlimited, satu perangkat satu aturan, hapus aturan = full speed.
- **Global Limit** — batas speed untuk semua perangkat pada jam dan hari tertentu; perangkat beraturan gerigi memakai aturan per perangkatnya, dan ada pengecualian per perangkat.
- **Trafik Realtime** — pemakaian per perangkat diperbarui tiap detik, grafik 10 menit, dan spedometer Download/Upload.
- **Riwayat kuota** per jam, harian, bulanan, dan tahunan dari satu database yang sama, plus Ringkasan Pemakaian Kuota gaya vnStat.
- **Speedtest Ookla** dari panel, memakai engine resmi speedtest di router, dengan pilihan server manual dan riwayat hasil.
- **Deteksi perangkat baru otomatis** — perangkat baru masuk ke Belum Dikelompokkan untuk ditempatkan manual.
- **MAC adalah identitas** — bila IP perangkat berubah, IP terbaru mengikuti MAC yang sama secara otomatis, dengan catatan kecil di baris perangkat.
- **Backup Export/Import** seluruh data dalam satu file JSON (gabung atau timpa).
- **Ping** per perangkat dan per kelompok untuk cek koneksi pelanggan.
- Panel-panel mulai tertutup supaya menu tetap ringan dan cepat dibuka, termasuk dari HP lewat Tailscale.

## File di repository ini

| File | Untuk router |
|---|---|
| `isolir-x86-v70.ipk` | x86_64 (mis. mini PC Lenovo) — terbaru |
| `isolir-hg680p-v70.ipk` | aarch64_generic (mis. STB HG680P) — terbaru |
| `isolir-x86-v69.ipk` | x86_64 — versi sebelumnya |
| `isolir-hg680p-v69.ipk` | aarch64_generic — versi sebelumnya |

Kedua paket berisi data kosong: tanpa pelanggan, kelompok, perangkat, MAC, nomor WA, maupun limit. Riwayat kuota dan riwayat speedtest juga kosong.

## Cara pasang

1. **Backup dulu** data router kamu sebelum memasang.
2. Salin file `.ipk` yang sesuai arsitektur router ke router, lalu pasang dengan opkg:

   ```sh
   opkg install isolir-x86-v70.ipk
   ```

   Ganti nama file sesuai router kamu. Bila opkg menolak karena file bentrok, tambahkan `--force-overwrite`.
3. Buka LuCI → **Network → Isolir Pelanggan**. Bila menu tidak muncul, bersihkan cache LuCI lalu muat ulang halaman.
4. Kelompokkan perangkat per rumah, isi jatuh tempo dan nomor WA pelanggan, lalu tandai lunas untuk yang sudah bayar.

Catatan: memasang paket ini di router yang sudah punya data Isolir Pelanggan **tidak menghapus data lama**, karena file konfigurasi dipertahankan. Untuk memulai dari nol, gunakan menu Reset Seluruh Data di dalam Isolir Pelanggan.

Untuk menghapus: `opkg remove isolasi`.

## Speedtest

Panel Speedtest memakai engine resmi Ookla. Saat paket dipasang, bila router sudah punya `/usr/bin/speedtest`, file itu disalin menjadi milik Isolir Pelanggan, jadi menghapus speedtest bawaan terminal sesudahnya tidak mengganggu panel. Bila engine asli tidak ada di router, panel menampilkan keterangan error apa adanya.

## Dukung pengembang

Di dalam menu ada tab **Dukung Pengembang** bila kamu terbantu dan ingin mendukung pengembangan Isolir Pelanggan.

---

ARJANA WiFi — Isolir Pelanggan untuk OpenWrt.

## Tampilan

Screenshot berikut memakai data contoh.

### Terbaru v70 — Ringkasan Kuota gaya vnStat

![Ringkasan Kuota gaya vnStat v70](screenshots/06-ringkasan-kuota-v70.png)

### Terbaru v70 — Ranking Pemakaian

![Ranking pemakaian per halaman v70](screenshots/07-ranking-v70.png)

### Terbaru v70 — Live Trafik

![Live Trafik v70](screenshots/08-live-trafik-v70.png)

### Terbaru v70 — Logo dan Shortcut Bar Atas

![Logo dan shortcut bar atas v70](screenshots/09-logo-shortcut-v70.png)

### Halaman Utama

![Halaman Utama Isolir Pelanggan](screenshots/01-halaman-utama.png)

### Trafik Realtime

![Trafik Realtime dengan spedometer Download dan Upload](screenshots/02-trafik-realtime.png)

### Daftar Pelanggan per Rumah

![Daftar Pelanggan per Rumah dengan jatuh tempo dan status lunas](screenshots/03-daftar-pelanggan.png)

### Pengaturan & Backup

![Pengaturan dan Backup Isolir Pelanggan](screenshots/04-pengaturan-backup.png)

### Dukung Pengembang

![Tab Dukung Pengembang](screenshots/05-dukung-pengembang.png)
