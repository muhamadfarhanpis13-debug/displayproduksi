# Sistem Produksi Buku — PIS

Web app lokal untuk memantau produksi buku (Syafii Kids, Darsyafii, Pustaka).
Program berjalan di satu PC, data disimpan di file `produksi.db` (SQLite), dan dibuka lewat browser di
**http://localhost:5000**. Tidak perlu hosting atau internet. Satu-satunya yang butuh internet adalah font Inter;
tanpa internet, tampilan otomatis memakai font sistem.

## Fitur

Tampilan mengikuti wireframe Figma "Wireframe UI UX PIS".

| Halaman | Isi |
|---|---|
| **Login** | Masuk dengan akun internal. "Ingat saya" menyimpan sesi 30 hari. |
| **Beranda** | Salam, 3 menu (Buku dalam Produksi, Display Progres, Tambah Data Buku), dan Pengumuman. Admin bisa mengubah pengumuman. |
| **Buku dalam Produksi** | Daftar buku aktif dengan filter tahap (pill) dan pencarian. Tahap diubah langsung dari kolom Tahap dan tercatat otomatis di riwayat. Pilih **Selesai (arsipkan)** untuk memindahkan buku ke arsip. Tombol **Ekspor Excel** mengunduh daftar yang sedang tampil (sesuai filter) ke file `.xlsx`, dengan sheet *Buku* dan *Riwayat Tahap*. |
| **Tambah Data** | Wizard 3 langkah: Isi data → Periksa (wajib centang) → Selesai. Kode dibuat otomatis sesuai bagian: Syafii Kids `SYK-001`, Darsyafii `DAR-001`, Pustaka `PIS-001`, dan seterusnya. |
| **ISBN & Kode Buku** | Isi atau ubah ISBN dan kode asli buku untuk banyak buku sekaligus, termasuk buku selesai. Kode asli buku terpisah dari kode produksi (`SYK-001` dst.). |
| **Display Progres** | Satu kolom per bagian: persentase progres, jumlah buku berjalan & siap cetak, progres 5 tahap tiap buku. Muat ulang otomatis tiap 60 detik. |
| **Detail buku** *(klik judul)* | Info lengkap, ubah tahap + catatan, riwayat tahap (siapa & kapan), unggah/unduh file, edit, hapus. |
| **File** | Semua file per folder (Naskah, Sampul, Layout, PDF Final, Lainnya), unggah banyak file sekaligus, lihat/unduh/hapus. |
| **Pengguna** *(admin)* | Tambah akun, atur akses bagian, reset kata sandi, hapus akun. |
| **Akun saya** | Ganti kata sandi sendiri. |

Tahap produksi: **Naskah → Sunting → Desain → Pracetak → Cetak** (Cetak = siap cetak), ditambah status arsip **Selesai**.
Persentase per bagian = rata-rata tahap semua buku aktif di bagian itu (Naskah 20%, Sunting 40%, ... Cetak 100%).
Daftar tahap, bagian, dan folder bisa diubah di bagian atas `app.py` (`TAHAP`, `BAGIAN`, `KODE_BAGIAN`, `FOLDER`).

**Unggah file sedang dimatikan** (tampil "Coming soon") sampai storage memadai. Untuk mengaktifkannya, ubah `UNGGAH_AKTIF`
di bagian atas `app.py` menjadi `True`, lalu restart aplikasi.

**Peran:** *Staf* bisa menambah dan mengubah buku serta mengunggah file, tetapi tidak bisa menghapus.
*Guest* hanya bisa melihat: membuka daftar, detail, riwayat, mengunduh file, dan ekspor Excel, tanpa bisa mengubah apa pun
(selain kata sandinya sendiri). Cocok untuk pimpinan.
*Admin* juga bisa menghapus buku/file, mengubah pengumuman, dan mengelola akun staf & guest.
*Super Admin* bisa semuanya, termasuk membuat, mereset, dan menghapus akun admin.

**Akses per bagian:** di menu *Pengguna*, staf dan guest bisa dibatasi ke satu bagian (misalnya "Hanya Darsyafii").
Akun itu hanya bisa membuka buku dan file bagiannya: Buku dalam Produksi, Tambah Data, detail, File.
Staf dan guest dengan pilihan "Semua bagian" dan semua admin bisa mengakses seluruh bagian.
Halaman Display tetap menampilkan semua bagian sebagai ringkasan, tetapi judul buku bagian lain tidak bisa diklik.

**Display untuk monitor:** buka `http://localhost:5000/display?kiosk=1`. Mode ini tampil tanpa sidebar,
membesar sesuai lebar layar, menampilkan jam, dan menggulir pelan bila daftarnya panjang. Mode ini **bisa dibuka tanpa login**.

## Instalasi (sekali saja)

1. Instal Python 3.10+ dari python.org (centang **Add python.exe to PATH**).
2. Buka Command Prompt di folder ini, lalu jalankan:
   ```
   py -m pip install -r requirements.txt
   ```

## Menjalankan

```
py app.py            # jalankan normal
py app.py --demo     # isi 15 buku contoh (jika belum ada buku) + 3 akun staf demo per bagian:
                     # syafiikids, darsyafii, pustaka — kata sandi demo123
```

Atau klik dua kali **`run.bat`**. Buka http://localhost:5000.

Saat pertama kali jalan, database dibuat otomatis beserta akun:

- **username:** `admin`
- **kata sandi:** `admin123` → **segera ganti** lewat menu *Akun saya*.

## Jalan otomatis saat PC menyala

1. Tekan **Win+R**, ketik `shell:startup`, Enter. Folder Startup terbuka.
2. Klik kanan `run.bat` → *Show more options* → *Create shortcut*, lalu pindahkan shortcut itu ke folder Startup.
3. Opsional: klik kanan shortcut → *Properties* → *Run* → **Minimized**, supaya jendela server tidak mengganggu.

Aplikasi berjalan setelah pengguna **login** ke Windows. Untuk mematikan jalan otomatis, hapus shortcut dari folder Startup.

`run.bat` sekaligus membuka Display setelah server siap (lewat **`display-kiosk.bat`**). Kalau ada layar kedua
(TV, mode *Extend*), Display tampil layar penuh di sana dengan Chrome (atau Edge). Kalau hanya ada satu layar, Display
dibuka sebagai tab browser biasa. Tutup layar penuh dengan klik layar Display lalu **Alt+F4**; buka lagi dengan
menjalankan `display-kiosk.bat`.

Interval muat ulang Display bisa diatur lewat URL, misalnya `http://localhost:5000/display?kiosk=1&refresh=30`.

## Backup

```
backup.bat "E:\Backup-Produksi"
```

Script ini menyalin `produksi.db` (aman walau aplikasi sedang jalan) dan folder `uploads/` ke subfolder bertanggal,
misalnya `E:\Backup-Produksi\2026-11-20_1700\`. Backup buatan script yang lebih tua dari 30 hari dihapus otomatis.
Pasang di Task Scheduler (misalnya harian pukul 17.00) agar berjalan rutin. Tanpa argumen, backup disimpan ke folder `backup\`.

**Restore:** hentikan aplikasi, salin `produksi.db` dan `uploads\` dari folder backup ke folder aplikasi, jalankan lagi.

## Dibuka dari PC lain di jaringan kantor

Jalankan dengan host `0.0.0.0`:

```
set HOST=0.0.0.0
py app.py
```

Lalu izinkan port 5000 di Windows Firewall (Inbound Rule → Port → TCP 5000), dan buka `http://<IP-PC-ini>:5000`
dari PC lain. Aplikasi sudah memakai server **Waitress** (bukan server bawaan Flask), jadi aman untuk beberapa pengguna sekaligus.
Ingat bahwa halaman Display bisa dibuka tanpa login oleh siapa pun di jaringan.

## Menjalankan di Linux (server NUC)

Dibuat untuk **Ubuntu 24.04 LTS** (belum diuji di perangkat NUC). Kalau monitor Display dicolok langsung ke NUC, pakai **Ubuntu Desktop**
(atau Xubuntu yang lebih ringan); kalau NUC hanya jadi server, **Ubuntu Server** cukup.

### 1. Siapkan NUC

1. Instal Ubuntu. Saat instalasi, buat satu user (misalnya `admin`).
2. Beri NUC **IP tetap**, lewat pengaturan DHCP reservation di router (paling mudah) atau di pengaturan jaringan Ubuntu.
3. Matikan sleep/suspend otomatis di *Settings → Power* supaya server tidak tidur.

### 2. Pindahkan aplikasi dan datanya

Hentikan aplikasi di PC Windows yang lama dulu, lalu salin **seluruh folder aplikasi** ke NUC
(misalnya ke `/home/admin/displayproduksi`) lewat flashdisk atau `git clone` + salin data. Yang wajib ikut:

| File/folder | Isi |
|---|---|
| `produksi.db` | seluruh data buku, riwayat, akun |
| `uploads/` | semua file yang pernah diunggah |
| `.secret_key` | kunci sesi (tersembunyi; kalau tidak ikut, semua orang cukup login ulang) |

Folder `__pycache__/` dan `backup/` tidak perlu disalin.

### 3. Instal

Buka Terminal di folder aplikasi, lalu jalankan:

```
bash linux/install.sh            # server saja
bash linux/install.sh --kiosk    # server + Display layar penuh otomatis saat login (NUC dicolok ke monitor)
```

Script ini memasang Python, dependensi (di folder `venv/`), lalu mendaftarkan aplikasi sebagai **service systemd**
`pis-produksi`: otomatis jalan saat NUC menyala (tanpa perlu login), otomatis hidup lagi kalau crash, dan bisa diakses
dari PC lain di `http://<IP-NUC>:5000`. Port 5000 dibuka di firewall `ufw` bila aktif.

Untuk mode `--kiosk`, aktifkan juga **login otomatis** (*Settings → Users → Automatic Login*) supaya Display langsung
tampil setelah NUC menyala. Browser yang dipakai Chrome atau Chromium (`sudo snap install chromium` bila belum ada).

### Perintah sehari-hari

```
sudo systemctl status pis-produksi     # cek apakah jalan
sudo systemctl restart pis-produksi    # restart (misalnya setelah update kode)
journalctl -u pis-produksi -f          # lihat log
linux/display-kiosk.sh                 # buka Display manual
```

Mengisi data demo di Linux: `sudo systemctl stop pis-produksi`, lalu `linux/jalankan.sh --demo`, tekan Ctrl+C,
lalu `sudo systemctl start pis-produksi`.

### Backup di Linux

```
linux/backup.sh /media/admin/FLASHDISK/Backup-Produksi
```

Cara kerjanya sama dengan `backup.bat`. Agar berjalan harian pukul 17.00, jalankan `crontab -e` lalu tambahkan baris:

```
0 17 * * * /home/admin/displayproduksi/linux/backup.sh /home/admin/Backup-Produksi
```

**Restore:** `sudo systemctl stop pis-produksi`, salin `produksi.db` dan `uploads/` dari folder backup ke folder
aplikasi, lalu `sudo systemctl start pis-produksi`.

> Kalau muncul error `$'\r': command not found`, script tersimpan dengan format baris Windows.
> Perbaiki dengan `sed -i 's/\r$//' linux/*.sh`.

## Struktur

```
app.py               server Flask: route, login, database, unggah file
produksi.db          database SQLite (dibuat otomatis)
uploads/             file yang diunggah, per folder (Naskah, Sampul, ...)
templates/           halaman HTML (Jinja)
static/css, js       tampilan & interaksi
run.bat              menjalankan server + membuka Display
display-kiosk.bat    membuka Display layar penuh
backup.bat           backup database + uploads
linux/               versi Linux: install.sh (service), jalankan.sh, display-kiosk.sh, backup.sh
.secret_key          kunci sesi (dibuat otomatis; jangan dibagikan)
```

### Tabel database

- `users`: akun login (kata sandi di-hash), peran, dan bagian yang boleh diakses.
- `buku`: kode (kode produksi), kode asli buku (`kode_buku`), judul, penulis, ISBN (opsional), cetakan ke (opsional), bagian, editor (kolom `pic`), tenggat, tahap, catatan.
- `riwayat_tahap`: setiap perubahan tahap, siapa yang mengubah, kapan, dan catatannya.
- `file`: nama asli, folder, buku terkait, bagian, ukuran, pengunggah, dan nama file di `uploads/`.
- `pengaturan`: isi pengumuman di Beranda.

## Pengembangan

`py app.py --dev` menjalankan server bawaan Flask dengan auto-reload. Variabel lingkungan opsional:
`HOST`, `PORT`, `PIS_DB` (lokasi database), `PIS_UPLOADS` (lokasi folder unggahan).
