# Pokédex UAS

Aplikasi mobile Pokédex berbasis Flutter dan PokéAPI. Proyek ini merupakan pengembangan dari aplikasi Pokédex pada tugas UTS dengan penambahan fitur dan halaman baru untuk tugas UAS mata kuliah Pemrograman Mobile (Mobile Programming Practicum G).

## Identitas

- Nama: Raditya Bintang Maulana
- NIM: 240605110167
- Kelas: Mobile Programming Practicum (G)
- Jurusan Teknik Informatika, UIN Maulana Malik Ibrahim Malang

## Deskripsi Singkat

Pokédex menyajikan data Pokémon secara dinamis dari [PokéAPI](https://pokeapi.co): daftar per region, pencarian, filter tipe, serta detail lengkap setiap Pokémon. Pada UAS, aplikasi dikembangkan dengan tiga halaman baru yang terhubung melalui navigasi dari aplikasi sebelumnya: Favorit, Bandingkan, dan Tebak Pokémon.

## Fitur Utama (dari UTS)

- Daftar Pokémon per region (Kanto sampai Paldea) dan pilihan Semua Region dalam bentuk grid.
- Pencarian berdasarkan nama dan filter berdasarkan tipe.
- Halaman detail: gambar, tipe, tinggi, berat, base experience, kemampuan, statistik dasar, deskripsi, rantai evolusi, dan lokasi ditemukan per game.
- Mode terang dan gelap.
- Penanganan kondisi loading, success, dan error menggunakan `FutureBuilder`, lengkap dengan tombol "Coba Lagi".

## Fitur dan Halaman Baru (UAS)

### 1. Pokémon Favorit (`favorite_screen.dart`)
- Pengguna dapat menandai Pokémon sebagai favorit melalui tombol hati (`FavoriteButton`).
- Daftar favorit ditampilkan pada halaman tersendiri, diurutkan berdasarkan nomor Pokédex, dan dapat diketuk untuk membuka halaman detail.
- Data favorit disimpan secara lokal dengan `shared_preferences` sehingga tetap ada setelah aplikasi ditutup.
- Diakses dari menu navigasi (Drawer) pada halaman utama.

### 2. Bandingkan Pokémon (`compare_screen.dart`)
- Pengguna memilih Pokémon kedua dari daftar 1025 nama yang dapat dicari, lalu aplikasi menampilkan perbandingan statistik dasar berdampingan, termasuk total stat. Nilai yang lebih tinggi ditandai warna hijau dan huruf tebal.
- Data dua Pokémon diambil bersamaan menggunakan `Future.wait`.

### 3. Tebak Pokémon (`quiz_screen.dart`)
- Kuis menebak Pokémon dari siluet gambar dengan empat pilihan jawaban.
- Pengguna dapat memilih cakupan soal: Kanto, Johto, Hoenn, Sinnoh, Unova, Kalos, Alola, Galar, Paldea, atau Semua Region.
- Skor dihitung selama sesi berlangsung dan direset ketika region diganti.
- Diakses dari menu navigasi (Drawer) pada halaman utama.

Ketiga halaman menangani kondisi loading, success, dan error menggunakan `FutureBuilder`.

## Teknologi dan Package

| Teknologi / Package | Kegunaan |
| --- | --- |
| Flutter dan Dart | Framework dan bahasa pemrograman |
| `http` | Permintaan HTTP GET ke PokéAPI |
| `shared_preferences` | Penyimpanan lokal data favorit |
| `flutter_lints` | Pemeriksaan gaya penulisan kode |
| PokéAPI v2 | Sumber data Pokémon |

## Struktur Folder

```
lib/
├── main.dart
├── models/      # class model (PokemonSummary, PokemonDetail, dll.)
├── screens/     # home, detail, favorite, compare, quiz
├── services/    # pokemon_service, compare_service, favorite_service
├── widgets/     # PokemonCard, ErrorView, FavoriteButton, dll.
└── utils/       # fungsi bantu (warna tipe, teks)
```

## Langkah Menjalankan Aplikasi

1. Pastikan Flutter SDK sudah terpasang (`flutter doctor`).
2. Clone repositori ini:
   ```
   git clone https://github.com/RadityaBM/Pokedex_App_UAS.git
   cd Pokedex_App_UAS
   ```
3. Unduh dependensi:
   ```
   flutter pub get
   ```
4. Hubungkan perangkat Android atau jalankan emulator, lalu:
   ```
   flutter run
   ```
5. Aplikasi memerlukan koneksi internet untuk memuat data dari PokéAPI.

## Pengujian

Pengujian unit dari UTS dapat dijalankan dengan:

```
flutter test
```

## Sumber Data

Data dan gambar Pokémon berasal dari [PokéAPI](https://pokeapi.co) dan repositori sprite PokéAPI.
