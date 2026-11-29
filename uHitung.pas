//unit semua rumus untuk menghitung jurusan yang cocok
{ ==========================================================================
  UNIT uHitung  (file: uHitung.pas)
  --------------------------------------------------------------------------
  APA TUGAS UNIT INI?
    Tempat SEMUA rumus skor. Seperti koki di dapur: memasak, tapi tidak
    pernah bertemu tamu.

  ATURAN PENTING
    Unit ini TIDAK BOLEH berisi readln atau writeln.
    Masuknya angka, keluarnya angka. Keuntungannya:
      - kalau hasil Rina bukan 4.41, kesalahannya pasti di unit ini;
      - rumus bisa dicek dengan angka contoh di dokumen (Bagian 8).

  ISI UNIT INI (1 function + 3 procedure)
    function  SkorKecocokan    : rumus 3-2-1 kecocokan kode RIASEC
    procedure ResetSkor        : mengosongkan semua skor sebelum tes baru
    procedure HitungSkorBidang : skor 11 bidang + tingkat keyakinan
    procedure HitungSkorAkhir  : skor bakat dan skor akhir tiap jurusan

  DIPAKAI OLEH: TesMinatBakat.pas
  MEMAKAI     : uTipe (data), uUtil (AmbilKolom untuk memecah 'MAT,ING')
  ========================================================================== }
unit uHitung;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, uTipe, uUtil;

function SkorKecocokan(kode: string): real;
procedure ResetSkor;
procedure HitungSkorBidang;
procedure HitungSkorAkhir;

implementation

{ ==========================================================================
  FUNCTION 4. SkorKecocokan(kode)           (Rumus 3-2-1)
  --------------------------------------------------------------------------
  Gunanya : mengukur seberapa cocok kepribadian siswa dengan sebuah bidang
            atau jurusan yang punya kode RIASEC 3 huruf.
  Masukan : kode = kode RIASEC bidang/jurusan, contoh 'IRC'.
  Hasil   : angka 1 sampai 5. Huruf pertama paling penting (bobot 3),
            huruf kedua bobot 2, huruf ketiga bobot 1.

  Rumus   : (3 x S[huruf1] + 2 x S[huruf2] + 1 x S[huruf3]) / 6
            S = Siswa.skorTipe, posisinya dicari dengan Pos(huruf, 'RIASEC').
  Contoh  : kode IRC, skor I = 4.50, R = 4.00, C = 3.75
            (3 x 4.50 + 2 x 4.00 + 1 x 3.75) / 6 = 25.25 / 6 = 4.21

  Langkah:
    1. kode := UpperCase(Trim(kode)).
    2. Jika Length(kode) < 3 : hasil 3 (netral), Exit.
    3. p1 := Pos(kode[1], KODE_RIASEC), begitu juga p2 dan p3.
       Jika ada yang 0 (huruf tidak dikenal): hasil 3, Exit.
    4. SkorKecocokan := (3 * skorTipe[p1] + 2 * skorTipe[p2] + skorTipe[p3]) / 6.
  ========================================================================== }
function SkorKecocokan(kode: string): real;
var
  i, p: integer;
  total: real;
  lengkap: boolean;
begin
  kode := UpperCase(Trim(kode));
  total := 0;
  lengkap := Length(kode) >= 3;
  if lengkap then
    for i := 1 to 3 do
    begin
      p := Pos(kode[i], KODE_RIASEC);
      if p = 0 then
        lengkap := false
      else
        total := total + (4 - i) * Siswa.skorTipe[p];   { bobot 3, 2, 1 }
    end;
  if lengkap then
    SkorKecocokan := total / 6
  else
    SkorKecocokan := 3;
end;

{ ==========================================================================
  PROCEDURE 3. ResetSkor
  --------------------------------------------------------------------------
  Gunanya : membersihkan sisa tes sebelumnya. Tanpa ini, kalau dua siswa
            tes berturut-turut, skor siswa kedua tercampur siswa pertama.
            Tidak digambar di flowchart, tapi wajib.

  Yang dikosongkan:
    1. Semua Bidang[b]   : langsung, skorAktivitas, skorMinat, skorKep,
                           skorBidang := 0, catatan := ''.
    2. Semua Peminatan[p]: skor := 0.
    3. Semua Jurusan[j]  : skorMinat, skorKep, skorBakat, skorAkhir := 0,
                           catatan := ''.
    4. Semua Soal[s]     : jawaban := 0.
    5. Siswa             : nama, sekolah, kelas, jurusanSMA, kodeSiswa,
                           keyakinan, catatanKeyakinan := ''
                           status := 1, tahunLulus := 0, lamaLulus := 0,
                           punyaRapor := true, jalur := 'A'
                           semua skorTipe := 0
                           semua diambil := false, semua nilaiMapel := 0
    6. nTopBidang, nPemUji, nTopPem, nJurUji := 0.
  ========================================================================== }
procedure ResetSkor;
var
  i: integer;
begin
  for i := 1 to nBidang do
  begin
    Bidang[i].langsung := 0;
    Bidang[i].skorAktivitas := 0;
    Bidang[i].skorMinat := 0;
    Bidang[i].skorKep := 0;
    Bidang[i].skorBidang := 0;
    Bidang[i].catatan := '';
  end;
  for i := 1 to nPeminatan do
    Peminatan[i].skor := 0;
  for i := 1 to nJurusan do
  begin
    Jurusan[i].skorMinat := 0;
    Jurusan[i].skorKep := 0;
    Jurusan[i].skorBakat := 0;
    Jurusan[i].skorAkhir := 0;
    Jurusan[i].catatan := '';
  end;
  for i := 1 to nSoal do
    Soal[i].jawaban := 0;

  Siswa.nama := '';
  Siswa.sekolah := '';
  Siswa.kelas := '';
  Siswa.jurusanSMA := '';
  Siswa.status := 1;
  Siswa.tahunLulus := 0;
  Siswa.lamaLulus := 0;
  Siswa.punyaRapor := true;
  Siswa.jalur := 'A';
  for i := 1 to JML_TIPE do
    Siswa.skorTipe[i] := 0;
  Siswa.kodeSiswa := '';
  Siswa.keyakinan := '';
  Siswa.catatanKeyakinan := '';
  for i := 1 to JML_MAPEL do
  begin
    Siswa.nilaiMapel[i] := 0;
    Siswa.diambil[i] := false;
  end;

  nTopBidang := 0;
  nPemUji := 0;
  nTopPem := 0;
  nJurUji := 0;
end;

{ ==========================================================================
  PROCEDURE 9. HitungSkorBidang             (flowchart Bagian 4)
  --------------------------------------------------------------------------
  Gunanya : menggabungkan minat dan kepribadian menjadi skor tiap bidang,
            lalu menentukan tingkat keyakinan.
  Syarat  : TesKepribadian sudah selesai (skorTipe terisi).
            Untuk Jalur A, TesMinat juga sudah selesai (skorMinat terisi).

  Langkah:
    1. Untuk setiap bidang b:
         Bidang[b].skorKep := SkorKecocokan(Bidang[b].kodeRIASEC).
    2. Jika Siswa.jalur = 'A':
         a. skorBidang := 0.7 x skorMinat + 0.3 x skorKep.
         b. Cari bidang dengan skorMinat TERTINGGI.
         c. Jika skorKep bidang itu >= BATAS_COCOK (3.5):
              keyakinan := 'Tinggi',
              catatanKeyakinan := 'minat dan kepribadianmu sejalan'
            Selain itu:
              keyakinan := 'Sedang',
              catatanKeyakinan := 'minat dan kepribadian belum sejalan'
    3. Jika Siswa.jalur = 'B':
         skorBidang := skorKep  (minat belum diketahui)
         keyakinan := 'Sedang',
         catatanKeyakinan := 'hasil hanya dari kepribadian karena minat
                              belum diketahui'
  ========================================================================== }
procedure HitungSkorBidang;
var
  b, bMaks: integer;
begin
  for b := 1 to nBidang do
  begin
    Bidang[b].skorKep := SkorKecocokan(Bidang[b].kodeRIASEC);
    if Siswa.jalur = 'A' then
      Bidang[b].skorBidang := 0.7 * Bidang[b].skorMinat + 0.3 * Bidang[b].skorKep
    else
      Bidang[b].skorBidang := Bidang[b].skorKep;
  end;

  if Siswa.jalur = 'A' then
  begin
    { bidang dengan minat tertinggi harus cocok juga dengan kepribadian }
    bMaks := 1;
    for b := 2 to nBidang do
      if Bidang[b].skorMinat > Bidang[bMaks].skorMinat then
        bMaks := b;
    if Bidang[bMaks].skorKep >= BATAS_COCOK then
    begin
      Siswa.keyakinan := 'Tinggi';
      Siswa.catatanKeyakinan := 'minat dan kepribadianmu sejalan';
    end
    else
    begin
      Siswa.keyakinan := 'Sedang';
      Siswa.catatanKeyakinan := 'minat dan kepribadian belum sejalan';
    end;
  end
  else
  begin
    Siswa.keyakinan := 'Sedang';
    Siswa.catatanKeyakinan := 'hasil hanya dari kepribadian karena minat belum diketahui';
  end;
end;

{ ==========================================================================
  PROCEDURE 13. HitungSkorAkhir             (flowchart Bagian 6)
  --------------------------------------------------------------------------
  Gunanya : menghitung skor bakat (dari rapor) dan skor akhir setiap
            jurusan yang diuji (JurUji[1..nJurUji]).

  Langkah:
    1. TANPA RAPOR -> turunkan keyakinan satu level:
         Jika not Siswa.punyaRapor:
           'Tinggi' menjadi 'Sedang', 'Sedang' menjadi 'Rendah'
           catatanKeyakinan := catatanKeyakinan + ', tanpa data nilai akademik'

    2. Untuk setiap q dari 1 sampai nJurUji, j := JurUji[q]:

       a. Kepribadian:
            Jurusan[j].skorKep := SkorKecocokan(Jurusan[j].kodeRIASEC)

       b. JIKA TANPA RAPOR (punyaRapor = false):
            skorBakat tidak dipakai (isi 0, ditampilkan "-").
            Jalur A: skorAkhir := 0.60 x skorMinat + 0.40 x skorKep
            Jalur B: skorAkhir := 0.40 x skorMinat + 0.60 x skorKep
            catatan := ''. Lanjut ke jurusan berikutnya.
            (0.60 / 0.40 berasal dari (0.45 / 0.30) dibagi 0.75)

       c. JIKA PUNYA RAPOR, hitung skor bakat:
            - Pecah Jurusan[j].mapel ('MAT,ING') dengan AmbilKolom(..., ',').
            - Untuk setiap kode mapel, cari posisinya di array Mapel.
              Jika Siswa.diambil[posisi] = true, jumlahkan nilainya.
            - Ada yang diambil   : skorBakat := rata-rata / 20
                                   (nilai 0..100 menjadi skala 0..5)
            - Ada mapel pendukung, tapi tidak satu pun diambil:
                                   skorBakat := BAKAT_TANPA_MAPEL (2.5)
                                   catatan := 'mapel pendukung (...) tidak kamu
                                   pelajari di sekolah, perlu persiapan tambahan'
            - Jurusan tanpa mapel pendukung: rata-rata SEMUA mapel yang diambil / 20.

       d. Skor akhir dengan rapor:
            Jalur A: 0.45 x skorMinat + 0.30 x skorKep + 0.25 x skorBakat
            Jalur B: 0.30 x skorMinat + 0.45 x skorKep + 0.25 x skorBakat

       e. Jika mapel pendukung diambil dan skorBakat < BATAS_COCOK:
            catatan := 'cocok, tapi perkuat mapel pendukung (...)'

  Cek hasil: Rina 4.41, Bima (tanpa rapor) 4.48, Doni 4.01 (Bagian 9 dokumen).
  ========================================================================== }
procedure HitungSkorAkhir;
var
  q, j, m, jml, jmlSemua, jmlTerdaftar: integer;
  daftarMapel, kodeM: string;
  total, totalSemua: real;
  tanpaMapel: boolean;
begin
  { tanpa data rapor: keyakinan turun satu level }
  if not Siswa.punyaRapor then
  begin
    if Siswa.keyakinan = 'Tinggi' then
      Siswa.keyakinan := 'Sedang'
    else
      Siswa.keyakinan := 'Rendah';
    Siswa.catatanKeyakinan := Siswa.catatanKeyakinan + ', tanpa data nilai akademik';
  end;

  { rata-rata semua mapel yang diambil, cadangan jika mapel pendukung kosong }
  totalSemua := 0;
  jmlSemua := 0;
  for m := 1 to JML_MAPEL do
    if Siswa.diambil[m] then
    begin
      totalSemua := totalSemua + Siswa.nilaiMapel[m];
      Inc(jmlSemua);
    end;

  for q := 1 to nJurUji do
  begin
    j := JurUji[q];

    { skor bakat dari mapel pendukung yang dipelajari, contoh 'MAT,ING' }
    daftarMapel := Jurusan[j].mapel;
    total := 0;
    jml := 0;
    jmlTerdaftar := 0;
    while daftarMapel <> '' do
    begin
      kodeM := UpperCase(AmbilKolom(daftarMapel, ','));
      for m := 1 to JML_MAPEL do
        if Mapel[m].kode = kodeM then
        begin
          Inc(jmlTerdaftar);
          if Siswa.diambil[m] then
          begin
            total := total + Siswa.nilaiMapel[m];
            Inc(jml);
          end;
        end;
    end;
    tanpaMapel := false;
    if jml > 0 then
      Jurusan[j].skorBakat := (total / jml) / 20
    else if jmlTerdaftar > 0 then
    begin
      { mapel pendukung ada, tapi tidak dipelajari di sekolah }
      Jurusan[j].skorBakat := BAKAT_TANPA_MAPEL;
      tanpaMapel := true;
    end
    else if jmlSemua > 0 then
      Jurusan[j].skorBakat := (totalSemua / jmlSemua) / 20
    else
      Jurusan[j].skorBakat := 3;

    { kecocokan kepribadian dengan kode jurusan }
    Jurusan[j].skorKep := SkorKecocokan(Jurusan[j].kodeRIASEC);

    { bobot berbeda per jalur. Tanpa rapor: bobot bakat dibagi ke minat dan kepribadian }
    if not Siswa.punyaRapor then
    begin
      Jurusan[j].skorBakat := 0;
      tanpaMapel := false;
      if Siswa.jalur = 'A' then
        Jurusan[j].skorAkhir := 0.60 * Jurusan[j].skorMinat + 0.40 * Jurusan[j].skorKep
      else
        Jurusan[j].skorAkhir := 0.40 * Jurusan[j].skorMinat + 0.60 * Jurusan[j].skorKep;
    end
    else if Siswa.jalur = 'A' then
      Jurusan[j].skorAkhir := 0.45 * Jurusan[j].skorMinat + 0.30 * Jurusan[j].skorKep +
                              0.25 * Jurusan[j].skorBakat
    else
      Jurusan[j].skorAkhir := 0.30 * Jurusan[j].skorMinat + 0.45 * Jurusan[j].skorKep +
                              0.25 * Jurusan[j].skorBakat;

    if not Siswa.punyaRapor then
      Jurusan[j].catatan := ''
    else if tanpaMapel then
      Jurusan[j].catatan := 'mapel pendukung (' + Jurusan[j].mapel +
                            ') tidak kamu pelajari di sekolah, perlu persiapan tambahan'
    else if Jurusan[j].skorBakat < BATAS_COCOK then
      Jurusan[j].catatan := 'cocok, tapi perkuat mapel pendukung (' + Jurusan[j].mapel + ')'
    else
      Jurusan[j].catatan := '';
  end;
end;

end.
