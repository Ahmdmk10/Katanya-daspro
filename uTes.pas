//tanya jawab ke user
{ ==========================================================================
  UNIT uTes  (file: uTes.pas)
  --------------------------------------------------------------------------
  APA TUGAS UNIT INI?
    Semua bagian yang BERTANYA ke user. Seperti pelayan restoran yang
    menanyakan pesanan tamu.
    Urutan procedure di file ini SAMA dengan urutan pertanyaan yang dilihat
    user. Membaca file ini dari atas ke bawah = mengikuti tesnya.

  ISI UNIT INI (8 procedure)
    IsiDataDiri     : nama, sekolah, status, kelas / tahun lulus  (Bagian 2a)
    IsiNilaiRapor   : sistem sekolah dan nilai mapel               (Bagian 2b)
    PilihJalur      : sudah tahu minat (A) atau belum (B)          (Bagian 2b)
    TesMinat        : 11 bidang + 33 kegiatan, khusus Jalur A      (Bagian 3)
    TesKepribadian  : 24 pernyataan RIASEC, semua siswa            (Bagian 4)
    PilihTigaBidang : urutkan bidang, ambil 3 teratas              (Bagian 4)
    TesPeminatan    : pernyataan per peminatan, ambil 2 teratas    (Bagian 5)
    TesJurusan      : 3 pernyataan pendalaman per jurusan          (Bagian 5)

  CATATAN
    Semua jawaban angka WAJIB dibaca dengan InputNilai (dari uUtil),
    jangan readln langsung ke integer.

  DIPAKAI OLEH: TesMinatBakat.pas
  MEMAKAI     : uTipe (data), uUtil (InputNilai, AcakUrutan, UrutkanTurun,
                SemuaSama)
  ========================================================================== }
unit uTes;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, uTipe, uUtil;

procedure IsiDataDiri;
procedure IsiNilaiRapor;
procedure PilihJalur;
procedure TesMinat;
procedure TesKepribadian;
procedure PilihTigaBidang;
procedure TesPeminatan;
procedure TesJurusan;

implementation

{ ==========================================================================
  PROCEDURE 4. IsiDataDiri                  (flowchart Bagian 2a)
  --------------------------------------------------------------------------
  Gunanya : mencatat siapa yang tes dan statusnya sekarang.

  Langkah:
    1. Tampilkan judul DATA DIRI dan petunjuk tes.
    2. Ulangi (repeat ... until lengkap):
         minta nama dan asal sekolah (terakhir) dengan readln,
         ganti tanda ';' dengan ',' (StringReplace), karena ';' adalah
         pemisah kolom di riwayat.txt.
         Jika ada yang kosong: tampilkan "Data wajib diisi".
    3. Tampilkan pilihan status:
         1. Masih sekolah (kelas 10 sampai 12)
         2. Baru lulus tahun ini
         3. Sudah lulus lebih dari 1 tahun (gap year / bekerja)
       Siswa.status := InputNilai(1, 3).
    4. tahunIni := StrToInt(FormatDateTime('yyyy', Date)).
    5. case Siswa.status of
         1: Siswa.kelas := IntToStr(InputNilai(10, 12));
         2: Siswa.kelas := 'Lulus ' + IntToStr(tahunIni);
         3: Siswa.tahunLulus := InputNilai(1970, tahunIni - 1);
            Siswa.lamaLulus  := tahunIni - Siswa.tahunLulus;
            Siswa.kelas      := 'Lulus ' + IntToStr(Siswa.tahunLulus);
       Batas tahunIni - 1 membuat tahun ini ditolak, karena yang lulus
       tahun ini seharusnya memilih status 2.
  ========================================================================== }
procedure IsiDataDiri;
var
  lengkap: boolean;
  tahunIni: integer;
begin
  writeln;
  writeln(GARIS);
  writeln('  DATA DIRI');
  writeln(GARIS);
  writeln('  Petunjuk: jawab setiap pernyataan dengan jujur sesuai dirimu.');
  writeln('  Tidak ada jawaban benar atau salah.');
  writeln;
  repeat
    write('  Nama lengkap : ');
    readln(Siswa.nama);
    write('  Asal sekolah (terakhir) : ');
    readln(Siswa.sekolah);
    { tanda ; dipakai sebagai pemisah di file, jadi diganti koma }
    Siswa.nama := StringReplace(Trim(Siswa.nama), ';', ',', [rfReplaceAll]);
    Siswa.sekolah := StringReplace(Trim(Siswa.sekolah), ';', ',', [rfReplaceAll]);
    lengkap := (Siswa.nama <> '') and (Siswa.sekolah <> '');
    if not lengkap then
      writeln('  Data wajib diisi. Silakan ulangi.');
  until lengkap;

  writeln;
  writeln('  Status kamu saat ini:');
  writeln('  1. Masih sekolah (kelas 10 sampai 12)');
  writeln('  2. Baru lulus tahun ini');
  writeln('  3. Sudah lulus lebih dari 1 tahun (gap year / bekerja)');
  Siswa.status := InputNilai(1, 3);
  tahunIni := StrToInt(FormatDateTime('yyyy', Date));
  case Siswa.status of
    1: begin
         writeln('  Kelas berapa?');
         Siswa.kelas := IntToStr(InputNilai(10, 12));
       end;
    2: Siswa.kelas := 'Lulus ' + IntToStr(tahunIni);
  else
    begin
      writeln('  Tahun lulus sekolah:');
      Siswa.tahunLulus := InputNilai(1970, tahunIni - 1);
      Siswa.lamaLulus := tahunIni - Siswa.tahunLulus;
      Siswa.kelas := 'Lulus ' + IntToStr(Siswa.tahunLulus);
    end;
  end;
end;

{ ==========================================================================
  PROCEDURE 5. IsiNilaiRapor                (flowchart Bagian 2b)
  --------------------------------------------------------------------------
  Gunanya : mengisi nilai rapor HANYA untuk mapel yang benar-benar
            dipelajari siswa. Nilai ini nanti menjadi skor bakat.

  Langkah:
    1. KHUSUS GAP YEAR (status = 3):
         tanya "Apakah kamu masih punya nilai rapor atau ijazah? 1 Ya 2 Tidak"
         Jika InputNilai(1, 2) = 2:
           punyaRapor := false
           jurusanSMA := 'tanpa rapor'
           semua diambil := false, semua nilaiMapel := 0
           tampilkan "Skor bakat tidak dipakai"
           Exit   (* keluar dari procedure, langkah 2 dst dilewati *)
    2. Tanya sistem sekolah: 1 Penjurusan, 2 Kurikulum Merdeka, 3 SMK/lainnya.
       sistem := InputNilai(1, 3).
    3. Mapel umum selalu dipelajari:
         untuk setiap m: diambil[m] := (Mapel[m].kelompok = 'UMUM')
    4. case sistem of
         1: tanya jurusan (1 IPA, 2 IPS, 3 Bahasa), simpan ke jurusanSMA,
            tandai diambil := true untuk mapel yang kelompoknya = jurusanSMA.
            (Bahasa tidak menambah mapel, hanya mapel umum.)
         2: jurusanSMA := 'Kurikulum Merdeka'
            untuk setiap mapel yang kelompoknya bukan UMUM:
              tanya "Apakah kamu mengambil X? 1 Ya 2 Tidak"
              diambil[m] := (InputNilai(1, 2) = 1)
         3: jurusanSMA := 'SMK / lainnya', semua diambil := true
    5. Judul: status 3 -> "nilai rapor semester terakhir atau nilai ijazah",
              selain itu -> "nilai rapor terakhir".
    6. Untuk setiap mapel yang diambil:
         nilaiMapel[m] := InputNilai(0, 100)
         jika nilainya 0: diambil[m] := false (dianggap tidak dipelajari)
  ========================================================================== }
procedure IsiNilaiRapor;
var
  m, sistem, j: integer;
begin
  { orang gap year boleh tidak punya rapor lagi }
  if Siswa.status = 3 then
  begin
    writeln;
    writeln('  Apakah kamu masih punya nilai rapor atau ijazah?  1 = Ya   2 = Tidak');
    if InputNilai(1, 2) = 2 then
    begin
      Siswa.punyaRapor := false;
      Siswa.jurusanSMA := 'tanpa rapor';
      for m := 1 to JML_MAPEL do
      begin
        Siswa.diambil[m] := false;
        Siswa.nilaiMapel[m] := 0;
      end;
      writeln('  Tidak apa-apa. Skor bakat tidak dipakai, hasil dihitung dari minat');
      writeln('  dan kepribadian saja.');
      Exit;
    end;
  end;

  writeln;
  writeln('  Sistem pembelajaran di sekolahmu:');
  writeln('  1. Ada penjurusan (IPA / IPS / Bahasa)');
  writeln('  2. Kurikulum Merdeka (memilih mapel pilihan)');
  writeln('  3. SMK / lainnya / tidak tahu');
  sistem := InputNilai(1, 3);

  { mapel umum selalu dipelajari }
  for m := 1 to JML_MAPEL do
    Siswa.diambil[m] := Mapel[m].kelompok = 'UMUM';

  case sistem of
    1: begin
         writeln;
         writeln('  Jurusanmu:  1 = IPA   2 = IPS   3 = Bahasa');
         j := InputNilai(1, 3);
         case j of
           1: Siswa.jurusanSMA := 'IPA';
           2: Siswa.jurusanSMA := 'IPS';
         else
           Siswa.jurusanSMA := 'Bahasa';
         end;
         for m := 1 to JML_MAPEL do
           if Mapel[m].kelompok = Siswa.jurusanSMA then
             Siswa.diambil[m] := true;
       end;
    2: begin
         Siswa.jurusanSMA := 'Kurikulum Merdeka';
         writeln;
         writeln('  Mapel pilihan apa saja yang kamu ambil?');
         for m := 1 to JML_MAPEL do
           if Mapel[m].kelompok <> 'UMUM' then
           begin
             writeln('  Apakah kamu mengambil ', Mapel[m].nama, '?  1 = Ya   2 = Tidak');
             Siswa.diambil[m] := InputNilai(1, 2) = 1;
           end;
       end;
  else
    begin
      Siswa.jurusanSMA := 'SMK / lainnya';
      for m := 1 to JML_MAPEL do
        Siswa.diambil[m] := true;
    end;
  end;

  writeln;
  if Siswa.status = 3 then
    writeln('  Masukkan nilai rapor semester terakhir atau nilai ijazah (0-100).')
  else
    writeln('  Masukkan nilai rapor terakhir (0-100).');
  writeln('  Ketik 0 jika kamu tidak punya nilai untuk mapel tersebut.');
  for m := 1 to JML_MAPEL do
    if Siswa.diambil[m] then
    begin
      writeln('  ', Mapel[m].nama, ' (', Mapel[m].kode, ')');
      Siswa.nilaiMapel[m] := InputNilai(0, 100);
      if Siswa.nilaiMapel[m] = 0 then
        Siswa.diambil[m] := false;
    end
    else
      Siswa.nilaiMapel[m] := 0;
end;

{ ==========================================================================
  PROCEDURE 6. PilihJalur                   (flowchart Bagian 2b)
  --------------------------------------------------------------------------
  Gunanya : menentukan jalur tes.
  Langkah:
    1. Tanya "Apakah kamu sudah tahu bidang yang kamu minati?"
       1. Sudah tahu / punya gambaran    2. Belum tahu, masih mencari
    2. Jawaban 1: Siswa.jalur := 'A'  (lanjut ke TesMinat)
       Jawaban 2: Siswa.jalur := 'B'  (TesMinat dilewati)
  ========================================================================== }
procedure PilihJalur;
begin
  writeln;
  writeln('  Apakah kamu sudah tahu bidang yang kamu minati?');
  writeln('  1. Sudah tahu / punya gambaran');
  writeln('  2. Belum tahu, masih mencari');
  if InputNilai(1, 2) = 1 then
    Siswa.jalur := 'A'
  else
    Siswa.jalur := 'B';

  if Siswa.jalur = 'A' then
    writeln('  Kamu masuk Jalur A: Tes Minat, lalu Tes Kepribadian.')
  else
    writeln('  Kamu masuk Jalur B: langsung ke Tes Kepribadian.');
end;

{ ==========================================================================
  PROCEDURE 7. TesMinat                     (flowchart Bagian 3, Jalur A)
  --------------------------------------------------------------------------
  Gunanya : mengukur minat siswa pada 11 bidang dengan dua cara: penilaian
            langsung dan pernyataan kegiatan. Dua cara ini dibandingkan
            untuk mencari siswa yang memilih karena nama bidang saja.

  Langkah:
    1. Ulangi (repeat ... until jawaban bervariasi):
       a. Untuk b dari 1 sampai 11:
            tampilkan [b/11] nama bidang + deskripsinya,
            Bidang[b].langsung := InputNilai(1, 5).
       b. Kumpulkan nomor 33 soal tahap 1, acak dengan AcakUrutan.
       c. Untuk setiap soal (urutan acak):
            tampilkan [nomor] teks, Soal[s].jawaban := InputNilai(1, 5).
       d. Kumpulkan 44 jawaban (11 langsung + 33 kegiatan) ke satu array.
          Jika SemuaSama: tampilkan "Jawaban tidak bervariasi, ulangi".
    2. Untuk setiap bidang b:
         skorAktivitas := rata-rata 3 jawaban soal tahap 1 yang
                          kodeInduk = Bidang[b].kode
         skorMinat := 0.4 x langsung + 0.6 x skorAktivitas
         selisih := langsung - skorAktivitas
           selisih >= 2  : catatan "pilih karena nama" (memilih bidang, tapi belum tentu suka kegiatannya)
           selisih <= -2 : catatan "minat tersembunyi" (suka kegiatannya)
    3. Tampilkan ringkasan minat.
  ========================================================================== }
procedure TesMinat;
var
  i, j, k, b, n, jml: integer;
  idx, semua: TDaftarIndeks;
  total, selisih: real;
  ulang: boolean;
begin
  writeln;
  writeln(GARIS);
  writeln('  TAHAP 1: TES MINAT BIDANG');
  writeln(GARIS);
  repeat
    { Bagian A: penilaian langsung tiap bidang }
    writeln('  Bagian A. Seberapa tertarik kamu dengan bidang berikut?');
    writeln('  1 = Tidak tertarik   2 = Kurang   3 = Biasa saja   4 = Tertarik   5 = Sangat tertarik');
    for i := 1 to nBidang do
    begin
      writeln;
      writeln('  [', i, '/', nBidang, '] ', Bidang[i].nama);
      writeln('  ', Bidang[i].deskripsi);
      Bidang[i].langsung := InputNilai(1, 5);
      semua[i] := Bidang[i].langsung;
    end;

    { Bagian B: pernyataan kegiatan yang diacak }
    n := 0;
    for k := 1 to nSoal do
      if Soal[k].tahap = 1 then
      begin
        Inc(n);
        idx[n] := k;
      end;
    AcakUrutan(idx, n);

    writeln;
    writeln('  Bagian B. Seberapa kamu suka melakukan kegiatan ini?');
    writeln('  1 = Sangat tidak suka   2 = Tidak suka   3 = Biasa saja   4 = Suka   5 = Sangat suka');
    for j := 1 to n do
    begin
      writeln;
      writeln('  [', j, '/', n, '] ', Soal[idx[j]].teks);
      Soal[idx[j]].jawaban := InputNilai(1, 5);
      semua[nBidang + j] := Soal[idx[j]].jawaban;
    end;

    ulang := SemuaSama(semua, nBidang + n);
    if ulang then
    begin
      writeln;
      writeln('  Jawaban tidak bervariasi. Jawab sesuai dirimu, ulangi tes minat.');
    end;
  until not ulang;

  { Rumus 1-3: SkorAktivitas, SkorMinat, cek konsistensi }
  for b := 1 to nBidang do
  begin
    total := 0;
    jml := 0;
    for k := 1 to nSoal do
      if (Soal[k].tahap = 1) and (Soal[k].kodeInduk = Bidang[b].kode) then
      begin
        total := total + Soal[k].jawaban;
        Inc(jml);
      end;
    if jml > 0 then
      Bidang[b].skorAktivitas := total / jml
    else
      Bidang[b].skorAktivitas := Bidang[b].langsung;

    Bidang[b].skorMinat := 0.4 * Bidang[b].langsung + 0.6 * Bidang[b].skorAktivitas;

    selisih := Bidang[b].langsung - Bidang[b].skorAktivitas;
    if selisih >= 2 then
      Bidang[b].catatan := 'kamu memilih bidang ini, tapi belum tentu suka kegiatannya'
    else if selisih <= -2 then
      Bidang[b].catatan := 'minat tersembunyi: kamu suka kegiatannya'
    else
      Bidang[b].catatan := '';
  end;

  writeln;
  writeln('  Ringkasan minat (skala 1-5):');
  for b := 1 to nBidang do
  begin
    write('  ', Copy(Bidang[b].nama + SPASI, 1, 30), Bidang[b].skorMinat:5:2);
    if Bidang[b].catatan <> '' then
      write('   (', Bidang[b].catatan, ')');
    writeln;
  end;
end;

{ ==========================================================================
  PROCEDURE 8. TesKepribadian               (flowchart Bagian 4)
  --------------------------------------------------------------------------
  Gunanya : menentukan kode kepribadian 3 huruf (model RIASEC / Holland).
            Diikuti SEMUA siswa, Jalur A maupun B.

  Langkah:
    1. Tampilkan petunjuk "Pilih sesuai dirimu yang sebenarnya,
       bukan yang kamu inginkan".
    2. Ulangi sampai jawaban bervariasi:
         kumpulkan 24 soal tahap 2, acak, tanyakan dengan InputNilai(1, 5),
         jika SemuaSama: tampilkan pesan dan ulangi.
    3. Untuk t dari 1 sampai 6 (R, I, A, S, E, C):
         skorTipe[t] := rata-rata 4 jawaban yang kodeInduk = KODE_RIASEC[t].
    4. Urutkan 6 tipe dengan UrutkanTurun (cadangan 0).
       kodeSiswa := 3 huruf teratas, contoh 'IRC'.
    5. Tampilkan profil: huruf, nama, dan arti dari array Tipe (riasec.txt)
       beserta skornya.
  ========================================================================== }
procedure TesKepribadian;
var
  k, n, r, t, jml: integer;
  idx, jawab, urut: TDaftarIndeks;
  nilai, cad: TDaftarNilai;
  total: real;
  ulang: boolean;
begin
  writeln;
  writeln(GARIS);
  writeln('  TAHAP 2: TES KEPRIBADIAN RIASEC');
  writeln(GARIS);
  writeln('  Pilih sesuai dirimu yang sebenarnya, bukan yang kamu inginkan.');
  writeln('  1 = Sangat tidak sesuai   2 = Tidak sesuai   3 = Netral   4 = Sesuai   5 = Sangat sesuai');
  repeat
    n := 0;
    for k := 1 to nSoal do
      if Soal[k].tahap = 2 then
      begin
        Inc(n);
        idx[n] := k;
      end;
    AcakUrutan(idx, n);

    for r := 1 to n do
    begin
      writeln;
      writeln('  [', r, '/', n, '] ', Soal[idx[r]].teks);
      Soal[idx[r]].jawaban := InputNilai(1, 5);
      jawab[r] := Soal[idx[r]].jawaban;
    end;

    ulang := SemuaSama(jawab, n);
    if ulang then
    begin
      writeln;
      writeln('  Jawaban tidak bervariasi, ulangi tes kepribadian.');
    end;
  until not ulang;

  { Rumus 4: SkorTipe = rata-rata 4 jawaban tiap tipe }
  for t := 1 to JML_TIPE do
  begin
    total := 0;
    jml := 0;
    for k := 1 to nSoal do
      if (Soal[k].tahap = 2) and (Soal[k].kodeInduk = KODE_RIASEC[t]) then
      begin
        total := total + Soal[k].jawaban;
        Inc(jml);
      end;
    if jml > 0 then
      Siswa.skorTipe[t] := total / jml
    else
      Siswa.skorTipe[t] := 0;
    urut[t] := t;
    nilai[t] := Siswa.skorTipe[t];
    cad[t] := 0;
  end;

  { 3 tipe tertinggi menjadi kode kepribadian siswa }
  UrutkanTurun(urut, nilai, cad, JML_TIPE);
  Siswa.kodeSiswa := KODE_RIASEC[urut[1]] + KODE_RIASEC[urut[2]] + KODE_RIASEC[urut[3]];

  writeln;
  writeln('  Kode kepribadianmu: ', Siswa.kodeSiswa);
  for t := 1 to 3 do
    writeln('  ', t, '. ', Tipe[urut[t]].huruf, ' (', Tipe[urut[t]].nama, ') : ',
            Tipe[urut[t]].arti, '  (skor ', Siswa.skorTipe[urut[t]]:0:2, ')');
end;

{ ==========================================================================
  PROCEDURE 10. PilihTigaBidang             (flowchart Bagian 4)
  --------------------------------------------------------------------------
  Gunanya : menyaring 11 bidang menjadi 3 bidang teratas.
  Syarat  : HitungSkorBidang (uHitung) sudah dipanggil.

  Langkah:
    1. Untuk b dari 1 sampai 11: idx[b] := b, nilai[b] := skorBidang.
       cadangan: Jalur A -> skorAktivitas, Jalur B -> skorKep.
    2. UrutkanTurun(idx, nilai, cadangan, 11).
    3. nTopBidang := 3, TopBidang[1..3] := idx[1..3].
    4. Tampilkan 3 bidang beserta skor dan catatannya,
       lalu tingkat keyakinan (Siswa.keyakinan dan catatannya).
  ========================================================================== }
procedure PilihTigaBidang;
var
  b: integer;
  idx: TDaftarIndeks;
  nilai, cad: TDaftarNilai;
begin
  for b := 1 to nBidang do
  begin
    idx[b] := b;
    nilai[b] := Bidang[b].skorBidang;
    { jika skor sama: Jalur A pakai skor kegiatan, Jalur B pakai skor kepribadian }
    if Siswa.jalur = 'A' then
      cad[b] := Bidang[b].skorAktivitas
    else
      cad[b] := Bidang[b].skorKep;
  end;
  UrutkanTurun(idx, nilai, cad, nBidang);

  nTopBidang := 3;
  for b := 1 to nTopBidang do
    TopBidang[b] := idx[b];

  writeln;
  writeln(GARIS);
  writeln('  3 BIDANG YANG PALING COCOK UNTUKMU');
  writeln(GARIS);
  for b := 1 to nTopBidang do
  begin
    writeln('  ', b, '. ', Bidang[TopBidang[b]].nama, '  (skor ', Bidang[TopBidang[b]].skorBidang:0:2, ')');
    if Siswa.jalur = 'A' then
      writeln('     minat ', Bidang[TopBidang[b]].skorMinat:0:2,
              ', kecocokan kepribadian ', Bidang[TopBidang[b]].skorKep:0:2,
              ' [kode bidang ', Bidang[TopBidang[b]].kodeRIASEC, ']')
    else
      writeln('     kecocokan kepribadian ', Bidang[TopBidang[b]].skorKep:0:2,
              ' [kode bidang ', Bidang[TopBidang[b]].kodeRIASEC, ']');
    if Bidang[TopBidang[b]].catatan <> '' then
      writeln('     catatan: ', Bidang[TopBidang[b]].catatan);
  end;
  writeln('  Tingkat keyakinan: ', Siswa.keyakinan, ' (', Siswa.catatanKeyakinan, ')');
end;

{ ==========================================================================
  PROCEDURE 11. TesPeminatan                (flowchart Bagian 5)
  --------------------------------------------------------------------------
  Gunanya : menyaring peminatan dari 3 bidang teratas menjadi 2.

  Langkah:
    1. PemUji := semua peminatan yang kodeBidang termasuk TopBidang.
    2. Untuk setiap peminatan p di PemUji:
         Jika bidangnya hanya punya 1 peminatan:
           skor := skorBidang (lolos otomatis, tidak ditanya)
         Selain itu:
           tanyakan soal tahap 3 dengan kodeInduk = kode peminatan.
           Jika file tidak punya soalnya, pakai 2 pernyataan umum:
             "Saya tertarik mempelajari <nama peminatan>."
             "Saya senang mencari informasi tentang <nama peminatan>."
           skor := rata-rata jawabannya.
    3. Urutkan PemUji berdasarkan skor, ambil 2 teratas ke TopPem.
  ========================================================================== }
procedure TesPeminatan;
var
  i, b, k, p, induk, jmlDiBidang, jml, nomor: integer;
  total: real;
  idx: TDaftarIndeks;
  nilai, cad: TDaftarNilai;
begin
  writeln;
  writeln(GARIS);
  writeln('  TAHAP 3: PEMINATAN');
  writeln(GARIS);
  writeln('  1 = Sangat tidak sesuai   2 = Tidak sesuai   3 = Netral   4 = Sesuai   5 = Sangat sesuai');

  { kumpulkan peminatan milik 3 bidang teratas }
  nPemUji := 0;
  for i := 1 to nTopBidang do
    for p := 1 to nPeminatan do
      if Peminatan[p].kodeBidang = Bidang[TopBidang[i]].kode then
      begin
        Inc(nPemUji);
        PemUji[nPemUji] := p;
      end;

  nomor := 0;
  for k := 1 to nPemUji do
  begin
    p := PemUji[k];

    { cari bidang induk dan hitung jumlah peminatan di bidang itu }
    induk := 1;
    for b := 1 to nBidang do
      if Bidang[b].kode = Peminatan[p].kodeBidang then
        induk := b;
    jmlDiBidang := 0;
    for i := 1 to nPeminatan do
      if Peminatan[i].kodeBidang = Peminatan[p].kodeBidang then
        Inc(jmlDiBidang);

    if jmlDiBidang = 1 then
    begin
      Peminatan[p].skor := Bidang[induk].skorBidang;
      writeln;
      writeln('  ', Peminatan[p].nama, ' lolos otomatis (satu-satunya peminatan di bidangnya).');
    end
    else
    begin
      writeln;
      writeln('  Peminatan: ', Peminatan[p].nama);
      total := 0;
      jml := 0;
      for i := 1 to nSoal do
        if (Soal[i].tahap = 3) and (Soal[i].kodeInduk = Peminatan[p].kode) and (jml < 2) then
        begin
          Inc(jml);
          Inc(nomor);
          writeln('  [', nomor, '] ', Soal[i].teks);
          Soal[i].jawaban := InputNilai(1, 5);
          total := total + Soal[i].jawaban;
        end;
      if jml = 0 then
      begin
        { pernyataan umum jika file belum punya pernyataan khusus }
        Inc(nomor);
        writeln('  [', nomor, '] Saya tertarik mempelajari ', Peminatan[p].nama, '.');
        total := InputNilai(1, 5);
        Inc(nomor);
        writeln('  [', nomor, '] Saya senang mencari informasi tentang ', Peminatan[p].nama, '.');
        total := total + InputNilai(1, 5);
        jml := 2;
      end;
      Peminatan[p].skor := total / jml;
    end;
  end;

  { urutkan, ambil 2 peminatan teratas }
  for k := 1 to nPemUji do
  begin
    idx[k] := k;
    nilai[k] := Peminatan[PemUji[k]].skor;
    cad[k] := 0;
  end;
  UrutkanTurun(idx, nilai, cad, nPemUji);
  if nPemUji < 2 then
    nTopPem := nPemUji
  else
    nTopPem := 2;
  for i := 1 to nTopPem do
    TopPem[i] := PemUji[idx[i]];

  writeln;
  writeln('  Peminatan teratas:');
  for i := 1 to nTopPem do
    writeln('  ', i, '. ', Peminatan[TopPem[i]].nama, '  (skor ', Peminatan[TopPem[i]].skor:0:2, ')');
end;

{ ==========================================================================
  PROCEDURE 12. TesJurusan                  (flowchart Bagian 5)
  --------------------------------------------------------------------------
  Gunanya : mengukur minat pada setiap jurusan dari 2 peminatan teratas.

  Langkah:
    1. JurUji := semua jurusan yang kodePeminatan termasuk TopPem.
    2. Untuk setiap jurusan j di JurUji:
         tampilkan judul "Jurusan: <nama>",
         tanyakan 3 soal tahap 4 dengan kodeInduk = kode jurusan.
         Jika file tidak punya, pakai 3 pernyataan umum:
           "Saya tertarik mempelajari <X> secara mendalam."
           "Saya bisa membayangkan diri saya bekerja sebagai lulusan <X>."
           "Saya siap belajar giat di mapel pendukungnya (<mapel>)."
         Jurusan[j].skorMinat := rata-rata 3 jawaban.
  ========================================================================== }
procedure TesJurusan;
var
  i, j, k, q, jml, nomor: integer;
  total: real;
begin
  writeln;
  writeln(GARIS);
  writeln('  TAHAP 4: PENDALAMAN JURUSAN');
  writeln(GARIS);
  writeln('  1 = Sangat tidak sesuai   2 = Tidak sesuai   3 = Netral   4 = Sesuai   5 = Sangat sesuai');

  { kumpulkan jurusan milik 2 peminatan teratas }
  nJurUji := 0;
  for i := 1 to nTopPem do
    for j := 1 to nJurusan do
      if Jurusan[j].kodePeminatan = Peminatan[TopPem[i]].kode then
      begin
        Inc(nJurUji);
        JurUji[nJurUji] := j;
      end;

  nomor := 0;
  for q := 1 to nJurUji do
  begin
    j := JurUji[q];
    writeln;
    writeln('  Jurusan ', q, '/', nJurUji, ': ', Jurusan[j].nama);
    total := 0;
    jml := 0;
    for k := 1 to nSoal do
      if (Soal[k].tahap = 4) and (Soal[k].kodeInduk = Jurusan[j].kode) and (jml < 3) then
      begin
        Inc(jml);
        Inc(nomor);
        writeln('  [', nomor, '] ', Soal[k].teks);
        Soal[k].jawaban := InputNilai(1, 5);
        total := total + Soal[k].jawaban;
      end;
    if jml = 0 then
    begin
      { pernyataan umum jika file belum punya pernyataan khusus }
      Inc(nomor);
      writeln('  [', nomor, '] Saya tertarik mempelajari ', Jurusan[j].nama, ' secara mendalam.');
      total := InputNilai(1, 5);
      Inc(nomor);
      writeln('  [', nomor, '] Saya bisa membayangkan diri saya bekerja sebagai lulusan ', Jurusan[j].nama, '.');
      total := total + InputNilai(1, 5);
      Inc(nomor);
      writeln('  [', nomor, '] Saya siap belajar giat di mapel pendukungnya (', Jurusan[j].mapel, ').');
      total := total + InputNilai(1, 5);
      jml := 3;
    end;
    Jurusan[j].skorMinat := total / jml;
  end;
end;

end.
