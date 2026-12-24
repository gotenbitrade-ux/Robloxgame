# Mercusuar Terakhir

Game Roblox bertahan per jalur untuk satu pemain atau lebih. Jaga mercusuar dari makhluk kabut selama 10 gelombang.

| Penjaga | Bara | Fungsi |
| --- | --- | --- |
| Lentera | 50 | Menghasilkan Bara |
| Kepiting Meriam | 100 | Menembak lurus di jalurnya |
| Genderang | 125 | Memukul dan melambatkan 3 jalur |
| Landak Laut | 25 | Ranjau: terkubur 10 detik, lalu meledak saat musuh mendekat |
| Batu Kantuk | 60 | Penghalang kuat |
| Buntal Petasan | 150 | Meledak sekali di area luas |

Penjaga (selain Landak Laut dan Buntal Petasan) bisa dinaikkan sampai level 3 atau dibongkar.

Peta: Teras Karang, Kapal Karam, Gua Kristal, Kota Tenggelam, Teluk Beku, dan Dermaga Kayu. Ganti lewat tombol Map sebelum memasang penjaga; setelah menang, game pindah ke peta berikutnya.

Kamera: geser layar untuk memutar 360°, cubit atau roda tetikus untuk mendekat, dan tombol kiri untuk sudut siap pakai.

Terompet Kabut: satu per jalur dan gratis. Saat musuh sampai di ujung jalur, terompet meniup sekali dan menyapu seluruh jalur itu.

## Publish otomatis

Setiap perubahan di `main` diuji, dibangun, lalu dikirim ke Roblox. Isi dua secret di **Settings > Secrets and variables > Actions**:

- `ROBLOX_API_KEY`: API key Open Cloud dari akun pribadi (bukan grup), izin `universe:publish` untuk game ini
- `ROBLOX_PLACE_ID`: angka Place ID

Mesh detail di `mesh/` ikut diunggah otomatis. Untuk itu API key juga perlu izin **Assets** (Read dan Write). Tanpa izin itu game tetap terbit dengan bentuk dasar.

Mengubah bentuk karakter atau peta? Pahat ulang mesh-nya: `cd alat/pahat && lune run ambil.luau /tmp/bentuk.json && python3 bikin.py /tmp/bentuk.json /tmp/hasil && cp /tmp/hasil/*.glb ../../mesh/`

Isi place di Roblox **ditimpa** oleh versi dari repo ini, jadi pakai place kosong.

## Isi repo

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
- `src/shared/Efek.luau`: percikan tembakan, ledakan, dan jejak peluru
- `src/shared/Kamera.luau`: kamera 360° dan sudut depan/belakang musuh
- `src/server`, `src/client`: server dan tampilan pemain
- `tests/balance.luau`: uji aturan dan bot
- `tests/anim.luau`: uji sendi dan gerakan
- `tests/mesh.luau`: uji pemasangan mesh
