//unit alat bantu umum
{ ==========================================================================
  UNIT uUtil  (file: uUtil.pas)
  --------------------------------------------------------------------------
  APA TUGAS UNIT INI?
    Berisi "alat bantu" kecil yang dipakai berulang kali di banyak tempat.
    Seperti peralatan dapur: pisau dan sendok dipakai koki mana saja.
    Alat di sini tidak tahu apa-apa soal minat atau jurusan. Contohnya
    InputNilai(1, 5) hanya memastikan user mengetik angka 1 sampai 5,
    tidak peduli itu soal minat atau kepribadian.

  ISI UNIT INI (3 function + 2 procedure)
    function  InputNilai   : membaca angka dari user sampai benar
    function  AmbilKolom   : memotong satu kolom dari baris teks
    function  SemuaSama    : mengecek apakah semua jawaban sama
    procedure AcakUrutan   : mengacak urutan soal (Fisher-Yates)
    procedure UrutkanTurun : mengurutkan dari nilai terbesar (bubble sort)

  BEDA FUNCTION DAN PROCEDURE
    function  : MENGEMBALIKAN satu nilai. Dipakai di sebelah kanan :=
                contoh: x := InputNilai(1, 5);
    procedure : TIDAK mengembalikan nilai, hanya mengerjakan sesuatu.
                contoh: AcakUrutan(urutan, 24);

  DIPAKAI OLEH: uFile, uHitung, uTes, uTampil, TesMinatBakat.pas
  MEMAKAI     : uTipe (untuk TDaftarIndeks dan TDaftarNilai)
  ========================================================================== }
unit uUtil;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, uTipe;

{ --------------------------------------------------------------------------
  Daftar isi unit (hanya judul). Kode lengkapnya ada di implementation.

  ARTI KATA DI DEPAN PARAMETER
    (tanpa kata) : parameter nilai. Procedure menerima SALINAN data,
                   perubahan di dalam tidak terbawa keluar.
    var          : parameter variabel. Procedure memakai data ASLI,
                   jadi perubahannya terbawa keluar.
    const        : seperti parameter nilai, tapi tidak boleh diubah.
                   Dipakai untuk array besar supaya tidak disalin.
  -------------------------------------------------------------------------- }
function InputNilai(min, max: integer): integer;
function AmbilKolom(var baris: string; pemisah: char): string;
function SemuaSama(const jawaban: TDaftarIndeks; n: integer): boolean;
procedure AcakUrutan(var idx: TDaftarIndeks; n: integer);
procedure UrutkanTurun(var idx: TDaftarIndeks; const nilai, cadangan: TDaftarNilai;
                       n: integer);

implementation

{ ==========================================================================
  FUNCTION 1. InputNilai(min, max)          (flowchart Bagian 7a)
  --------------------------------------------------------------------------
  Gunanya : meminta angka dari user dan TIDAK berhenti sampai angkanya
            benar. Ini membuat program tidak error saat user mengetik
            huruf, kosong, atau angka di luar batas.
  Masukan : min, max = batas bawah dan batas atas angka yang boleh.
  Hasil   : angka yang sudah pasti benar (min <= hasil <= max).
  Dipakai : setiap kotak ungu "InputNilai" di flowchart (lebih dari 100 kali).

  Langkah:
    1. Ulangi (repeat):
       a. Tulis "  Jawaban (min-max): " lalu baca input sebagai TEKS s.
          Kenapa teks? Karena readln ke integer langsung error kalau user
          mengetik huruf. Dengan teks, kita bisa cek dulu.
       b. Ubah teks ke angka: Val(Trim(s), x, kode).
          kode = 0 artinya berhasil, selain 0 artinya teks bukan angka.
       c. Jika kode <> 0      : tulis "Masukkan angka."
          Jika x < min atau x > max : tulis "Nilai harus antara min dan max."
    2. Sampai (until) kode = 0 dan x di antara min dan max.
    3. InputNilai := x.
  ========================================================================== }
function InputNilai(min, max: integer): integer;
var
  s: string;
  x, kode: integer;
  valid: boolean;
begin
  x := min;
  repeat
    write('  Jawaban (', min, '-', max, '): ');
    readln(s);
    Val(Trim(s), x, kode);
    valid := false;
    if kode <> 0 then
      writeln('  Masukkan angka.')
    else if (x < min) or (x > max) then
      writeln('  Nilai harus antara ', min, ' dan ', max, '.')
    else
      valid := true;
  until valid;
  InputNilai := x;
end;

{ ==========================================================================
  FUNCTION 2. AmbilKolom(var baris, pemisah)
  --------------------------------------------------------------------------
  Gunanya : mengambil kolom PERTAMA dari sebuah baris teks, lalu membuang
            kolom itu dari baris. Dipanggil berulang untuk mengambil
            kolom 1, 2, 3, dan seterusnya.
  Masukan : baris   = teks, contoh 'B07;Teknologi Informasi;...;ICR'
                      (memakai var, karena baris ikut dipotong)
            pemisah = tanda pemisah kolom, contoh ';' atau ','
  Hasil   : teks kolom pertama, contoh 'B07'.
            Setelah dipanggil, baris menjadi 'Teknologi Informasi;...;ICR'.

  Langkah:
    1. p := Pos(pemisah, baris)    (* posisi pemisah pertama *)
    2. Jika p > 0:
         hasil := Copy(baris, 1, p - 1)   (* teks sebelum pemisah *)
         Delete(baris, 1, p)              (* buang teks + pemisahnya *)
    3. Jika p = 0 (tidak ada pemisah lagi, ini kolom terakhir):
         hasil := baris
         baris := ''
    4. AmbilKolom := Trim(hasil)   (* buang spasi di depan/belakang *)
  ========================================================================== }
function AmbilKolom(var baris: string; pemisah: char): string;
var
  p: integer;
begin
  p := Pos(pemisah, baris);
  if p > 0 then
  begin
    AmbilKolom := Trim(Copy(baris, 1, p - 1));
    Delete(baris, 1, p);
  end
  else
  begin
    AmbilKolom := Trim(baris);
    baris := '';
  end;
end;

{ ==========================================================================
  FUNCTION 3. SemuaSama(jawaban, n)
  --------------------------------------------------------------------------
  Gunanya : mendeteksi user yang menjawab asal, misalnya semua diisi 3.
  Masukan : jawaban = array jawaban, n = berapa jawaban yang dicek.
  Hasil   : true jika SEMUA jawaban sama, false jika ada yang berbeda.
  Dipakai : TesMinat (44 jawaban) dan TesKepribadian (24 jawaban).

  Langkah:
    1. hasil := true
    2. Untuk i dari 2 sampai n:
         jika jawaban[i] <> jawaban[1] maka hasil := false
    3. SemuaSama := hasil
  ========================================================================== }
function SemuaSama(const jawaban: TDaftarIndeks; n: integer): boolean;
var
  i: integer;
  sama: boolean;
begin
  sama := true;
  for i := 2 to n do
    if jawaban[i] <> jawaban[1] then
      sama := false;
  SemuaSama := sama;
end;

{ ==========================================================================
  PROCEDURE 1. AcakUrutan(var idx, n)
  --------------------------------------------------------------------------
  Gunanya : mengacak urutan soal supaya pernyataan dari bidang yang sama
            tidak muncul berdempetan. Ini mengurangi jawaban yang ikut-ikutan.
  Masukan : idx = daftar nomor soal (var, karena urutannya diubah)
            n   = jumlah nomor yang diacak
  Algoritma Fisher-Yates (setiap urutan punya peluang sama):
    1. Untuk i dari n turun sampai 2:
         j := Random(i) + 1        (* angka acak 1..i *)
         tukar idx[i] dengan idx[j]
  Catatan : Randomize dipanggil SEKALI di program utama, bukan di sini.
  ========================================================================== }
procedure AcakUrutan(var idx: TDaftarIndeks; n: integer);
var
  i, j, tmp: integer;
begin
  for i := n downto 2 do
  begin
    j := Random(i) + 1;
    tmp := idx[i];
    idx[i] := idx[j];
    idx[j] := tmp;
  end;
end;

{ ==========================================================================
  PROCEDURE 2. UrutkanTurun(var idx, nilai, cadangan, n)
  --------------------------------------------------------------------------
  Gunanya : mengurutkan dari nilai TERBESAR ke terkecil.
  Masukan : idx      = daftar nomor (yang diurutkan, var)
            nilai    = nilai utama untuk mengurutkan
            cadangan = nilai penentu jika nilai utama sama (tie-breaker)
            n        = jumlah data
  Penting : yang dipindah hanya NOMOR di idx. Array nilai dan data asli
            tidak berubah. Setelah urut, idx[1] = nomor data terbesar.

  Algoritma bubble sort (membandingkan dua tetangga, yang lebih besar
  "naik" ke depan seperti gelembung):
    1. Untuk i dari 1 sampai n - 1:
         Untuk j dari 1 sampai n - i:
           a := idx[j];  b := idx[j + 1]
           Jika nilai[a] < nilai[b], ATAU
              nilainya sama dan cadangan[a] < cadangan[b]:
                tukar idx[j] dengan idx[j + 1]
    Catatan: nilai dan cadangan diakses dengan NOMOR data (a, b),
    jadi sebelum memanggil, isi idx[k] := k dan nilai[k] := skor data k.
  Tips    : bandingkan real dengan selisih kecil, contoh
            Abs(x - y) < 1e-9 dianggap sama.
  Dipakai : TesKepribadian, PilihTigaBidang, TesPeminatan,
            TampilkanRekomendasi.
  ========================================================================== }
procedure UrutkanTurun(var idx: TDaftarIndeks; const nilai, cadangan: TDaftarNilai; n: integer);
var
  i, j, tmp: integer;
  a, b: integer;
  tukar: boolean;
begin
  for i := 1 to n - 1 do
    for j := 1 to n - i do
    begin
      a := idx[j];
      b := idx[j + 1];
      tukar := (nilai[a] < nilai[b] - 1e-9) or
               ((Abs(nilai[a] - nilai[b]) < 1e-9) and (cadangan[a] < cadangan[b] - 1e-9));
      if tukar then
      begin
        tmp := idx[j];
        idx[j] := idx[j + 1];
        idx[j + 1] := tmp;
      end;
    end;
end;

end.
