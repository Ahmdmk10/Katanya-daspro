//unit penampil hasil
{ ==========================================================================
  UNIT uTampil  (file: uTampil.pas)
  --------------------------------------------------------------------------
  APA TUGAS UNIT INI?
    Semua bagian yang hanya MENAMPILKAN, tanpa bertanya ke user.
    Seperti penyaji restoran yang mengantar makanan jadi ke meja.
    Kalau ingin mengubah tampilan (lebar kolom, kalimat pesan, tanda "-"),
    cukup ubah file ini. Rumus di uHitung tidak ikut tersentuh.

  ISI UNIT INI (2 procedure)
    TampilkanRekomendasi  : tabel 5 jurusan, catatan, saran   (Bagian 6)
    TampilkanDaftarBidang : 11 bidang dan peminatannya         (menu 3)

  TIPS MERAPIKAN KOLOM
    writeln(x:5:2)          -> angka real lebar 5, 2 angka di belakang koma
    writeln(i:2)            -> angka integer lebar 2
    Copy(teks + SPASI, 1, 31) -> teks dipotong / ditambah spasi jadi 31 huruf

  DIPAKAI OLEH: TesMinatBakat.pas
  MEMAKAI     : uTipe (data), uUtil (UrutkanTurun)
  ========================================================================== }
unit uTampil;

{$mode objfpc}{$H+}

interface

uses
  SysUtils, uTipe, uUtil;

procedure TampilkanRekomendasi;
procedure TampilkanDaftarBidang;

implementation

{ ==========================================================================
  PROCEDURE 14. TampilkanRekomendasi        (flowchart Bagian 6)
  --------------------------------------------------------------------------
  Gunanya : menampilkan hasil akhir tes.
  Syarat  : HitungSkorAkhir (uHitung) sudah dipanggil.

  Langkah:
    1. Urutkan JurUji berdasarkan skorAkhir dengan UrutkanTurun
       (cadangan: skorMinat). Simpan urutan baru ke JurUji, karena
       SimpanRiwayat memakai urutan yang sama.
    2. jml := 5, atau nJurUji jika kurang dari 5.
    3. Tampilkan kepala hasil:
         Nama, Sekolah (jurusanSMA),
         Status : 1 -> 'masih sekolah, kelas X'
                  2 -> 'baru lulus'
                  3 -> 'sudah lulus X tahun (tahun)'
         Jalur (A / B), Kepribadian (kodeSiswa),
         Keyakinan + catatanKeyakinan.
    4. Tabel: No | Jurusan | Minat | Kepr. | Bakat | AKHIR
       Untuk setiap jurusan: cari nama bidangnya lewat peminatan
       (Jurusan.kodePeminatan -> Peminatan.kodeBidang -> Bidang.nama).
       Kolom Bakat: jika punyaRapor = false tulis "-", selain itu angkanya.
       Jika catatan tidak kosong, tampilkan di baris bawahnya.
    5. Pesan di bawah tabel:
         tanpa rapor              -> "Hasil tanpa data nilai akademik"
         status 3 dengan rapor    -> "Nilai rapor dari X tahun lalu,
                                      kemampuanmu sekarang bisa berbeda"
         semua                    -> "Hasil ini gambaran awal, bukan
                                      penilaian psikologis resmi"
    6. Jalur B : saran eksplorasi (open house, tanya guru BK,
                 ulangi tes 3 sampai 6 bulan lagi).
    7. Status 3: saran ikut try out UTBK dan ulang materi mapel pendukung.
  ========================================================================== }
procedure TampilkanRekomendasi;
var
  i, p, b, jml: integer;
  idx, urutBaru: TDaftarIndeks;
  nilai, cad: TDaftarNilai;
  namaBidang: string;

  { teks kolom Bakat: "-" jika skor bakat tidak dipakai }
  function BakatTeks(x: real): string;
  begin
    if Siswa.punyaRapor then
      BakatTeks := FormatFloat('0.00', x)
    else
      BakatTeks := '    -';
    BakatTeks := Copy('     ', 1, 5 - Length(BakatTeks)) + BakatTeks;
  end;

begin
  { urutkan jurusan yang diuji berdasarkan skor akhir }
  for i := 1 to nJurUji do
  begin
    idx[i] := i;
    nilai[i] := Jurusan[JurUji[i]].skorAkhir;
    cad[i] := Jurusan[JurUji[i]].skorMinat;
  end;
  UrutkanTurun(idx, nilai, cad, nJurUji);
  for i := 1 to nJurUji do
    urutBaru[i] := JurUji[idx[i]];
  for i := 1 to nJurUji do
    JurUji[i] := urutBaru[i];

  if nJurUji < MAKS_REKOMENDASI then
    jml := nJurUji
  else
    jml := MAKS_REKOMENDASI;

  writeln;
  writeln(GARIS);
  writeln('  HASIL REKOMENDASI JURUSAN');
  writeln(GARIS);
  writeln('  Nama         : ', Siswa.nama);
  writeln('  Sekolah      : ', Siswa.sekolah, ' (', Siswa.jurusanSMA, ')');
  case Siswa.status of
    1: writeln('  Status       : masih sekolah, kelas ', Siswa.kelas);
    2: writeln('  Status       : baru lulus');
  else
    writeln('  Status       : sudah lulus ', Siswa.lamaLulus, ' tahun (', Siswa.tahunLulus, ')');
  end;
  if Siswa.jalur = 'A' then
    writeln('  Jalur        : A (sudah tahu minat)')
  else
    writeln('  Jalur        : B (belum tahu minat)');
  writeln('  Kepribadian  : ', Siswa.kodeSiswa);
  writeln('  Keyakinan    : ', Siswa.keyakinan, ' (', Siswa.catatanKeyakinan, ')');
  writeln;
  writeln('  No  Jurusan                          Minat  Kepr.  Bakat  AKHIR');
  writeln('  --  -------------------------------  -----  -----  -----  -----');
  for i := 1 to jml do
  begin
    { cari nama bidang lewat peminatan }
    namaBidang := '';
    for p := 1 to nPeminatan do
      if Peminatan[p].kode = Jurusan[JurUji[i]].kodePeminatan then
        for b := 1 to nBidang do
          if Bidang[b].kode = Peminatan[p].kodeBidang then
            namaBidang := Bidang[b].nama;

    writeln('  ', i:2, '  ', Copy(Jurusan[JurUji[i]].nama + SPASI, 1, 31),
            '  ', Jurusan[JurUji[i]].skorMinat:5:2,
            '  ', Jurusan[JurUji[i]].skorKep:5:2,
            '  ', BakatTeks(Jurusan[JurUji[i]].skorBakat),
            '  ', Jurusan[JurUji[i]].skorAkhir:5:2);
    writeln('      bidang: ', namaBidang);
    if Jurusan[JurUji[i]].catatan <> '' then
      writeln('      catatan: ', Jurusan[JurUji[i]].catatan);
  end;

  writeln;
  if not Siswa.punyaRapor then
    writeln('  Hasil tanpa data nilai akademik (kolom Bakat ditulis "-").')
  else if (Siswa.status = 3) and (Siswa.lamaLulus >= 1) then
    writeln('  Nilai rapor dari ', Siswa.lamaLulus, ' tahun lalu, kemampuanmu sekarang bisa berbeda.');
  writeln('  Hasil ini adalah gambaran awal, bukan penilaian psikologis resmi.');
  writeln('  Diskusikan juga dengan guru BK dan orang tua.');

  if Siswa.jalur = 'B' then
  begin
    writeln;
    writeln('  Saran eksplorasi untukmu:');
    writeln('  - Ikut open house atau kelas coba jurusan di atas.');
    writeln('  - Tanyakan pengalaman kakak tingkat, alumni, atau guru BK.');
    writeln('  - Ulangi tes ini 3 sampai 6 bulan lagi setelah mencoba hal baru.');
  end;

  if Siswa.status = 3 then
  begin
    writeln;
    writeln('  Saran untukmu yang sudah lulus:');
    writeln('  - Ikut try out UTBK untuk mengukur kemampuan akademikmu sekarang.');
    writeln('  - Ulang materi mapel pendukung jurusan pilihanmu sebelum ujian masuk.');
  end;
end;

{ ==========================================================================
  PROCEDURE 17. TampilkanDaftarBidang       (menu 3)
  --------------------------------------------------------------------------
  Gunanya : menampilkan semua bidang beserta peminatannya, supaya user
            bisa melihat pilihan yang ada sebelum tes.
  Langkah:
    1. Untuk b dari 1 sampai nBidang:
         tampilkan nomor dan nama bidang.
         Untuk setiap peminatan p dengan kodeBidang = Bidang[b].kode:
           tampilkan '   - ' + nama peminatan.
  ========================================================================== }
procedure TampilkanDaftarBidang;
var
  b, p, j, jml: integer;
begin
  writeln;
  writeln(GARIS);
  writeln('  DAFTAR BIDANG DAN PEMINATAN');
  writeln(GARIS);
  for b := 1 to nBidang do
  begin
    writeln('  ', b, '. ', Bidang[b].nama, '  [kode RIASEC ', Bidang[b].kodeRIASEC, ']');
    for p := 1 to nPeminatan do
      if Peminatan[p].kodeBidang = Bidang[b].kode then
      begin
        jml := 0;
        for j := 1 to nJurusan do
          if Jurusan[j].kodePeminatan = Peminatan[p].kode then
            Inc(jml);
        writeln('     - ', Peminatan[p].nama, ' (', jml, ' jurusan)');
      end;
  end;
end;

end.
