//unit type, var, record ddkk
{ ==========================================================================
  UNIT uTipe  (file: uTipe.pas)
  --------------------------------------------------------------------------
  APA ITU UNIT?
    Unit adalah file Pascal yang berisi sebagian kode program. Unit tidak
    bisa dijalankan sendiri. Unit dipakai oleh program utama (TesMinatBakat.pas)
    atau oleh unit lain lewat kata "uses".

  APA TUGAS UNIT INI?
    uTipe adalah "kamus bersama" seluruh program. Isinya hanya DEKLARASI:
      1. const  : nilai tetap yang tidak berubah selama program berjalan
      2. type   : bentuk data buatan sendiri (record dan array)
      3. var    : variabel global, yaitu tempat menyimpan data yang dipakai
                  oleh semua unit (data dari file txt dan data siswa)
    Unit ini TIDAK berisi function atau procedure.

  KENAPA DIPISAH?
    Supaya ketujuh file memakai nama yang sama persis. Kalau uTes menulis
    Siswa.punyaRapor, uHitung juga menulis Siswa.punyaRapor, karena
    keduanya mengambil definisinya dari sini.

  SIAPA YANG MEMAKAI UNIT INI?
    Semua unit lain dan program utama. Unit ini sendiri tidak memakai unit
    buatan kita (hanya SysUtils bawaan Free Pascal), supaya tidak terjadi
    "saling memakai" yang membuat compile gagal.

  ATURAN KELOMPOK
    File ini adalah KONTRAK. Jangan mengganti nama const, type, field, atau
    var tanpa memberi tahu semua anggota, karena kode mereka ikut error.
  ========================================================================== }
unit uTipe;

// Baris di bawah adalah PENGATURAN COMPILER (directive), bukan komentar:
//   mode objfpc : memakai gaya Pascal modern dari Free Pascal
//   H+          : tipe string menjadi string panjang (tidak terbatas 255 huruf)
// Tulis baris yang sama di semua file supaya aturannya seragam.
{$mode objfpc}{$H+}

{ --------------------------------------------------------------------------
  BAGIAN INTERFACE
  Semua yang ditulis di bawah "interface" boleh dipakai oleh file lain.
  Bayangkan seperti etalase toko: barang yang dipajang bisa diambil orang.
  -------------------------------------------------------------------------- }
interface

uses
  SysUtils;   { unit bawaan Free Pascal, berisi DirectorySeparator, dll. }

{ --------------------------------------------------------------------------
  KONSTANTA (const)
  Nilai tetap. Ditulis dengan huruf besar supaya mudah dikenali.
  Kalau suatu angka dipakai di banyak tempat, cukup diubah di sini.
  -------------------------------------------------------------------------- }
const
  { Jumlah data yang WAJIB ada di file txt. Dicek oleh BacaSemuaData. }
  JML_BIDANG       = 11;     { baris di bidang.txt }
  JML_AKTIVITAS    = 33;     { soal tahap 1: 3 kegiatan x 11 bidang }
  JML_SOAL_KEP     = 24;     { soal tahap 2: 4 pernyataan x 6 tipe }
  JML_TIPE         = 6;      { baris di riasec.txt: R, I, A, S, E, C }
  JML_MAPEL        = 12;     { baris di mapel.txt }

  { Batas atas ukuran array. Harus lebih besar dari jumlah data di file. }
  MAKS_PEMINATAN   = 60;     { peminatan.txt berisi 43 }
  MAKS_JURUSAN     = 200;    { jurusan.txt berisi 119 }
  MAKS_SOAL        = 400;    { pertanyaan.txt berisi 164 }
  MAKS_REKOMENDASI = 5;      { jumlah jurusan yang ditampilkan di hasil }

  { Urutan huruf kepribadian. Dipakai untuk mencari posisi huruf:
    Pos('I', KODE_RIASEC) = 2, artinya tipe I disimpan di skorTipe[2]. }
  KODE_RIASEC      = 'RIASEC';

  { Batas dan angka khusus untuk rumus (lihat Bagian 8 dokumen). }
  BATAS_COCOK       = 3.5;   { di bawah ini dianggap "kurang cocok" }
  BAKAT_TANPA_MAPEL = 2.5;   { skor bakat jika mapel pendukung tidak dipelajari }

  { Lokasi file. Semua file txt ada di subfolder "data".
    DirectorySeparator otomatis '\' di Windows dan '/' di Mac atau Linux. }
  FOLDER_DATA    = 'data' + DirectorySeparator;
  FILE_BIDANG    = FOLDER_DATA + 'bidang.txt';
  FILE_PEMINATAN = FOLDER_DATA + 'peminatan.txt';
  FILE_JURUSAN   = FOLDER_DATA + 'jurusan.txt';
  FILE_SOAL      = FOLDER_DATA + 'pertanyaan.txt';
  FILE_MAPEL     = FOLDER_DATA + 'mapel.txt';
  FILE_RIASEC    = FOLDER_DATA + 'riasec.txt';
  FILE_RIWAYAT   = FOLDER_DATA + 'riwayat.txt';

  { Hiasan tampilan. }
  GARIS = '======================================================================';
  SPASI = '                                        ';

{ --------------------------------------------------------------------------
  TIPE DATA (type)
  RECORD = satu "kotak" yang berisi beberapa data berbeda jenis.
           Contoh: satu jurusan punya kode (string), nama (string),
           skorAkhir (real). Semua disimpan bersama dalam satu record.
           Cara memakainya: Jurusan[5].nama, Jurusan[5].skorAkhir.
  ARRAY  = deretan data sejenis yang diberi nomor 1, 2, 3, ...
  Nama tipe diawali huruf T (Type) supaya beda dengan nama variabel.
  -------------------------------------------------------------------------- }
type
  { Satu baris bidang.txt + skor hasil tes untuk bidang itu. }
  TBidang = record
    kode: string;            { B01 sampai B11 (kolom 1 file) }
    nama: string;            { contoh: Teknologi Informasi (kolom 2) }
    deskripsi: string;       { penjelasan singkat bidang (kolom 3) }
    kodeRIASEC: string;      { 3 huruf, contoh ICR (kolom 4) }
    langsung: integer;       { jawaban 1..5 saat siswa menilai bidang langsung }
    skorAktivitas: real;     { rata-rata 3 jawaban kegiatan bidang ini }
    skorMinat: real;         { 0.4 x langsung + 0.6 x skorAktivitas }
    skorKep: real;           { kecocokan kepribadian siswa dengan bidang ini }
    skorBidang: real;        { gabungan minat dan kepribadian }
    catatan: string;         { "pilih karena nama" / "minat tersembunyi" / kosong }
  end;

  { Satu baris peminatan.txt + skornya. }
  TPeminatan = record
    kode: string;            { P01 sampai P43 }
    kodeBidang: string;      { menunjuk ke TBidang.kode (foreign key) }
    nama: string;            { contoh: Komputer dan Informatika }
    skor: real;              { rata-rata 2 jawaban tahap 3 }
  end;

  { Satu baris jurusan.txt + semua skornya. }
  TJurusan = record
    kode: string;            { J101 sampai J219 }
    kodePeminatan: string;   { menunjuk ke TPeminatan.kode }
    nama: string;            { contoh: Keamanan Siber }
    mapel: string;           { mapel pendukung dipisah koma, contoh MAT,ING }
    kodeRIASEC: string;      { 3 huruf, contoh IRC }
    skorMinat: real;         { rata-rata 3 jawaban pendalaman (tahap 4) }
    skorKep: real;           { kecocokan kepribadian dengan jurusan ini }
    skorBakat: real;         { dari nilai rapor; tidak dipakai jika tanpa rapor }
    skorAkhir: real;         { gabungan minat, kepribadian, bakat }
    catatan: string;         { catatan bakat untuk jurusan ini }
  end;

  { Satu baris pertanyaan.txt + jawaban siswa. }
  TSoal = record
    kode: string;            { kode soal }
    tahap: integer;          { 1 minat, 2 kepribadian, 3 peminatan, 4 jurusan }
    kodeInduk: string;       { tahap 1: kode bidang, 2: huruf RIASEC,
                               3: kode peminatan, 4: kode jurusan }
    teks: string;            { kalimat yang ditampilkan ke siswa }
    jawaban: integer;        { 1..5, diisi saat tes }
  end;

  { Satu baris mapel.txt. }
  TMapel = record
    kode: string;            { MAT, FIS, KIM, ... }
    nama: string;            { Matematika, Fisika, ... }
    kelompok: string;        { UMUM, IPA, atau IPS }
  end;

  { Satu baris riasec.txt. }
  TTipe = record
    huruf: char;             { R, I, A, S, E, atau C }
    nama: string;            { Realistic, Investigative, ... }
    arti: string;            { penjelasan singkat tipe ini }
  end;

  { Semua data siswa yang sedang mengikuti tes. }
  TSiswa = record
    nama, sekolah: string;
    kelas: string;           { "12", atau "Lulus 2026", atau "Lulus 2023" }
    status: integer;         { 1 masih sekolah, 2 baru lulus, 3 gap year }
    tahunLulus: integer;     { hanya untuk status 3, contoh 2023 }
    lamaLulus: integer;      { tahun sekarang - tahunLulus, contoh 3 }
    punyaRapor: boolean;     { false = skor bakat tidak dipakai sama sekali }
    jurusanSMA: string;      { IPA, IPS, Bahasa, Kurikulum Merdeka, tanpa rapor }
    diambil: array[1..JML_MAPEL] of boolean;    { true = mapel ini dipelajari }
    nilaiMapel: array[1..JML_MAPEL] of integer; { nilai rapor 0..100 }
    jalur: char;             { 'A' sudah tahu minat, 'B' belum tahu }
    skorTipe: array[1..JML_TIPE] of real;       { skor R, I, A, S, E, C }
    kodeSiswa: string;       { 3 huruf kepribadian teratas, contoh IRC }
    keyakinan: string;       { Tinggi, Sedang, atau Rendah }
    catatanKeyakinan: string;{ alasan tingkat keyakinan }
  end;

  { Array bantu untuk mengurutkan dan mengacak.
    TDaftarIndeks menyimpan NOMOR data (integer), bukan datanya.
    TDaftarNilai menyimpan nilai yang dipakai untuk mengurutkan. }
  TDaftarIndeks = array[1..MAKS_SOAL] of integer;
  TDaftarNilai  = array[1..MAKS_SOAL] of real;

{ --------------------------------------------------------------------------
  VARIABEL GLOBAL (var)
  Variabel yang ditulis di interface unit bisa dibaca dan diubah oleh
  semua unit yang memakai uTipe. Setiap array punya pasangan "n" yang
  menyimpan berapa data yang benar-benar terisi.
  Contoh: Jurusan punya 200 tempat, tapi nJurusan = 119.
  -------------------------------------------------------------------------- }
var
  { Data dari 6 file txt, diisi oleh BacaSemuaData (uFile). }
  Bidang:    array[1..JML_BIDANG] of TBidang;
  nBidang:   integer;
  Peminatan: array[1..MAKS_PEMINATAN] of TPeminatan;
  nPeminatan: integer;
  Jurusan:   array[1..MAKS_JURUSAN] of TJurusan;
  nJurusan:  integer;
  Soal:      array[1..MAKS_SOAL] of TSoal;
  nSoal:     integer;
  Mapel:     array[1..JML_MAPEL] of TMapel;
  nMapel:    integer;
  Tipe:      array[1..JML_TIPE] of TTipe;
  nTipe:     integer;

  { Data siswa yang sedang tes. Dikosongkan oleh ResetSkor. }
  Siswa: TSiswa;

  { Hasil saringan tiap tahap (corong 11 bidang -> 5 jurusan).
    Isinya NOMOR indeks ke array di atas, bukan datanya. }
  TopBidang: array[1..3] of integer;   { 3 bidang teratas }
  nTopBidang: integer;
  PemUji: TDaftarIndeks;               { peminatan milik 3 bidang teratas }
  nPemUji: integer;
  TopPem: array[1..2] of integer;      { 2 peminatan teratas }
  nTopPem: integer;
  JurUji: TDaftarIndeks;               { jurusan milik 2 peminatan teratas }
  nJurUji: integer;

{ --------------------------------------------------------------------------
  BAGIAN IMPLEMENTATION
  Tempat kode lengkap function dan procedure. Unit ini tidak punya
  function atau procedure, jadi bagian ini kosong.
  -------------------------------------------------------------------------- }
implementation

end.   { akhir unit selalu "end." dengan titik }
