//main program
{ ==========================================================================
  PROGRAM UTAMA TesMinatBakat  (file: TesMinatBakat.pas)
  --------------------------------------------------------------------------
  Tes Minat, Kepribadian, dan Bakat untuk Pemilihan Jurusan
  Untuk siswa sekolah, baru lulus, dan gap year.

  APA TUGAS FILE INI?
    Satu-satunya file yang DIJALANKAN. Isinya pendek, hanya mengatur
    URUTAN: kapan memanggil procedure dari unit mana. Seperti manajer
    restoran: tidak memasak sendiri, tapi mengatur pelayan, koki, penyaji.
    Baca file ini PALING PERTAMA, karena file ini adalah daftar isi
    seluruh program.

  BEDA "program" DAN "unit"
    program : diawali kata "program", punya begin ... end. utama,
              hasil compile-nya file .exe yang bisa dijalankan.
    unit    : diawali kata "unit", tidak bisa dijalankan sendiri,
              hasil compile-nya file .ppu dan .o (boleh diabaikan).

  CARA COMPILE
    Taruh ketujuh file .pas di satu folder, lalu jalankan:
      fpc TesMinatBakat.pas
    Free Pascal otomatis ikut meng-compile semua unit di "uses".

  PETA FILE
    TesMinatBakat.pas  menu + JalankanTes             (file ini)
    uTipe.pas     konstanta, record, variabel global  (kamus)
    uUtil.pas     InputNilai, AmbilKolom, ...         (alat bantu)
    uFile.pas     BacaSemuaData, Simpan/LihatRiwayat  (gudang)
    uHitung.pas   semua rumus                         (koki)
    uTes.pas      semua pertanyaan ke user            (pelayan)
    uTampil.pas   menampilkan hasil                   (penyaji)
    data/         6 file txt + riwayat.txt

  JUMLAH: 5 function + 18 procedure di seluruh program.

  TIGA BENTUK KOMENTAR DI PASCAL (semua diabaikan compiler)
    // teks        : komentar satu baris
    kurung kurawal : komentar beberapa baris, contoh pembuka dan penutup kotak ini
    (* teks *)     : sama seperti kurung kurawal; dipakai di DALAM komentar
                     kurung kurawal, karena kurung kurawal tidak boleh
                     ditumpuk di dalam kurung kurawal.
  Setiap function dan procedure punya kotak komentar berisi Gunanya,
  Masukan, Hasil, dan Langkah, lalu kodenya di bawah kotak itu.
  ========================================================================== }
{ Nama program TIDAK boleh "TesMinat", karena sudah dipakai sebagai nama
  procedure di uTes. Pascal tidak membedakan huruf besar dan kecil, jadi
  "tesminat" dan "TesMinat" dianggap nama yang sama dan compile gagal. }
program TesMinatBakat;

{$mode objfpc}{$H+}

{ "uses" = daftar unit yang dipakai. Urutan uTipe dulu, karena unit lain
  bergantung padanya. }
uses
  SysUtils,   { bawaan: SetCurrentDir, ExtractFilePath, FormatDateTime }
  uTipe,      { data bersama }
  uUtil,      { InputNilai }
  uFile,      { BacaSemuaData, SimpanRiwayat, LihatRiwayat }
  uHitung,    { ResetSkor, HitungSkorBidang, HitungSkorAkhir }
  uTes,       { IsiDataDiri sampai TesJurusan }
  uTampil;    { TampilkanRekomendasi, TampilkanDaftarBidang }

{ ==========================================================================
  PROCEDURE 18. JalankanTes                 (flowchart Bagian 2a sampai 6)
  --------------------------------------------------------------------------
  Gunanya : menjalankan satu tes lengkap dari awal sampai hasil, dan
            mengulanginya jika siswa ingin tes lagi.
  Urutannya SAMA untuk semua status (sekolah, baru lulus, gap year).
  Perbedaan status diatur di dalam masing-masing procedure.

  Langkah (huruf dalam kurung = penghubung di flowchart):
    repeat
      ResetSkor;                     (* uHitung: kosongkan sisa tes lama *)
      IsiDataDiri;                   (* uTes   (A) nama, status, kelas *)
      IsiNilaiRapor;                 (* uTes   (R) rapor, dilewati jika gap year tanpa rapor *)
      PilihJalur;                    (* uTes   Jalur A atau B *)
      if Siswa.jalur = 'A' then
        TesMinat;                    (* uTes   (B) hanya Jalur A *)
      TesKepribadian;                (* uTes   (K) semua siswa *)
      HitungSkorBidang;              (* uHitung *)
      PilihTigaBidang;               (* uTes *)
      TesPeminatan;                  (* uTes   (P) *)
      TesJurusan;                    (* uTes *)
      if nJurUji > 0 then
      begin
        HitungSkorAkhir;             (* uHitung (C) *)
        TampilkanRekomendasi;        (* uTampil *)
        SimpanRiwayat;               (* uFile *)
      end;
      tanya "Ulangi tes? 1 Ya 2 Tidak" dengan InputNilai(1, 2)
    until jawabannya 2;
  ========================================================================== }
procedure JalankanTes;
var
  ulang: boolean;
begin
  repeat
    ResetSkor;
    IsiDataDiri;
    IsiNilaiRapor;
    PilihJalur;
    if Siswa.jalur = 'A' then
      TesMinat;
    TesKepribadian;
    HitungSkorBidang;
    PilihTigaBidang;
    TesPeminatan;
    TesJurusan;
    if nJurUji > 0 then
    begin
      HitungSkorAkhir;
      TampilkanRekomendasi;
      SimpanRiwayat;
    end
    else
      writeln('  Data jurusan untuk peminatan ini belum ada di ', FILE_JURUSAN, '.');

    writeln;
    writeln('  Ulangi tes?  1 = Ya   2 = Tidak, kembali ke menu');
    ulang := InputNilai(1, 2) = 1;
  until not ulang;
end;

{ ==========================================================================
  BLOK UTAMA PROGRAM                        (flowchart Bagian 1)
  --------------------------------------------------------------------------
  Bagian "begin ... end." paling bawah adalah tempat program MULAI berjalan.

  Langkah:
    1. Randomize;
         menyiapkan angka acak. Dipanggil SEKALI saja, untuk AcakUrutan.
    2. SetCurrentDir(ExtractFilePath(ParamStr(0)));
         pindah ke folder tempat .exe berada, supaya folder data selalu
         ketemu walaupun program dijalankan dari IDE atau folder lain.
         ParamStr(0) = lokasi lengkap file .exe.
    3. if not BacaSemuaData then
         tampilkan "File data tidak ditemukan atau isinya tidak lengkap"
         dan Halt (hentikan program).
    4. Ulangi sampai user memilih 4 (M = kembali ke sini):
         tampilkan menu:
           1. Mulai Tes  2. Lihat Riwayat  3. Daftar Peminatan  4. Keluar
         baca pilihan sebagai teks, ubah ke angka dengan Val.
         case pilihan of
           1: JalankanTes;
           2: LihatRiwayat;
           3: TampilkanDaftarBidang;
           4: selesai := true;
         else tampilkan "Pilihan tidak valid".
    5. Tampilkan "Terima kasih".
  ========================================================================== }
var
  pilihan, kodeVal: integer;   { pilihan menu dan kode hasil Val }
  teksMenu: string;            { input menu dibaca sebagai teks dulu }
  selesai: boolean;            { true jika user memilih Keluar }

begin
  Randomize;
  SetCurrentDir(ExtractFilePath(ParamStr(0)));

  writeln(GARIS);
  writeln('  TES MINAT, KEPRIBADIAN, DAN BAKAT');
  writeln('  Membantu memilih jurusan kuliah yang cocok');
  writeln(GARIS);

  if not BacaSemuaData then
  begin
    writeln('  File data tidak ditemukan atau isinya tidak lengkap.');
    writeln('  Pastikan folder "data" berisi bidang.txt, peminatan.txt, jurusan.txt,');
    writeln('  pertanyaan.txt, mapel.txt, dan riasec.txt, di samping program ini.');
    write('  Tekan Enter untuk keluar...');
    readln;
    Halt;
  end;

  writeln('  Data terbaca: ', nBidang, ' bidang, ', nPeminatan, ' peminatan, ',
          nJurusan, ' jurusan, ', nSoal, ' pernyataan.');

  selesai := false;
  repeat
    writeln;
    writeln(GARIS);
    writeln('  MENU UTAMA');
    writeln(GARIS);
    writeln('  1. Mulai Tes');
    writeln('  2. Lihat Riwayat');
    writeln('  3. Daftar Bidang dan Peminatan');
    writeln('  4. Keluar');
    write('  Pilihan: ');
    readln(teksMenu);
    Val(Trim(teksMenu), pilihan, kodeVal);
    if kodeVal <> 0 then
      pilihan := 0;                { bukan angka: dianggap tidak valid }

    case pilihan of
      1: JalankanTes;
      2: LihatRiwayat;
      3: TampilkanDaftarBidang;
      4: selesai := true;
    else
      writeln('  Pilihan tidak valid.');
    end;
  until selesai;

  writeln;
  writeln('  Terima kasih sudah memakai program ini. Semoga sukses!');
end.
