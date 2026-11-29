//unit urusan file txt (data)
{ ==========================================================================
  UNIT uFile  (file: uFile.pas)
  --------------------------------------------------------------------------
  APA TUGAS UNIT INI?
    Satu-satunya unit yang menyentuh file di hard disk. Unit lain tidak
    perlu tahu soal AssignFile, Reset, atau CloseFile.
    Seperti gudang restoran: mengambil bahan dari rak (membaca 6 file txt)
    dan menyimpan catatan penjualan (menulis riwayat.txt).

  ISI UNIT INI (1 function + 2 procedure)
    function  BacaSemuaData : membaca 6 file txt ke array di uTipe
    procedure SimpanRiwayat : menulis hasil tes ke riwayat.txt
    procedure LihatRiwayat  : mencari hasil lama berdasarkan nama (menu 2)

  POLA MEMBACA FILE TEKS DI PASCAL (dipakai berulang di unit ini)
    var f: TextFile;               (* variabel penghubung ke file *)
    AssignFile(f, FILE_BIDANG);    (* 1. hubungkan f dengan nama file *)
    Reset(f);                      (* 2. buka untuk DIBACA dari baris awal *)
    while not Eof(f) do            (* 3. ulangi sampai akhir file (End Of File) *)
    begin
      readln(f, baris);            (*    baca satu baris ke variabel baris *)
      ...                          (*    olah baris itu *)
    end;
    CloseFile(f);                  (* 4. tutup file, WAJIB *)

  POLA MENULIS FILE
    AssignFile(f, FILE_RIWAYAT);
    if FileExists(FILE_RIWAYAT) then Append(f)   (* buka, tulis di akhir *)
    else Rewrite(f);                             (* buat file baru *)
    writeln(f, 'isi baris');
    CloseFile(f);

  DIPAKAI OLEH: TesMinatBakat.pas
  MEMAKAI     : uTipe (array dan nama file), uUtil (AmbilKolom)
  ========================================================================== }
unit uFile;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, uTipe, uUtil;

function BacaSemuaData: boolean;
procedure SimpanRiwayat;
procedure LihatRiwayat;

implementation

{ ==========================================================================
  FUNCTION 5. BacaSemuaData                 (flowchart Bagian 1)
  --------------------------------------------------------------------------
  Gunanya : memindahkan isi 6 file txt ke array of record di memori,
            supaya selama tes program tidak perlu membuka file lagi.
  Hasil   : true jika semua file ada dan isinya lengkap.
            false jika ada file hilang atau jumlah datanya salah.
            Program utama akan berhenti dengan pesan jika hasilnya false.

  Langkah (ulangi untuk setiap file, urutannya bebas):
    1. Jika not FileExists(nama file) : BacaSemuaData := false, Exit.
    2. AssignFile, Reset.
    3. Selama not Eof(f):
       a. readln(f, baris).
       b. Lewati jika Trim(baris) = '' atau baris diawali '#'
          (baris # adalah komentar di file txt).
       c. Naikkan jumlah data, contoh Inc(nBidang).
       d. Pecah baris dengan AmbilKolom(baris, ';') sesuai urutan kolom:
            bidang.txt     : kode;nama;deskripsi;kodeRIASEC
            peminatan.txt  : kode;kodeBidang;nama
            jurusan.txt    : kode;kodePeminatan;nama;mapel;kodeRIASEC
            pertanyaan.txt : kode;tahap;kodeInduk;teks
                             (tahap diubah ke angka dengan StrToIntDef)
            mapel.txt      : kode;nama;kelompok
            riasec.txt     : huruf;nama;arti   (huruf := kolom[1])
       e. Jaga supaya tidak melebihi ukuran array (MAKS_...).
    4. CloseFile(f).
    5. Setelah semua file terbaca, periksa isinya:
         nBidang = 11, nMapel = 12, nTipe = 6,
         urutan Tipe[1..6].huruf = R, I, A, S, E, C,
         soal tahap 1 = 33, soal tahap 2 = 24,
         nPeminatan > 0, nJurusan > 0.
       Jika ada yang salah : BacaSemuaData := false.
    6. Jika semua benar   : BacaSemuaData := true.
  ========================================================================== }
function BacaSemuaData: boolean;
var
  f: TextFile;
  baris: string;
  i, jmlAkt, jmlKep: integer;
  urutanBenar: boolean;
begin
  BacaSemuaData := false;
  nBidang := 0;
  nPeminatan := 0;
  nJurusan := 0;
  nSoal := 0;
  nMapel := 0;
  nTipe := 0;

  { langkah 1: semua file wajib ada }
  if not (FileExists(FILE_BIDANG) and FileExists(FILE_PEMINATAN) and
          FileExists(FILE_JURUSAN) and FileExists(FILE_SOAL) and
          FileExists(FILE_MAPEL) and FileExists(FILE_RIASEC)) then
    Exit;

  { bidang.txt -> kode;nama;deskripsi;kode RIASEC }
  AssignFile(f, FILE_BIDANG);
  Reset(f);
  while not Eof(f) do
  begin
    readln(f, baris);
    baris := Trim(baris);
    if (baris = '') or (baris[1] = '#') then
      Continue;                          { lewati baris kosong dan komentar }
    if nBidang < JML_BIDANG then
    begin
      Inc(nBidang);
      Bidang[nBidang].kode := UpperCase(AmbilKolom(baris, ';'));
      Bidang[nBidang].nama := AmbilKolom(baris, ';');
      Bidang[nBidang].deskripsi := AmbilKolom(baris, ';');
      Bidang[nBidang].kodeRIASEC := UpperCase(AmbilKolom(baris, ';'));
    end;
  end;
  CloseFile(f);

  { peminatan.txt -> kode;kode bidang;nama }
  AssignFile(f, FILE_PEMINATAN);
  Reset(f);
  while not Eof(f) do
  begin
    readln(f, baris);
    baris := Trim(baris);
    if (baris = '') or (baris[1] = '#') then
      Continue;
    if nPeminatan < MAKS_PEMINATAN then
    begin
      Inc(nPeminatan);
      Peminatan[nPeminatan].kode := UpperCase(AmbilKolom(baris, ';'));
      Peminatan[nPeminatan].kodeBidang := UpperCase(AmbilKolom(baris, ';'));
      Peminatan[nPeminatan].nama := AmbilKolom(baris, ';');
    end;
  end;
  CloseFile(f);

  { jurusan.txt -> kode;kode peminatan;nama;mapel pendukung;kode RIASEC }
  AssignFile(f, FILE_JURUSAN);
  Reset(f);
  while not Eof(f) do
  begin
    readln(f, baris);
    baris := Trim(baris);
    if (baris = '') or (baris[1] = '#') then
      Continue;
    if nJurusan < MAKS_JURUSAN then
    begin
      Inc(nJurusan);
      Jurusan[nJurusan].kode := UpperCase(AmbilKolom(baris, ';'));
      Jurusan[nJurusan].kodePeminatan := UpperCase(AmbilKolom(baris, ';'));
      Jurusan[nJurusan].nama := AmbilKolom(baris, ';');
      Jurusan[nJurusan].mapel := UpperCase(AmbilKolom(baris, ';'));
      Jurusan[nJurusan].kodeRIASEC := UpperCase(AmbilKolom(baris, ';'));
    end;
  end;
  CloseFile(f);

  { pertanyaan.txt -> kode;tahap;kode induk;teks }
  AssignFile(f, FILE_SOAL);
  Reset(f);
  while not Eof(f) do
  begin
    readln(f, baris);
    baris := Trim(baris);
    if (baris = '') or (baris[1] = '#') then
      Continue;
    if nSoal < MAKS_SOAL then
    begin
      Inc(nSoal);
      Soal[nSoal].kode := AmbilKolom(baris, ';');
      Soal[nSoal].tahap := StrToIntDef(AmbilKolom(baris, ';'), 0);
      Soal[nSoal].kodeInduk := UpperCase(AmbilKolom(baris, ';'));
      Soal[nSoal].teks := AmbilKolom(baris, ';');
      Soal[nSoal].jawaban := 0;
    end;
  end;
  CloseFile(f);

  { mapel.txt -> kode;nama;kelompok }
  AssignFile(f, FILE_MAPEL);
  Reset(f);
  while not Eof(f) do
  begin
    readln(f, baris);
    baris := Trim(baris);
    if (baris = '') or (baris[1] = '#') then
      Continue;
    if nMapel < JML_MAPEL then
    begin
      Inc(nMapel);
      Mapel[nMapel].kode := UpperCase(AmbilKolom(baris, ';'));
      Mapel[nMapel].nama := AmbilKolom(baris, ';');
      Mapel[nMapel].kelompok := UpperCase(AmbilKolom(baris, ';'));
    end;
  end;
  CloseFile(f);

  { riasec.txt -> huruf;nama;arti }
  AssignFile(f, FILE_RIASEC);
  Reset(f);
  while not Eof(f) do
  begin
    readln(f, baris);
    baris := Trim(baris);
    if (baris = '') or (baris[1] = '#') then
      Continue;
    if nTipe < JML_TIPE then
    begin
      Inc(nTipe);
      Tipe[nTipe].huruf := UpCase(AmbilKolom(baris, ';')[1]);
      Tipe[nTipe].nama := AmbilKolom(baris, ';');
      Tipe[nTipe].arti := AmbilKolom(baris, ';');
    end;
  end;
  CloseFile(f);

  { langkah 5: periksa kelengkapan data }
  jmlAkt := 0;
  jmlKep := 0;
  for i := 1 to nSoal do
  begin
    if Soal[i].tahap = 1 then Inc(jmlAkt);
    if Soal[i].tahap = 2 then Inc(jmlKep);
  end;

  { urutan riasec.txt wajib R, I, A, S, E, C }
  urutanBenar := nTipe = JML_TIPE;
  if urutanBenar then
    for i := 1 to JML_TIPE do
      if Tipe[i].huruf <> KODE_RIASEC[i] then
        urutanBenar := false;

  BacaSemuaData := (nBidang = JML_BIDANG) and (nMapel = JML_MAPEL) and urutanBenar and
                   (nPeminatan > 0) and (nJurusan > 0) and
                   (jmlAkt = JML_AKTIVITAS) and (jmlKep = JML_SOAL_KEP);
end;

{ ==========================================================================
  PROCEDURE 15. SimpanRiwayat               (flowchart Bagian 6)
  --------------------------------------------------------------------------
  Gunanya : menyimpan hasil tes supaya bisa dilihat lagi lewat menu 2.
  Format satu baris (kolom dipisah ;):
    tanggal;nama;sekolah (jurusanSMA);status;jalur;kodeSiswa;keyakinan;rapor;daftar
  Contoh:
    22-11-2026;Bima;SMA Contoh (tanpa rapor);Gap year 3 tahun;A;IRC;Sedang;
    Tanpa rapor;Keamanan Siber=4.48|Sains Data=4.27|...

  Langkah:
    1. Teks status : status 1 -> 'Kelas ' + kelas
                     status 2 -> 'Baru lulus'
                     status 3 -> 'Gap year ' + IntToStr(lamaLulus) + ' tahun'
    2. Teks rapor  : punyaRapor -> 'Rapor ada', selain itu 'Tanpa rapor'.
    3. Daftar jurusan: sampai 5 jurusan teratas (JurUji[1..5]), masing-masing
       Nama + '=' + FormatFloat('0.00', skorAkhir), dipisah '|'.
    4. AssignFile ke FILE_RIWAYAT. Append jika file sudah ada, Rewrite jika belum.
    5. writeln satu baris lengkap. Tanggal: FormatDateTime('dd-mm-yyyy', Date).
    6. CloseFile, lalu tampilkan "Hasil sudah disimpan".
  Syarat  : JurUji sudah diurutkan oleh TampilkanRekomendasi.
  ========================================================================== }
procedure SimpanRiwayat;
var
  f: TextFile;
  i, jml: integer;
  daftar, TeksStatus, TeksRapor: string;
begin
  case Siswa.status of
    1: TeksStatus := 'Kelas ' + Siswa.kelas;
    2: TeksStatus := 'Baru lulus';
  else
    TeksStatus := 'Gap year ' + IntToStr(Siswa.lamaLulus) + ' tahun';
  end;
  if Siswa.punyaRapor then
    TeksRapor := 'Rapor ada'
  else
    TeksRapor := 'Tanpa rapor';
  if nJurUji < MAKS_REKOMENDASI then
    jml := nJurUji
  else
    jml := MAKS_REKOMENDASI;

  daftar := '';
  for i := 1 to jml do
  begin
    if i > 1 then
      daftar := daftar + '|';
    daftar := daftar + Jurusan[JurUji[i]].nama + '=' + FormatFloat('0.00', Jurusan[JurUji[i]].skorAkhir);
  end;

  AssignFile(f, FILE_RIWAYAT);
  if FileExists(FILE_RIWAYAT) then
    Append(f)
  else
    Rewrite(f);
  writeln(f, FormatDateTime('dd-mm-yyyy', Date), ';', Siswa.nama, ';',
          Siswa.sekolah, ' (', Siswa.jurusanSMA, ')', ';', TeksStatus, ';',
          Siswa.jalur, ';', Siswa.kodeSiswa, ';', Siswa.keyakinan, ';', TeksRapor, ';', daftar);
  CloseFile(f);

  writeln;
  writeln('  Hasil sudah disimpan ke ', FILE_RIWAYAT, '.');
end;

{ ==========================================================================
  PROCEDURE 16. LihatRiwayat                (flowchart Bagian 7b, menu 2)
  --------------------------------------------------------------------------
  Gunanya : mencari dan menampilkan semua hasil tes lama milik satu nama.

  Langkah:
    1. Minta nama siswa. Ubah ke huruf besar dengan UpperCase supaya
       "rina" dan "RINA" dianggap sama.
    2. Jika riwayat.txt tidak ada: tampilkan "Belum ada riwayat", Exit.
    3. Buka file (AssignFile, Reset), ketemu := false.
    4. Selama not Eof:
       a. readln satu baris. Lewati baris kosong dan baris '#'.
       b. Ambil 8 kolom pertama dengan AmbilKolom(baris, ';'):
          tanggal, nama, sekolah, status, jalur, kode, keyakinan, rapor.
          Sisa baris = daftar jurusan.
       c. Jika UpperCase(nama) = nama yang dicari:
            tampilkan semua kolom,
            pecah daftar dengan AmbilKolom(baris, '|') dan tampilkan per baris,
            ketemu := true.
    5. CloseFile.
    6. Jika ketemu = false: tampilkan "Belum ada riwayat untuk nama ini".
  ========================================================================== }
procedure LihatRiwayat;
var
  f: TextFile;
  baris, cari, tanggal, nama, sekolah, status, jalur, kode, yakin, rapor: string;
  ketemu: boolean;
  nomor: integer;
begin
  writeln;
  writeln(GARIS);
  writeln('  LIHAT RIWAYAT');
  writeln(GARIS);
  write('  Nama siswa: ');
  readln(cari);
  cari := UpperCase(Trim(cari));

  if not FileExists(FILE_RIWAYAT) then
  begin
    writeln('  Belum ada riwayat.');
    Exit;
  end;

  ketemu := false;
  AssignFile(f, FILE_RIWAYAT);
  Reset(f);
  while not Eof(f) do
  begin
    readln(f, baris);
    if (Trim(baris) = '') or (Trim(baris)[1] = '#') then
      Continue;                          { lewati baris kosong dan komentar }
    tanggal := AmbilKolom(baris, ';');
    nama := AmbilKolom(baris, ';');
    sekolah := AmbilKolom(baris, ';');
    status := AmbilKolom(baris, ';');
    jalur := AmbilKolom(baris, ';');
    kode := AmbilKolom(baris, ';');
    yakin := AmbilKolom(baris, ';');
    rapor := AmbilKolom(baris, ';');
    { sisa baris = daftar jurusan }
    if UpperCase(nama) = cari then
    begin
      ketemu := true;
      writeln;
      writeln('  Tanggal ', tanggal, ' | ', nama, ' | ', sekolah, ' | ', status);
      writeln('  Jalur ', jalur, ' | Kepribadian ', kode, ' | Keyakinan ', yakin, ' | ', rapor);
      nomor := 0;
      while baris <> '' do
      begin
        Inc(nomor);
        writeln('    ', nomor, '. ', StringReplace(AmbilKolom(baris, '|'), '=', ' : ', []));
      end;
    end;
  end;
  CloseFile(f);

  if not ketemu then
    writeln('  Belum ada riwayat untuk nama ini.');
end;

end.
