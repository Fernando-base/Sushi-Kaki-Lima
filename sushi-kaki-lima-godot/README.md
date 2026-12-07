# Sushi Kaki Lima (Godot 4.3)

Buka folder ini lewat Godot 4.3 (Import -> pilih project.godot), lalu tekan F5.

## Kontrol
- Gerak: WASD atau panah, di HP geser di sisi kiri layar
- Ambil/taruh: E, di HP tombol AMBIL
- Potong: tahan Spasi, di HP tahan tombol POTONG
- Menu: klik tombol, Enter = mulai/main lagi, Esc = tutup panel/keluar

## Alur
Menu Start -> 1, 2, 3, Cooking Time! -> main 5 menit -> GAME OVER -> menu akhir (skor, PLAY AGAIN, QUIT)

## Skor
Setiap bahan dalam pesanan = 25 poin (2 bahan 50, 3 bahan 75, 4 bahan 100).

| Sushi | Bahan | Poin |
| --- | --- | --- |
| Onigiri | nasi + nori | 50 |
| Nigiri | nasi + ikan potong | 50 |
| Maki Timun | nasi + nori + timun potong | 75 |
| Maki Salmon | nasi + ikan potong + nori | 75 |
| Uramaki | nasi + ikan potong + timun potong | 75 |

## Pengaturan
Ikon gerigi = volume Musik dan Efek Suara (tersimpan otomatis). Ikon tanda tanya = How to Play.

## Mengubah posisi stasiun
Posisi meja/kotak bahan ada di fungsi `reset_game()` (koordinat layar 640x360).
Area lantai ada di konstanta `FLOOR` dan meja tengah di `ISLANDS`.

## Efek visual
- Menu awal dan menu akhir: kelopak sakura berguguran (`init_petals`, `update_petals`, `draw_petals`).
- Memotong bahan di talenan: tebasan biru + percikan oranye (`add_slash`, `draw_fx`). Gambar tebasan ada di `assets/slash.png`.
- Catatan: saat pertama kali dibuka, Godot akan mengimpor `slash.png` otomatis. Kalau muncul error "resource not found", buka dulu proyek lewat editor Godot (Import), tunggu selesai, baru tekan F5.

## Pembaruan terbaru
- Panci nasi tampil di kompor (dengan api dan uap) saat beras dimasak 15 detik. Setelah matang berganti jadi nasi, dan gosong 8 detik kemudian.
- Kartu pesanan: hasil makanan di atas, bahan + cara (panci/pisau) di bawah. Durasi pesanan 90 detik, pesanan baru tiap 20 detik.
- Sprint: tahan Z (di HP tombol LARI), kecepatan 1,7 kali.
- Piring: 3 piring kosong di tiap meja tengah, sisanya di tumpukan piring (atas, stok `PLATE_STOCK_START`). Setelah pesanan diantar, piring kotor muncul di wastafel (kanan atas) setelah `DIRTY_DELAY` detik. Tahan Spasi / tombol POTONG di wastafel untuk mencuci, piring bersih kembali ke tumpukan piring.
- Tempat sampah hanya mengosongkan isi piring (piring tidak ikut terbuang).
- Latar: jalan dan mobil diganti sungai (koi dan teratai), peti ikan berisi ikan utuh. Chef tidak lagi memegang makanan.
- Aset baru: `pot_a.png`, `pot_b.png`, `icon_pot.png`, `icon_knife.png`. Angka-angka penting ada di bagian konstanta atas `main.gd`.

## Revisi terbaru
- Setelah menekan NEW: flashback cerita (foto kantor + teks), lalu layar cara memasak (animasi memotong dan memasak nasi), baru hitungan 3-2-1. Play Again dan Restart langsung ke hitungan.
- Menu pause: tombol jeda kanan atas (atau Esc / P). Isinya LANJUTKAN, RESTART, QUIT (kembali ke menu utama), HOW TO PLAY.
- Pelanggan berdiri di belakang jendela ANTAR. Pelanggan datang saat pesanan muncul, senang saat pesanan diantar, kesal saat pesanan hangus.
- Streak: pesanan beruntun memberi pengali x1, x2, x3, maksimal x4. Pesanan hangus: streak kembali 0 dan poin dikurangi seperempat poin pesanan itu.
- Piring total hanya 5 (3 di meja kiri, 2 di meja kanan, tumpukan atas awalnya kosong). Piring kotor dicuci di wastafel lalu kembali ke tumpukan atas.
- Waktu masak nasi 25 detik, waktu main 3 menit.
- Aset baru: story_office.png, scroll_btn.png, customers.png, flame_a.png, flame_b.png.
- Streak: angka pixel (2, 3, 4) di dalam api. Api muncul di kartu pesanan saat streak aktif, dan di kotak streak kiri atas (angka kecil abu-abu saat streak 0).

## Skill check, kesulitan, pelanggan tidak sabaran
- Memotong: taruh bahan di talenan, tekan Spasi sekali (di HP ketuk POTONG), potong jalan sendiri selama 6 detik. Cuci piring di wastafel tetap dengan menahan Spasi.
- Memasak nasi: beras langsung masak sendiri 25 detik begitu ditaruh di panci.
- Di detik ke-4 tiap proses muncul skill check (ring dengan jarum merah, di sisi talenan atau panci). Tekan Spasi saat jarum ada di area emas: progres lanjut sendiri. Kena blok putih: progres 1,6 kali lebih cepat. Meleset atau tidak ditekan: progres berhenti, tekan Spasi di stasiun itu untuk lanjut. Pemain harus menghadap stasiunnya saat menekan Spasi.
- Menu makin sulit seiring waktu: menit pertama hanya 1 bahan (Nasi, Sashimi), menit kedua sampai 2 bahan, menit ketiga sampai 3 bahan (fungsi `pick_recipe`).
- Pelanggan tidak sabaran: kartu merah dan waktu 40 detik (peluang 10%, 25%, 35% menurut menit ke berapa). Pelanggannya tampak merah dan tanda seru berkedip.
- Angka penting ada di konstanta atas `main.gd`: CUT_TIME, CHECK_AT, CHECK_REV, CHECK_GOOD_W, CHECK_GREAT_W, CHECK_GREAT_SPEED, IMPATIENT_TIME.

## Alur awal
NEW -> flashback cerita -> CARA BERMAIN (tombol keyboard dan tombol layar HP) -> CARA MEMASAK (animasi) -> hitungan 3-2-1. Layar cara bermain ada di `draw_controls`, tombolnya bisa diubah di daftar `rows` di fungsi itu.

