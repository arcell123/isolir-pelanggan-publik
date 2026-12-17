# Isolir Pelanggan OpenWrt

Menu LuCI **Isolir Pelanggan** untuk OpenWrt: pelanggan yang belum bayar dikelompokkan per rumah, dengan mode Aktif / Batasi / Isolir untuk semua perangkat rumah itu, limit speed per perangkat, dan tombol Kirim Pengingat WA per kelompok. Kelompok yang belum lunas diisolir otomatis 3 hari setelah jatuh tempo.

Dibuat untuk pengelola WiFi RT/RW Net yang melayani pelanggan rumahan dari satu router OpenWrt, tanpa server billing terpisah. Semua data tersimpan di router itu sendiri.

## Pembaruan v72

- **Filter kelompok Trafik Realtime diperbaiki** — memilih kelompok di Trafik Realtime kini benar-benar hanya menampilkan perangkat kelompok itu. Sebelumnya keterangan jumlahnya sudah benar, tetapi semua baris tetap tampil karena gaya tabel menimpa baris tersaring. Pencarian nama/IP/kelompok dan filter kelompok bekerja bersama, pilihan Semua kelompok menampilkan semua, dan keterangan jumlah cocok dengan baris yang tampil.
- **Keterangan versi v72** tampil di judul menu.

## Pembaruan v71

- **Trafik LAN br-lan masuk otomatis ke Total Global** — trafik keseluruhan interface **br-lan** (seperti vnStat) dijumlahkan otomatis ke semua lini Ringkasan Pemakaian Kuota dan Riwayat Total Global, jadi totalnya cocok dengan vnStat. Tampilan utama bersih tanpa tulisan br-lan; riwayat per pelanggan tetap bersih, tidak tercampur. Hitungan mulai sejak fitur ini pertama terpasang, tanpa mengubah riwayat lama.
- **Sub menu khusus br-lan** — di pilihan periode Riwayat Total Global, sesudah **Per Tahun** ada pilihan **br-lan** berisi rekap khusus sisa trafik br-lan saja dalam 2 tabel: **Per Hari** tanggal 1 sampai akhir bulan ini dengan **Sub Total** di bawahnya, dan **Per Bulan** 12 bulan dengan **Sub Total** di bawahnya (sekaligus total 1 tahun).
- **Update Otomatis jalan di latar belakang tanpa timeout** — unduhan `.ipk` dan pemasangan opkg tidak lagi ditahan dalam satu permintaan browser, jadi tidak gagal "XHR request timed out" di koneksi lambat. Prosesnya berjalan di latar belakang router, panel menampilkan statusnya (memeriksa, mengunduh, memverifikasi SHA-256, memasang) sampai selesai atau gagal beserta sebabnya; data pelanggan tetap utuh, dan bila gagal versi lama tetap jalan.
- **Dukungan kernel universal** — satu paket per arsitektur untuk berbagai kernel OpenWrt. Saat aturan dipasang, Isolir Pelanggan mendeteksi kemampuan kernel router dan memilih jalur terbaik otomatis: counter download lewat chain egress netdev bila didukung, cadangan bridge/inet bila kernel menolak egress (mis. kernel Mutiara-Wrt), dan degradasi jujur ke inet ingress/prerouting bila netdev sama sekali tidak ada. Hitungan per perangkat dua arah, isolir, limit, Global Limit, dan redirect halaman tetap bekerja; mode kernel yang dipakai dilaporkan di `isolir status`. Tidak perlu paket berbeda per kernel.
- **Periksa Update mendeteksi isi paket berbeda** — bila isi `.ipk` diperbarui walau nomor versinya sama, Periksa Update tetap menawarkannya sebagai **pembaruan isi** (bukan dijawab sudah terbaru). Isolir menyimpan penanda digest paket yang terpasang dan membandingkannya dengan digest Release GitHub, ditambah sidik isi file kunci; isi sama dijawab sudah terbaru, termasuk pasang manual/installer langsung tanpa penanda digest bila sidik isinya cocok, di x86_64 maupun aarch64_generic. Update Otomatis memasang ulang isi terverifikasi itu dengan data pelanggan tetap utuh.
- **Keterangan versi v71** tampil di judul menu.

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
- **Periksa Update + Update Otomatis dari GitHub** — label kecil merah Periksa Update di sebelah keterangan versi, mirip Bandix. Router mengecek Release terbaru hanya saat tombol ditekan, tanpa polling. Bila ada versi baru, tombol Update Otomatis mengunduh `.ipk` sesuai arsitektur router, memverifikasi SHA-256, lalu memasangnya dengan opkg; data pelanggan tetap utuh, dan bila unduhan atau pemasangan gagal update dibatalkan dan versi lama tetap jalan.
- **Speedtest tiga sumber jalan di router** — pilihan Sumber Speedtest: **Ookla**, **Google M-Lab**, dan **LibreSpeed**, selalu terlihat walau panel tertutup. Semuanya mengukur dari router, bukan dari HP, dengan gauge, tombol Tes Lagi sesudah selesai, dan riwayat hasil. Hasil Google M-Lab dipublikasikan terbuka oleh Measurement Lab termasuk alamat IP. Server publik LibreSpeed terdekat bisa jauh, jadi hasilnya bisa jauh lebih rendah dari Ookla/M-Lab.
- **Riwayat speedtest berkelompok per sumber** — kelompok Ookla, Google M-Lab, dan LibreSpeed terpisah, masing-masing per halaman 5 hasil.
- **Live Trafik + Ranking bisa pinch zoom in/out**, geser kanan-kiri, dan kolom nama perangkat beku di kiri (di Ranking nomor + nama), latar kolom beku natural mengikuti tema terang/gelap. Mode desktop fungsinya sama seperti mode HP.
- **Tabel kuota pas selebar layar** pada browser 100% mode HP: legenda Download tidak terpotong, bar Upload/Download rapi di dalam kolomnya.
- Perbaikan tampilan tema Argon mode desktop: sidebar tidak lagi menimpa isi menu Isolir Pelanggan saat pertama dibuka.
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
- **Speedtest tiga sumber** dari panel, semuanya jalan di router: Ookla (engine resmi, pilihan server manual), Google M-Lab (klien resmi ndt7-client), dan LibreSpeed (klien resmi librespeed-cli), dengan riwayat hasil berkelompok per sumber.
- **Periksa Update + Update Otomatis** dari Release GitHub, sekali klik, data pelanggan tetap utuh.
- **Deteksi perangkat baru otomatis** — perangkat baru masuk ke Belum Dikelompokkan untuk ditempatkan manual.
- **MAC adalah identitas** — bila IP perangkat berubah, IP terbaru mengikuti MAC yang sama secara otomatis, dengan catatan kecil di baris perangkat.
- **Backup Export/Import** seluruh data dalam satu file JSON (gabung atau timpa).
- **Ping** per perangkat dan per kelompok untuk cek koneksi pelanggan.
- Panel-panel mulai tertutup supaya menu tetap ringan dan cepat dibuka, termasuk dari HP lewat Tailscale.

## File di repository ini

| File | Untuk router |
|---|---|
| `install.sh` | Installer dari terminal, otomatis sesuai arsitektur router |
| `isolir-x86-v72.ipk` | x86_64 (mis. mini PC Lenovo) — terbaru |
| `isolir-hg680p-v72.ipk` | aarch64_generic (mis. STB HG680P) — terbaru |
| `isolir-x86-v71.ipk` | x86_64 — versi sebelumnya |
| `isolir-hg680p-v71.ipk` | aarch64_generic — versi sebelumnya |

Kedua paket berisi data kosong: tanpa pelanggan, kelompok, perangkat, MAC, nomor WA, maupun limit. Riwayat kuota dan riwayat speedtest juga kosong.

## Instalasi dari Terminal (otomatis sesuai arsitektur)

Cara paling mudah: jalankan satu perintah di terminal OpenWrt (SSH). **Arsitektur router terdeteksi otomatis** dan file `.ipk` yang cocok dipilih sendiri — kamu tidak perlu memilih manual antara x86_64 dan aarch64_generic (STB HG680P). Installer mengambil Release terbaru dari GitHub, memverifikasi SHA-256, lalu memasangnya dengan opkg. Data pelanggan tetap utuh.

Setiap perintah di bawah ini ada di kotak kodenya sendiri: ketuk atau arahkan kursor ke pojok kanan atas kotak perintah, lalu ketuk **tombol salin** yang muncul di sana — perintah tersalin bersih dan siap ditempel di terminal.

Install (tanpa argumen tampil menu pilihan; di terminal non-interaktif langsung install):

```sh
wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh
```

Perintah langsung tanpa menu:

Install:

```sh
wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh -s install
```

Update ke Release terbaru, data pelanggan utuh:

```sh
wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh -s update
```

Reinstall (uninstall lalu install lagi):

```sh
wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh -s reinstall
```

Uninstall (data konfigurasi tidak dihapus paksa):

```sh
wget -O - https://raw.githubusercontent.com/arcell123/isolir-pelanggan-publik/main/install.sh | sh -s uninstall
```

Sesudah selesai, tutup tab LuCI lalu buka lagi, masuk ke **Network → Isolir Pelanggan**.

Catatan: bila `wget` di router gagal karena sertifikat TLS (paket ca-bundle tidak terpasang), tambahkan `--no-check-certificate` pada perintah wget di atas; file `.ipk` tetap diverifikasi SHA-256 terhadap digest GitHub oleh installer. Arsitektur selain x86_64 dan aarch64_generic belum ada paketnya, installer akan berhenti dengan keterangan jujur.

## Cara pasang manual

1. **Backup dulu** data router kamu sebelum memasang.
2. Salin file `.ipk` yang sesuai arsitektur router ke router, lalu pasang dengan opkg:

   ```sh
   opkg install isolir-x86-v72.ipk
   ```

   Ganti nama file sesuai router kamu. Bila opkg menolak karena file bentrok, tambahkan `--force-overwrite`.
3. Buka LuCI → **Network → Isolir Pelanggan**. Bila menu tidak muncul, bersihkan cache LuCI lalu muat ulang halaman.
4. Kelompokkan perangkat per rumah, isi jatuh tempo dan nomor WA pelanggan, lalu tandai lunas untuk yang sudah bayar.

Catatan: memasang paket ini di router yang sudah punya data Isolir Pelanggan **tidak menghapus data lama**, karena file konfigurasi dipertahankan. Untuk memulai dari nol, gunakan menu Reset Seluruh Data di dalam Isolir Pelanggan.

Untuk menghapus:

```sh
opkg remove isolasi
```

## Speedtest

Panel Speedtest punya tiga sumber yang semuanya jalan di router:

- **Ookla** — memakai engine resmi Ookla. Saat paket dipasang, bila router sudah punya `/usr/bin/speedtest`, file itu disalin menjadi milik Isolir Pelanggan, jadi menghapus speedtest bawaan terminal sesudahnya tidak mengganggu panel. Bila engine asli tidak ada di router, panel menampilkan keterangan error apa adanya.
- **Google M-Lab** — memakai klien resmi Measurement Lab ndt7-client yang sudah termasuk di paket sesuai arsitektur router. Server dipilih otomatis yang terdekat. Hasil pengujian dipublikasikan terbuka oleh Measurement Lab, termasuk alamat IP.
- **LibreSpeed** — memakai klien resmi librespeed-cli yang sudah termasuk di paket sesuai arsitektur router. Server publik terdekat dipilih otomatis; server itu bisa jauh dari lokasi kamu, jadi hasilnya bisa jauh lebih rendah dari Ookla dan Google M-Lab.

Riwayat hasil speedtest dikelompokkan terpisah per sumber, per halaman 5 hasil.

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
