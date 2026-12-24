# Mercusuar Terakhir

Game Roblox bertahan per jalur untuk satu pemain atau lebih. Jaga mercusuar dari makhluk kabut selama 10 gelombang.

| Penjaga | Bara | Fungsi |
| --- | --- | --- |
| Lentera | 50 | Menghasilkan Bara |
| Kepiting Meriam | 100 | Menembak lurus di jalurnya |
| Genderang | 125 | Memukul dan melambatkan 3 jalur |
| Jangkar | 60 | Penghalang kuat |
| Kembang Api | 150 | Meledak sekali di area luas |

Penjaga (selain Kembang Api) bisa dinaikkan sampai level 3 atau dibongkar.

Kamera: geser layar untuk memutar 360°, cubit atau roda tetikus untuk mendekat, dan tombol kiri untuk sudut siap pakai.

## Publish otomatis

Setiap perubahan di `main` diuji, dibangun, lalu dikirim ke Roblox. Isi dua secret di **Settings > Secrets and variables > Actions**:

- `ROBLOX_API_KEY`: API key Open Cloud dari akun pribadi (bukan grup), izin `universe:publish` untuk game ini
- `ROBLOX_PLACE_ID`: angka Place ID

Isi place di Roblox **ditimpa** oleh versi dari repo ini, jadi pakai place kosong.

## Isi repo

- `src/shared/Config.luau`: semua angka keseimbangan
- `src/shared/Sim.luau`: aturan permainan
- `src/shared/Views.luau`: bentuk penjaga dan musuh
- `src/shared/Peta.luau`: semua peta; pilih lewat `Config.MAP` (`Teras` atau `Dermaga`)
- `src/shared/Kit.luau`: alat menyusun bentuk
- `src/shared/Rigs.luau`: bentuk dan sendi karakter beranimasi (Lentera, Kepiting Meriam, Monster Rumput Laut)
- `src/shared/Anim.luau`: gerakan tiap karakter
- `src/shared/Efek.luau`: percikan tembakan, ledakan, dan jejak peluru
- `src/shared/Kamera.luau`: kamera 360° dan sudut depan/belakang musuh
- `src/server`, `src/client`: server dan tampilan pemain
- `tests/balance.luau`: uji aturan dan bot
- `tests/anim.luau`: uji sendi dan gerakan
