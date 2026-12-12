/// Satu bagian (pasal) dalam dokumen hukum.
class LegalSection {
  final String title;
  final List<String> paragraphs;
  final List<String> bullets;

  const LegalSection({
    required this.title,
    this.paragraphs = const [],
    this.bullets = const [],
  });
}

/// Satu dokumen hukum (Ketentuan Layanan atau Kebijakan Privasi).
class LegalDocument {
  final String title;
  final String updated;
  final String intro;
  final List<LegalSection> sections;

  const LegalDocument({
    required this.title,
    required this.updated,
    required this.intro,
    required this.sections,
  });
}

class LegalTexts {
  LegalTexts._();

  // ===========================================================
  // ISI BAGIAN INI SEBELUM APLIKASI DIRILIS
  // ===========================================================
  static const appName = 'PIVOT';
  static const organizer =
      'Tim Pengembang PIVOT, Program Studi [NAMA PRODI KAMU]';
  static const contactEmail = '[EMAIL AKTIF KAMU]';
  static const updated = '12 Desember 2026';
  // ===========================================================

  // -----------------------------------------------------------
  // KETENTUAN LAYANAN
  // -----------------------------------------------------------
  static const terms = LegalDocument(
    title: 'Ketentuan Layanan',
    updated: updated,
    intro:
        '$appName adalah aplikasi asesmen minat dan bakat untuk siswa yang '
        'dikelola oleh $organizer. Dengan membuat akun atau menggunakan '
        'aplikasi ini, Anda menyetujui ketentuan berikut.',
    sections: [
      LegalSection(
        title: 'Layanan dan Akun',
        paragraphs: [
          '$appName menyediakan tes minat berisi 60 pernyataan (model '
              'RIASEC) beserta profil minat dan saran bidang studi atau '
              'pekerjaan, untuk siswa SMA, SMK, atau sederajat. Pengguna '
              'di bawah 18 tahun wajib menggunakan aplikasi dengan '
              'sepengetahuan orang tua atau wali. Data yang Anda berikan '
              'harus benar, satu akun hanya untuk satu orang, dan Anda '
              'bertanggung jawab menjaga kerahasiaan kata sandi serta '
              'aktivitas di akun Anda.',
        ],
      ),
      LegalSection(
        title: 'Pengerjaan Tes dan Hasil',
        paragraphs: [
          'Jawab dengan jujur dan mandiri dalam waktu 25 menit. Jika waktu '
              'habis, Anda dapat lanjut dengan tambahan 5 menit (satu '
              'kali); jika memilih keluar, jawaban dihapus dan tes tidak '
              'tercatat di riwayat. Tes yang belum selesai disimpan di '
              'perangkat dan dapat dilanjutkan atau diulang dari awal. '
              'Hasil bersifat indikatif, bukan diagnosis psikologis dan '
              'bukan satu-satunya dasar memilih jurusan atau karier, '
              'sehingga sebaiknya didiskusikan dengan guru BK atau orang '
              'tua.',
        ],
      ),
      LegalSection(
        title: 'Larangan dan Hak Cipta',
        paragraphs: [
          'Dilarang memakai identitas palsu, meminta orang lain menjawab '
              'tes, mengakses sistem tanpa izin, mengganggu layanan, atau '
              'menyalin soal dan isi aplikasi tanpa izin. Seluruh konten '
              'aplikasi milik $organizer.',
        ],
      ),
      LegalSection(
        title: 'Tanggung Jawab, Perubahan, dan Kontak',
        paragraphs: [
          'Layanan disediakan sebagaimana adanya dan dapat berubah atau '
              'terhenti sewaktu-waktu. Kami tidak bertanggung jawab atas '
              'keputusan yang Anda ambil berdasarkan hasil tes, dapat '
              'menangguhkan akun yang melanggar ketentuan, dan dapat '
              'memperbarui ketentuan ini sewaktu-waktu. Ketentuan ini '
              'tunduk pada hukum Republik Indonesia. Pertanyaan: '
              '$contactEmail.',
        ],
      ),
    ],
  );

  // -----------------------------------------------------------
  // KEBIJAKAN PRIVASI
  // -----------------------------------------------------------
  static const privacy = LegalDocument(
    title: 'Kebijakan Privasi',
    updated: updated,
    intro:
        'Kebijakan ini menjelaskan bagaimana $organizer mengelola data '
        'pribadi Anda di $appName, sesuai UU No. 27 Tahun 2022 tentang '
        'Pelindungan Data Pribadi (UU PDP).',
    sections: [
      LegalSection(
        title: 'Data yang Dikumpulkan',
        paragraphs: [
          'Kami mengumpulkan data akun (nama, tanggal lahir, email, dan '
              'kata sandi yang disimpan terenkripsi sehingga tidak dapat '
              'dibaca siapa pun), data profil (nomor WhatsApp, sekolah, '
              'jenjang, kelas, kota atau kabupaten), serta data tes '
              '(jawaban, skor minat, dan riwayat hasil). Aplikasi tidak '
              'mengumpulkan lokasi, kontak, atau foto Anda. Token masuk, '
              'jawaban tes yang belum selesai, dan salinan soal juga '
              'disimpan di perangkat agar tes dapat dilanjutkan, termasuk '
              'saat koneksi terputus. Token masuk dihapus saat Anda keluar '
              'dari akun.',
        ],
      ),
      LegalSection(
        title: 'Penggunaan dan Pembagian Data',
        paragraphs: [
          'Data dipakai untuk mengelola akun, menjalankan tes dan '
              'menampilkan hasil, menjaga keamanan, serta memperbaiki '
              'layanan, berdasarkan persetujuan Anda saat mendaftar. Kami '
              'tidak menjual data Anda. Data hanya dibagikan kepada '
              'penyedia server yang bekerja atas nama kami, pihak sekolah '
              'jika ada kerja sama yang Anda setujui, atau aparat '
              'berwenang bila diwajibkan hukum.',
        ],
      ),
      LegalSection(
        title: 'Keamanan dan Penyimpanan',
        paragraphs: [
          'Kami melindungi data dengan enkripsi kata sandi, pembatasan '
              'akses, masa berlaku token, dan pembatasan percobaan masuk. '
              'Data disimpan selama akun aktif, lalu dihapus atau '
              'dianonimkan setelah Anda meminta penghapusan, kecuali '
              'hukum mewajibkan lain.',
        ],
      ),
      LegalSection(
        title: 'Hak Anda dan Kontak',
        paragraphs: [
          'Anda berhak mengakses, memperbaiki, dan meminta penghapusan '
              'data, serta menarik persetujuan. Data pengguna di bawah 18 '
              'tahun diproses dengan persetujuan orang tua atau wali, yang '
              'juga dapat mengajukan hak tersebut atas data anaknya. '
              'Kebijakan ini dapat diperbarui sewaktu-waktu. Hubungi kami '
              'di $contactEmail.',
        ],
      ),
    ],
  );
}