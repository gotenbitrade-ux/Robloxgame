# Mercusuar Terakhir

Game bertahan per jalur untuk Roblox (satu pemain atau lebih) dan web (satu pemain), dari satu sumber kode. Jaga mercusuar dari makhluk kabut selama 3 gelombang per sesi (sekitar 4 menit).

| Penjaga | Bara | Fungsi |
| --- | --- | --- |
| Lentera | 50 | Menghasilkan Bara |
| Kepiting Meriam | 100 | Menembak lurus di jalurnya sejauh 4 petak |
| Genderang | 125 | Memukul dan melambatkan 3 jalur |
| Landak Laut | 25 | Ranjau: terkubur 10 detik, lalu meledak saat musuh mendekat |
| Batu Kantuk | 60 | Penghalang kuat |
| Buntal Petasan | 150 | Meledak sekali di area luas |
| Cumi Beku | 125 | Tembakannya memperlambat musuh; terbuka setelah menang di Teras Karang |
| Kuda Laut Kembar | 200 | Menembak dua kali; terbuka setelah menang di Teras Karang |
| Kerang Pelahap | 150 | Menelan satu musuh (bukan bos), lalu mengunyah 16 detik; terbuka setelah menang di Kapal Karam |
| Ubur Listrik | 175 | Sambaran melompat ke 3 musuh; terbuka setelah menang di Kapal Karam |
| Ikan Sungut | 75 | Musuh di petak sekitarnya menerima 30% luka lebih besar, dan Hantu Pelaut tidak bisa menembus batu; terbuka setelah menang di Gua Kristal |
| Karang Duri | 100 | Melukai musuh yang menginjaknya, tidak bisa dimakan; hancur oleh bos; terbuka setelah menang di Gua Kristal |
| Penyu Ketapel | 175 | Melontar batu sampai 6 petak dan mengenai semua musuh di dekat jatuhnya; terbuka setelah menang di Kota Tenggelam |
| Lobster Obor | 125 | Membakar satu jalur penuh, sekali pakai; terbuka setelah menang di Kota Tenggelam |
| Siput Magnet | 125 | Mencabut besi Kepiting Karat dan Hantu Pelaut: nyawa berkurang 45% dari penuh dan serangannya melemah; terbuka setelah menang di Teluk Beku |
| Teritip Lima Moncong | 250 | Menembak lima jalur sekaligus sejauh 3 petak; terbuka setelah menang di Teluk Beku |
| Kubah Mutiara | 100 | Pelindung yang dipasang di petak penjaga lain. Musuh harus memecahkannya dulu; pasang lagi untuk memperbaiki yang rusak. Terbuka setelah menang di Teluk Beku |

Penjaga (selain Landak Laut, Buntal Petasan, dan Lobster Obor) bisa dinaikkan sampai level 3 atau dibongkar.

Peta: Teras Karang, Kapal Karam, Gua Kristal, Kota Tenggelam, Teluk Beku, dan Dermaga Kayu. Ganti lewat tombol Map sebelum memasang penjaga; setelah menang, game pindah ke peta berikutnya. Nyawa musuh naik di tiap peta (`Config.MAP_HP`), dan `Config.MAP_FOES` memberi musuh khas (Hantu Pelaut di Kapal Karam, tembus Batu Kantuk).

Bintang: menang = 1, mercusuar tidak terluka = 2, dan paling banyak satu Terompet Kabut terpakai = 3.

Kamera: geser layar untuk memutar 360°, cubit atau roda tetikus untuk mendekat, dan tombol kiri untuk sudut siap pakai.

Terompet Kabut: satu per jalur dan gratis. Saat musuh sampai di ujung jalur, terompet meniup sekali dan menyapu seluruh jalur itu.

## Publish otomatis

Setiap perubahan di `main` diuji, dibangun, lalu dikirim ke Roblox. Isi dua secret di **Settings > Secrets and variables > Actions**:

- `ROBLOX_API_KEY`: API key Open Cloud dari akun pribadi (bukan grup), izin `universe:publish` untuk game ini
- `ROBLOX_PLACE_ID`: angka Place ID

Mesh detail di `mesh/` ikut diunggah otomatis. Untuk itu API key juga perlu izin **Assets** (Read dan Write). Tanpa izin itu game tetap terbit dengan bentuk dasar.

Mengubah bentuk karakter atau peta? Pahat ulang mesh-nya: `cd alat/pahat && lune run ambil.luau /tmp/bentuk.json && python3 bikin.py /tmp/bentuk.json /tmp/hasil && cp /tmp/hasil/*.glb ../../mesh/`

Isi place di Roblox **ditimpa** oleh versi dari repo ini, jadi pakai place kosong.

## Versi web

Aturan, angka, karakter, gerakan, efek, dan peta diambil dari `src/shared` dan `mesh`, jadi perubahan di sana berlaku untuk Roblox dan web sekaligus. `Config.luau` dan `Sim.luau` dijalankan apa adanya di browser dengan mesin Luau.

```
cd alat/web && npm ci && npm test && npm run build
```

Hasilnya folder `dist/web`: berkas statis yang bisa ditaruh di hosting mana pun. Setiap perubahan di `main` terbit otomatis ke branch `web-rilis`, lalu disajikan Worker Cloudflare `mercusuar` (`web/worker.js`) di https://mercusuar.alamgrup21.workers.dev. Butuh `lune` di PATH (atau `LUNE=/jalur/ke/lune`). Yang terpisah dari Roblox hanya tampilan: tombol, cahaya, suara (`web/suara.js`), panduan, dan simpanan rekor (di perangkat pemain).

## Isi repo

- `web`: halaman, tombol, dan penggambar 3D versi web; `web/mesin.luau` penghubung ke aturan
- `alat/web`: pembangun dan uji versi web

- `src/shared/Config.luau`: semua angka keseimbangan
- `src/shared/Sim.luau`: aturan permainan
- `src/shared/Views.luau`: bentuk penjaga dan musuh
- `src/shared/Peta.luau`: daftar peta, urutan, dan suasananya
- `src/shared/PetaBeku.luau`, `PetaKota.luau`, `PetaKapal.luau`, `PetaGua.luau`: isi tiap peta
- `src/shared/Hias.luau`: batu, dermaga, mercusuar, karang, es, dan cuaca
- `src/shared/Mesh.luau`, `MeshData.luau`, `MeshId.luau`: memasang mesh detail
- `alat/pahat`: pembuat mesh detail dari bentuk dasar
- `src/shared/Kit.luau`: alat menyusun bentuk
- `src/shared/Rigs.luau`: bentuk dan sendi karakter beranimasi 
- `src/shared/Anim.luau`: gerakan tiap karakter
- `src/shared/Efek.luau`: percikan, jejak peluru, dan ukuran ledakan (gambarnya di `web/ledakan.js` dan `explode` di klien Roblox)
- `src/shared/Kamera.luau`: kamera 360° dan sudut depan/belakang musuh
- `src/server`, `src/client`: server dan tampilan pemain
- `tests/balance.luau`: uji aturan dan bot
- `tests/anim.luau`: uji sendi dan gerakan
- `tests/mesh.luau`: uji pemasangan mesh
