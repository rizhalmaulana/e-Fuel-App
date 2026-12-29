# Panduan Pengguna Aplikasi E-Fuel Mobile

**Perusahaan:** PT Teladan Prima Agro  
**Aplikasi:** E-Fuel Mobile (Pengelolaan Solar Kebun)  
**Pengguna:** Kepala Gudang, Kasie, & Manager  
**Cakupan Menu:** Masuk Aplikasi, Penerimaan Solar, Pengeluaran Solar (Reguler, Input Manual, Alat Berat Baby Tank, Pengembalian Sisa, & Pembuatan E-BPB), Persetujuan Dokumen, serta Laporan.

---

## Ringkasan Menu Aplikasi

| Menu | Pengguna | Kegunaan & Hal Penting |
| :--- | :--- | :--- |
| **1. Masuk & Halaman Utama** | Semua Pengguna | Masuk akun, pilih Unit & Lokasi Tangki, cek stok solar, dan buka menu utama. Pastikan sinyal internet aktif saat pertama kali masuk. |
| **2. Penerimaan Solar** | Kepala Gudang | Catat surat jalan (PO/SPB), ambil 3 foto, cek tera & segel, ukur tangki sebelum & sesudah bongkar, lalu tanda tangan BAST. |
| **3.1 Pengeluaran Reguler** | Kepala Gudang | Catat pengisian solar kendaraan lewat dispenser (2 tahap + 3 foto). Selisih KM dan perkiraan liter dihitung otomatis. |
| **3.2 Input Manual** | Kepala Gudang | Catat pengeluaran solar langsung dalam 1 layar lengkap dengan pilihan tanggal transaksi. |
| **3.3 Alat Berat (Baby Tank)** | Kepala Gudang | Ambil solar pakai Baby Tank -> isi ke Alat Berat di lapangan (bisa tanpa sinyal) -> kirim data. Jika ada sisa solar, wajib dikembalikan dulu ke gudang. |
| **3.4 Pembuatan E-BPB** | Kepala Gudang | Rekap pengeluaran harian & tanda tangan. **Wajib dikerjakan berurutan dari tanggal paling lama** (tanggal hari ini bisa dibuat bila semua tanggal sebelumnya sudah selesai). |
| **4. Persetujuan Dokumen** | Kasie & Manager | Periksa rincian, beri catatan, dan tanda tangan untuk **BAST Penerimaan** & **E-BPB**. Dokumen PDF otomatis terbuka setelah disetujui Manager. |
| **5. Menu Laporan** | Semua Pengguna | Melihat riwayat Penerimaan & Pengeluaran solar sesuai tanggal yang dipilih. |

---

## Bagian 1 — Masuk Aplikasi & Halaman Utama

**Alur:** `Isi Username & Password` -> `Tekan Login` -> `Pilih Unit & Lokasi Tangki` -> `Siap Digunakan`

- **Masuk Akun:** Ketik *Username* dan *Password*, lalu tekan **Login** (pastikan HP terhubung internet saat pertama kali masuk).
- **Bagian Atas Layar:** Menampilkan nama pengguna, pilihan **Unit** (`LKE`), tombol **Notifikasi**, dan lingkaran inisial nama untuk melihat profil atau **Keluar** akun.
- **Info Stok & Menu:** Menampilkan total stok solar di lokasi tangki terpilih (`SLKE01`). Tarik layar ke bawah untuk memperbarui angka stok. Di bawahnya terdapat **MENU UTAMA** serta daftar transaksi tertunda (**DRAFT TRANSAKSI**) atau dokumen yang menunggu persetujuan (**PROSES APPROVAL**).

| 1. Halaman Masuk | 2. Halaman Utama | 3. Cari Transaksi Tertunda | 4. Menu Profil & Keluar |
| :---: | :---: | :---: | :---: |
| ![Login](images/penerimaan/01_login.png) | ![Home](images/penerimaan/03_home_dashboard.png) | ![Cari Draft](images/penerimaan/04_home_filter_draft.png) | ![Profil](images/pengembalian_laporan/12_home_profil_dialog.png) |

---

## Bagian 2 — Penerimaan Solar (Kepala Gudang)

**Alur:** `Isi Data Pengiriman` -> `Ambil 3 Foto` -> `Cek Tera & Segel` -> `Ukur Tangki Awal` -> `Isi Solar` -> `Ukur Tangki Akhir` -> `Tanda Tangan BAST`

### 2.1 Isi Data Pengiriman, Foto, & Cek Tera/Segel
1. Di Halaman Utama, pilih lokasi tangki -> buka tab **Penerimaan** -> ketuk ikon **Penerimaan**.
2. **Data Pengiriman:** Isi *No. PO*, *No. DO* (maks. 10 angka), *Jumlah Liter*, *Density*, *Suhu*, *No. Polisi*, *Nama Sopir*, dan *Kapasitas Tangki Mobil* -> tekan **Selanjutnya**.
3. **Ambil 3 Foto:** Foto langsung dengan kamera HP (*Dokumen SPB*, *Tampak Depan Mobil*, dan *Tampak Samping Mobil*) -> tekan **Selanjutnya**.
4. **Cek Tera & Segel:** Isi *Tinggi Tera SPB*, *Hasil Ukur Mobil*, *Nilai Kepekaan* (selisih dihitung otomatis), nomor *Segel Atas/Bawah*, dan *Kondisi Segel* -> tekan **Lanjut Pengukuran**.

| 1. Data Pengiriman | 2. Data Mobil & Sopir | 3. Ambil Foto Langsung | 4. 3 Foto Terisi | 5. Cek Tera & Segel |
| :---: | :---: | :---: | :---: | :---: |
| ![SPB](images/penerimaan/06_penerimaan_step1_pengiriman.png) | ![Unit](images/penerimaan/07_penerimaan_step1_unit_pengangkut.png) | ![Kamera](images/penerimaan/09_penerimaan_step2_kamera.png) | ![Foto](images/penerimaan/10_penerimaan_step2_foto_spb_terisi.png) | ![Tera](images/penerimaan/12_penerimaan_step3_tera_terisi.png) |

### 2.2 Ukur Tangki Awal (Sounding), Bongkar Solar, & Ukur Tangki Akhir
1. **Ukur Sebelum Isi:** Masukkan *Tinggi (mm)* hasil sounding tiap tangki (jumlah liter muncul otomatis) -> tekan **Submit** -> pilih **Submit**.
2. **Saat Pengisian:** Nomor BAST otomatis terbuat (`E031-1-26-12-0964`). Jika pembongkaran masih lama, tekan tombol kembali (`<`) untuk menyimpan sementara ke **Draft Transaksi**. Jika bongkar sudah selesai, tekan **Selesai Pengisian** -> **Selesai**.
3. **Ukur Setelah Isi:** Masukkan *Tinggi (mm)* terbaru tiap tangki (tambahan liter muncul otomatis) -> tekan **Lanjut Verifikasi**.

| 1. Ukur Tangki Awal | 2. Konfirmasi Ukur | 3. Proses Pengisian | 4. Simpan Sementara | 5. Ukur Tangki Akhir |
| :---: | :---: | :---: | :---: | :---: |
| ![Sebelum](images/penerimaan/15_penerimaan_sounding_sebelum_terisi.png) | ![Konfirmasi](images/penerimaan/16_penerimaan_sounding_sebelum_konfirmasi.png) | ![Proses](images/penerimaan/17_penerimaan_proses_pengisian.png) | ![Tunda](images/penerimaan/18_penerimaan_proses_pengisian_tunda_dialog.png) | ![Setelah](images/penerimaan/21_penerimaan_sounding_setelah_terisi.png) |

### 2.3 Periksa Ringkasan & Tanda Tangan BAST (3 Pihak)
1. Periksa **Perbandingan Volume Mobil vs Tangki Kebun** lalu cek **Ringkasan BAST** (tekan *Edit* jika perlu perbaiki data, atau **Lanjut**).
2. Lengkapi **3 tanda tangan** secara berurutan: **Bagian Gudang** (+ catatan), **Sopir/Supplier**, dan **Security** (+ nama Security) -> tekan **Submit Verifikasi** -> **Ya, Submit**. Dokumen otomatis masuk ke **Kasie** untuk disetujui.

| 1. Cek Perbandingan | 2. Cek Ringkasan | 3. TTD Gudang | 4. TTD Security | 5. Kirim BAST |
| :---: | :---: | :---: | :---: | :---: |
| ![BAST 1](images/penerimaan/23_penerimaan_bast_step1_perbandingan.png) | ![BAST 2](images/penerimaan/24_penerimaan_bast_step2_ringkasan_atas.png) | ![BAST 3](images/penerimaan/28_penerimaan_bast_step3_ttd_gudang_terisi.png) | ![BAST 4](images/penerimaan/32_penerimaan_bast_step4_ttd_security_terisi.png) | ![Submit](images/penerimaan/33_penerimaan_bast_konfirmasi_submit.png) |

---

## Bagian 3 — Pengeluaran Solar (Kepala Gudang)

Pada **MENU UTAMA -> Tab Pengeluaran** tersedia 4 menu:
- **Pengeluaran:** Pengisian solar kendaraan di dispenser (2 tahap + foto) atau pengambilan solar pakai *Baby Tank* untuk Alat Berat.
- **Transfer:** Pencatatan isi solar dari *Baby Tank* ke Alat Berat di lapangan (bisa diisi walau tanpa sinyal internet).
- **Input Manual:** Pencatatan pengeluaran langsung dalam 1 layar dengan pilihan tanggal transaksi.
- **E-BPB:** Rekap pengeluaran solar harian untuk diajukan ke Kasie dan Manager.

### 3.1 Pengeluaran Reguler (Lewat Dispenser — 2 Tahap)
**Alur:** `Pilih Kendaraan` -> `Isi KM & Rasio` -> `Foto Odometer` -> `Isi Solar & 2 Foto` -> `Simpan`
1. Buka menu **Pengeluaran** -> pilih *Jenis* dan *Kategori*, lalu cari dan pilih **Nama Unit** (contoh: `DT 02`; nomor polisi & No. IO terisi otomatis).
2. Isi *KM Saat Ini*, *Rasio*, *Nama Sopir*, dan ambil *Foto Odometer* -> tekan **Proses** -> **Submit**.
3. Pada layar **Pengisian Solar**, masukkan jumlah liter yang diisi (*Aktual*), ambil **Foto Meter Dispenser** & **Foto Bersama Sopir** -> tekan **Submit Data** -> **Ya, Submit**.

| 1. Cari & Pilih Unit | 2. Isi KM & Rasio | 3. Sopir & Foto Odo | 4. Isi Liter & 2 Foto | 5. Konfirmasi Simpan |
| :---: | :---: | :---: | :---: | :---: |
| ![Cari](images/pengeluaran/04_pengeluaran_cari_unit_utama.png) | ![KM](images/pengeluaran/06_pengeluaran_data_km_terisi.png) | ![Odo](images/pengeluaran/08_pengeluaran_identitas_foto_terisi.png) | ![Isi](images/pengeluaran/13_pengeluaran_pengisian_terisi.png) | ![Conf](images/pengeluaran/14_pengeluaran_pengisian_konfirmasi.png) |

### 3.2 Input Manual (Catat Langsung 1 Layar)
Digunakan untuk mencatat pengeluaran langsung dalam **1 layar** tanpa lewat layar dispenser, serta bisa memilih **Tanggal Transaksi**.
1. Buka menu **Input Manual** -> pilih *Tanggal Transaksi*, *Jenis*, *Kategori*, dan **Nama Unit** (contoh: `DT 03`).
2. Isi *KM Saat Ini*, *Rasio*, *Aktual Liter*, *Nama Sopir*, dan *Keterangan* -> tekan **Submit Data** -> **Submit**.

| 1. Pilih Tanggal & Unit | 2. Isi KM & Liter Solar | 3. Nama Sopir & Catatan | 4. Konfirmasi Simpan |
| :---: | :---: | :---: | :---: |
| ![Manual 1](images/pengeluaran/17_input_manual_unit_terpilih.png) | ![Manual 2](images/pengeluaran/18_input_manual_km_solar_terisi.png) | ![Manual 3](images/pengeluaran/19_input_manual_identitas_terisi.png) | ![Manual 4](images/pengeluaran/20_input_manual_konfirmasi.png) |

### 3.3 Alur Alat Berat (Baby Tank): Ambil Solar -> Transfer -> Kembalikan Sisa
**Alur:** `1. Ambil Solar pakai Baby Tank` -> `2. Isi ke Alat Berat & Kirim Data` -> `3. Ada Sisa? Kembalikan ke Gudang` -> `4. Siap Buat E-BPB`

- **Ada Sisa (> 0 Ltr):** Transaksi otomatis muncul di menu **Pengembalian** (*Tab Penerimaan -> Pengembalian*). Wajib diselesaikan dulu agar masuk ke daftar E-BPB.
- **Habis (0 Ltr):** Tidak perlu pengembalian. Transaksi langsung selesai dan siap dibuatkan E-BPB.

#### Tahap A — Ambil Solar Baby Tank & Transfer di Lapangan
1. Di menu **Pengeluaran**, pilih unit **Alat Berat** (`EXCA PC 320 LONG ARM 01`), centang **Pakai Baby Tank?**, lalu selesaikan pengambilan (`50.0 Ltr`) + **Foto Baby Tank**.
2. Saat di lapangan, buka menu **Transfer** -> tab **Daftar Alat Berat** -> tekan **Proses** -> ambil **Foto Odometer Alat Berat** -> tekan **Proses Transfer Solar**.
3. Isi *HM Saat Ini*, *Rasio*, dan jumlah **Aktual Pengisian** (contoh: `35.5 Ltr`, maka **Sisa Solar** otomatis `+14.50 Ltr`), lalu ambil **2 foto wajib** -> tekan **Submit** -> **Ya, Simpan**.
4. Data aman tersimpan di HP pada tab **Menunggu Upload** (tetap bisa diisi walau tidak ada sinyal). Begitu mendapat sinyal internet, tekan **Upload Semua** -> konfirmasi kirim.

| A1. Centang Pakai Baby Tank | A2. Daftar Alat Berat | A3. Foto Odometer AB | A4. Isi Aktual, Sisa & 2 Foto | A5. Daftar Menunggu Upload | A6. Kirim Data (Upload Semua) |
| :---: | :---: | :---: | :---: | :---: | :---: |
| ![BT](images/pengeluaran/22_pengeluaran_ab_babytank.png) | ![List](images/pengeluaran/24_transfer_daftar_alat_berat.png) | ![Odo](images/pengeluaran/28_transfer_proses_foto_terisi.png) | ![Sisa](images/pengeluaran/31_transfer_konfirmasi_terisi.png) | ![Wait](images/pengeluaran/33_transfer_menunggu_upload.png) | ![Up](images/pengeluaran/34_transfer_konfirmasi_upload.png) |

#### Tahap B — Pengembalian Sisa Solar *(Khusus Jika Ada Sisa > 0 Liter)*
1. Kembali ke gudang, buka **Tab Penerimaan -> Pengembalian**. Transaksi yang masih punya sisa otomatis muncul (contoh: diambil `50.0 Ltr`, terpakai `35.5 Ltr`, sisa `14.5 Ltr`).
2. Tekan **Proses** -> periksa rincian -> ambil **Foto Pengembalian Solar** -> tulis *Keterangan* bila perlu -> tekan **Submit Pengembalian** -> **Ya, Submit**. Jumlah solar yang benar-benar terpakai (`35.5 Ltr`) otomatis masuk ke daftar E-BPB.

| B1. Daftar Pengembalian | B2. Rincian Sisa Solar | B3. Foto & Keterangan | B4. Konfirmasi Simpan | B5. Pengembalian Selesai |
| :---: | :---: | :---: | :---: | :---: |
| ![P1](images/pengembalian_laporan/01_pengembalian_daftar.png) | ![P2](images/pengembalian_laporan/02_pengembalian_detail.png) | ![P3](images/pengembalian_laporan/03_pengembalian_lampiran_terisi.png) | ![P4](images/pengembalian_laporan/04_pengembalian_konfirmasi.png) | ![P5](images/pengembalian_laporan/05_pengembalian_selesai.png) |

### 3.4 Pembuatan E-BPB (Rekap Pengeluaran Harian)

> **Perhatian Saat Membuat E-BPB:**
> 1. **Wajib berurutan dari tanggal paling lama:** Jika masih ada pengeluaran di hari-hari sebelumnya yang belum dibuatkan E-BPB, selesaikan dulu tanggal yang bertanda **`Terlama`**. Tanggal lebih baru belum bisa diproses sebelum tanggal lama selesai.
> 2. **Tanggal hari ini boleh diproses bila tanggal sebelumnya beres:** Selama seluruh transaksi tanggal sebelumnya sudah disubmit, E-BPB untuk tanggal hari ini langsung bisa dibuat.

**Alur:** `Pilih Tanggal Terlama` -> `Cek Daftar Pengeluaran` -> `Tanda Tangan` -> `Kirim E-BPB`
1. Buka menu **E-BPB** -> ketuk tombol **Tanggal** di kanan atas untuk melihat daftar **Transaksi Belum Selesai**, lalu pilih tanggal bertanda **`Terlama`**.
2. **Periksa Daftar Transaksi:** Cek total liter dan tiap kendaraan. Untuk kendaraan **TAMU / tanpa No. IO**, isi kolom **Cost Center** terlebih dahulu -> tekan **Proses Tanda Tangan ->**.
3. **Tanda Tangan & Kirim:** Cek ringkasan, bubuhkan tanda tangan -> tekan **Submit E-BPB** -> **Ya, Submit**. Nomor dokumen otomatis terbit (mis. `01 / E-BPB / AFD TR / 12 / 2026`) dan langsung masuk ke **Kasie**.

| 1. Info Tanggal Hari Ini | 2. Info Wajib Tanggal Lama | 3. Pilih Tanggal Terlama | 4. Cek Daftar Item | 5. Tanda Tangan & Kirim |
| :---: | :---: | :---: | :---: | :---: |
| ![V1](images/pengeluaran/45_ebpb_validasi_hari_ini.png) | ![V2](images/pengeluaran/46_ebpb_validasi_urut_tanggal.png) | ![V3](images/pengeluaran/47_ebpb_sheet_terlama.png) | ![E1](images/pengeluaran/38_ebpb_daftar_transaksi.png) | ![E2](images/pengeluaran/42_ebpb_ttd_terisi.png) |

---

## Bagian 4 — Persetujuan Dokumen (Kasie & Manager)

**Alur:** `Diajukan Gudang` -> `Disetujui Kasie` -> `Disetujui Manager` -> `Dokumen PDF Otomatis Terbuka`

Di Halaman Utama bagian **PROSES APPROVAL**, pilih jenis dokumen (`Semua`, `Penerimaan`, atau `E-BPB`). Dokumen otomatis muncul di akun **Kasie** terlebih dahulu, lalu naik ke akun **Manager** setelah disetujui Kasie.

### 4.1 Persetujuan Penerimaan Solar (BAST)
1. **Kasie:** Pilih filter **Penerimaan** -> buka kartu dokumen -> periksa data pengiriman, tangki, dan *Riwayat Persetujuan* -> tekan **Proses Dokumen** -> isi *Catatan* & tanda tangan -> tekan **Setujui**. *(Jika menekan **Tolak**, wajib tulis alasannya di kolom catatan).*
2. **Manager:** Buka dokumen yang sudah disetujui Kepala Gudang dan Kasie -> tekan **Proses Dokumen** -> isi *Catatan* & tanda tangan -> tekan **Setujui**. Begitu selesai, **dokumen resmi PDF BAST** (lengkap dengan 5 tanda tangan: Manager, Kasie, Kepala Gudang, Security, & Sopir) otomatis tersimpan dan langsung terbuka di layar HP Manager.

| 1. Pilih Jenis Dokumen | 2. Cek Riwayat (Kasie) | 3. TTD & Setujui Kasie | 4. TTD & Setujui Manager | 5. PDF BAST Terbuka |
| :---: | :---: | :---: | :---: | :---: |
| ![A1](images/approval/02_approval_filter_dropdown.png) | ![A2](images/approval/05_approval_penerimaan_detail_bawah.png) | ![A3](images/approval/23_kasie_approval_fixed_ui.png) | ![A4](images/approval/24_manager_approval_fixed_ui.png) | ![A5](images/approval/26_manager_bast_pdf_viewer.png) |

### 4.2 Persetujuan E-BPB (Pengeluaran Harian)
1. **Kasie:** Pilih filter **E-BPB** -> buka kartu dokumen -> periksa rincian tiap kendaraan dan *Riwayat Persetujuan* -> tekan **Proses Dokumen** -> isi *Catatan* & tanda tangan -> tekan **Approve**.
2. **Manager:** Buka dokumen E-BPB yang sudah disetujui Kasie -> tekan **Proses Dokumen** -> isi *Catatan* & tanda tangan -> tekan **Approve**. Dokumen resmi **PDF E-BPB** otomatis tersimpan dan terbuka di layar HP Manager.

| 1. Kartu E-BPB (Kasie) | 2. Cek Rincian Unit | 3. TTD & Approve Kasie | 4. Cek Riwayat (Manager) | 5. TTD & Approve Manager |
| :---: | :---: | :---: | :---: | :---: |
| ![E1](images/approval/09_approval_ebpb_card_sobirun.png) | ![E2](images/approval/15_approval_ebpb_detail_atas.png) | ![E3](images/approval/18_approval_ebpb_lv2_aksi_terisi.png) | ![E4](images/approval/20_ahmad_approval_ebpb_riwayat.png) | ![E5](images/approval/21_ahmad_approval_ebpb_aksi_terisi.png) |

---

## Bagian 5 — Menu Laporan & Tips Lapangan

Pada **MENU UTAMA -> Tab Laporan**, tersedia:
- **Laporan Penerimaan (Aktif):** Melihat daftar BAST penerimaan sesuai tanggal yang dipilih, status (`Dalam Proses` / `Selesai`), volume mobil, hasil terima, dan selisih. Kartu berstatus *Selesai* bisa diketuk untuk melihat rinciannya.
- **Laporan Pengeluaran (Aktif):** Melihat riwayat pengeluaran solar sesuai tanggal, nomor polisi/sopir, status, perkiraan liter, isi aktual, dan selisih. Kartu berstatus *Selesai* memiliki tombol **Lihat Detail**.
- **Laporan E-BPB & Transfer:** Saat ini masih dalam tahap pengembangan.

| 1. Menu Tab Laporan | 2. Laporan Penerimaan | 3. Laporan Pengeluaran |
| :---: | :---: | :---: |
| ![L1](images/pengembalian_laporan/06_home_tab_laporan.png) | ![L2](images/pengembalian_laporan/07_laporan_penerimaan_list.png) | ![L3](images/pengembalian_laporan/09_laporan_pengeluaran_list.png) |

### Panduan Cepat Jika Ada Kendala di Lapangan
- **Angka stok tangki belum berubah?** Tarik layar Halaman Utama ke bawah untuk memperbarui data stok terbaru.
- **Tidak ada sinyal saat isi Alat Berat?** Tetap simpan di menu *Transfer*. Data aman di *Menunggu Upload* dan bisa dikirim nanti saat ada sinyal.
- **Bongkar solar belum selesai?** Tekan tombol kembali (`<`) untuk menyimpan ke *Draft Transaksi*, lalu lanjutkan lagi nanti dari Halaman Utama.
- **Ingin ganti akun pengguna?** Ketuk lingkaran inisial nama di pojok kanan atas Halaman Utama, lalu pilih **Keluar**.
