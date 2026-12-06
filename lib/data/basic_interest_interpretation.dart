/// Tingkat skor Basic Interest (B1).
enum BasicInterestLevel { sangatTinggi, tinggi, sedang, rendah }

extension BasicInterestLevelLabel on BasicInterestLevel {
  String get label {
    switch (this) {
      case BasicInterestLevel.sangatTinggi:
        return 'Sangat Tinggi';
      case BasicInterestLevel.tinggi:
        return 'Tinggi';
      case BasicInterestLevel.sedang:
        return 'Sedang';
      case BasicInterestLevel.rendah:
        return 'Rendah';
    }
  }
}

/// Batas tingkat sesuai B1, dibaca dari persen Basic Interest hasil scoring:
/// Sangat Tinggi >= 80, Tinggi > 50 dan < 80, Sedang 30 sampai 50
/// (batas atas 50 termasuk Sedang), Rendah < 30.
BasicInterestLevel basicInterestLevelFromPercent(num percent) {
  if (percent >= 80) return BasicInterestLevel.sangatTinggi;
  if (percent > 50) return BasicInterestLevel.tinggi;
  if (percent >= 30) return BasicInterestLevel.sedang;
  return BasicInterestLevel.rendah;
}

class BasicInterestInterpretation {
  final String code;

  /// Nama dalam bahasa Indonesia, contoh: Konstruksi.
  final String nameId;

  /// Baris "Deskripsi" pada dokumen (keterangan minatnya, bukan hasil pengguna).
  final String description;
  final String sangatTinggi;
  final String tinggi;
  final String sedang;
  final String rendah;

  const BasicInterestInterpretation({
    required this.code,
    required this.nameId,
    required this.description,
    required this.sangatTinggi,
    required this.tinggi,
    required this.sedang,
    required this.rendah,
  });

  String textFor(BasicInterestLevel level) {
    switch (level) {
      case BasicInterestLevel.sangatTinggi:
        return sangatTinggi;
      case BasicInterestLevel.tinggi:
        return tinggi;
      case BasicInterestLevel.sedang:
        return sedang;
      case BasicInterestLevel.rendah:
        return rendah;
    }
  }
}

/// B1: 20 Basic Interest x 4 tingkat skor.
const Map<String, BasicInterestInterpretation> basicInterestInterpretations = {
  'CONS': BasicInterestInterpretation(
    code: 'CONS',
    nameId: 'Konstruksi',
    description: 'Minat pada kegiatan membangun, merakit, dan memperbaiki benda atau '
        'bangunan secara langsung dengan tangan dan peralatan, seperti membuat '
        'pagar, membuat lemari, atau memperbaiki perabot.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan membangun, merakit, dan memperbaiki benda '
        'dengan tangan dan peralatan. Minat ini tergolong sangat kuat dan layak '
        'menjadi pertimbangan utama saat memilih jurusan dan karier. Praktik '
        'pertukangan, proyek prakarya, atau kegiatan bengkel sekolah bisa '
        'membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan membangun, merakit, dan memperbaiki benda dengan '
        'tangan dan peralatan. Bidang ini patut dijajaki lebih jauh sebagai salah '
        'satu pilihan jurusan atau karier. Praktik pertukangan, proyek prakarya, '
        'atau kegiatan bengkel sekolah bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan membangun, merakit, dan memperbaiki '
        'benda dengan tangan dan peralatan. Kamu mungkin bisa menjalaninya, tetapi '
        'kegiatan ini belum menjadi sumber semangat utamamu. Pengalaman langsung '
        'dapat membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan membangun, merakit, dan memperbaiki '
        'benda dengan tangan dan peralatan. Bidang ini sebaiknya tidak dijadikan '
        'pilihan utama, kecuali ada pertimbangan lain yang kuat. Minat yang rendah '
        'tidak berarti kamu tidak mampu melakukannya.',
  ),
  'ENGI': BasicInterestInterpretation(
    code: 'ENGI',
    nameId: 'Rekayasa Teknik',
    description: 'Minat pada kegiatan merancang, mengembangkan, dan menyempurnakan bangunan, '
        'material, mesin, atau proses produksi dengan prinsip ilmiah dan teknis.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan merancang dan menyempurnakan bangunan, '
        'material, atau sistem produksi. Minat ini tergolong sangat kuat dan layak '
        'menjadi pertimbangan utama saat memilih jurusan dan karier. Lomba robotik, '
        'kompetisi sains dan teknik, atau proyek rancang bangun bisa membantumu '
        'mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan merancang dan menyempurnakan bangunan, material, '
        'atau sistem produksi. Bidang ini patut dijajaki lebih jauh sebagai salah '
        'satu pilihan jurusan atau karier. Lomba robotik, kompetisi sains dan '
        'teknik, atau proyek rancang bangun bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan merancang dan menyempurnakan bangunan, '
        'material, atau sistem produksi. Kamu mungkin bisa menjalaninya, tetapi '
        'kegiatan ini belum menjadi sumber semangat utamamu. Pengalaman langsung '
        'dapat membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan merancang dan menyempurnakan bangunan, '
        'material, atau sistem produksi. Bidang ini sebaiknya tidak dijadikan '
        'pilihan utama, kecuali ada pertimbangan lain yang kuat. Minat yang rendah '
        'tidak berarti kamu tidak mampu melakukannya.',
  ),
  'MECH': BasicInterestInterpretation(
    code: 'MECH',
    nameId: 'Mekanik',
    description: 'Minat pada kegiatan memeriksa, merawat, dan memperbaiki mesin serta '
        'peralatan mekanis, seperti mesin mobil, pesawat, atau generator.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan merawat dan memperbaiki mesin serta '
        'peralatan mekanis. Minat ini tergolong sangat kuat dan layak menjadi '
        'pertimbangan utama saat memilih jurusan dan karier. Praktik di bengkel, '
        'membongkar dan merakit mesin sederhana, atau magang di tempat servis bisa '
        'membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan merawat dan memperbaiki mesin serta peralatan '
        'mekanis. Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan '
        'jurusan atau karier. Praktik di bengkel, membongkar dan merakit mesin '
        'sederhana, atau magang di tempat servis bisa membantumu mengasah minat '
        'ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan merawat dan memperbaiki mesin serta '
        'peralatan mekanis. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini '
        'belum menjadi sumber semangat utamamu. Pengalaman langsung dapat '
        'membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan merawat dan memperbaiki mesin serta '
        'peralatan mekanis. Bidang ini sebaiknya tidak dijadikan pilihan utama, '
        'kecuali ada pertimbangan lain yang kuat. Minat yang rendah tidak berarti '
        'kamu tidak mampu melakukannya.',
  ),
  'TRAN': BasicInterestInterpretation(
    code: 'TRAN',
    nameId: 'Transportasi',
    description: 'Minat pada kegiatan mengemudikan atau mengoperasikan kendaraan dan moda '
        'transportasi, seperti bus, truk, kereta api, kapal, atau pesawat.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan mengemudikan dan mengoperasikan kendaraan '
        'atau moda transportasi. Minat ini tergolong sangat kuat dan layak menjadi '
        'pertimbangan utama saat memilih jurusan dan karier. Cari tahu tentang '
        'sekolah tinggi transportasi, penerbangan, atau pelayaran, serta lisensi '
        'yang dibutuhkan tiap profesi.',
    tinggi: 'Kamu menyukai kegiatan mengemudikan dan mengoperasikan kendaraan atau moda '
        'transportasi. Bidang ini patut dijajaki lebih jauh sebagai salah satu '
        'pilihan jurusan atau karier. Cari tahu tentang sekolah tinggi '
        'transportasi, penerbangan, atau pelayaran, serta lisensi yang dibutuhkan '
        'tiap profesi.',
    sedang: 'Kamu cukup netral terhadap kegiatan mengemudikan dan mengoperasikan '
        'kendaraan atau moda transportasi. Kamu mungkin bisa menjalaninya, tetapi '
        'kegiatan ini belum menjadi sumber semangat utamamu. Pengalaman langsung '
        'dapat membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan mengemudikan dan mengoperasikan '
        'kendaraan atau moda transportasi. Bidang ini sebaiknya tidak dijadikan '
        'pilihan utama, kecuali ada pertimbangan lain yang kuat. Minat yang rendah '
        'tidak berarti kamu tidak mampu melakukannya.',
  ),
  'MATH': BasicInterestInterpretation(
    code: 'MATH',
    nameId: 'Matematika',
    description: 'Minat pada kegiatan memecahkan soal, mempelajari teori, dan menerapkan '
        'rumus matematika untuk menyelesaikan masalah.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan berhitung, bernalar dengan angka, dan '
        'memecahkan soal matematika. Minat ini tergolong sangat kuat dan layak '
        'menjadi pertimbangan utama saat memilih jurusan dan karier. Olimpiade '
        'matematika, klub pemrograman, atau latihan soal penalaran bisa membantumu '
        'mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan berhitung, bernalar dengan angka, dan memecahkan '
        'soal matematika. Bidang ini patut dijajaki lebih jauh sebagai salah satu '
        'pilihan jurusan atau karier. Olimpiade matematika, klub pemrograman, atau '
        'latihan soal penalaran bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan berhitung, bernalar dengan angka, dan '
        'memecahkan soal matematika. Kamu mungkin bisa menjalaninya, tetapi '
        'kegiatan ini belum menjadi sumber semangat utamamu. Pengalaman langsung '
        'dapat membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan berhitung, bernalar dengan angka, dan '
        'memecahkan soal matematika. Bidang ini sebaiknya tidak dijadikan pilihan '
        'utama, kecuali ada pertimbangan lain yang kuat. Minat yang rendah tidak '
        'berarti kamu tidak mampu melakukannya.',
  ),
  'MEDI': BasicInterestInterpretation(
    code: 'MEDI',
    nameId: 'Ilmu Kesehatan',
    description: 'Minat pada kegiatan menyelidiki penyebab penyakit, efek obat, serta cara '
        'pencegahan dan pengobatannya.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan menyelidiki penyakit, obat, dan cara menjaga '
        'kesehatan. Minat ini tergolong sangat kuat dan layak menjadi pertimbangan '
        'utama saat memilih jurusan dan karier. Kegiatan PMR, pendalaman biologi, '
        'atau membaca artikel kesehatan tepercaya bisa membantumu mengasah minat '
        'ini.',
    tinggi: 'Kamu menyukai kegiatan menyelidiki penyakit, obat, dan cara menjaga '
        'kesehatan. Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan '
        'jurusan atau karier. Kegiatan PMR, pendalaman biologi, atau membaca '
        'artikel kesehatan tepercaya bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan menyelidiki penyakit, obat, dan cara '
        'menjaga kesehatan. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini '
        'belum menjadi sumber semangat utamamu. Pengalaman langsung dapat '
        'membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan menyelidiki penyakit, obat, dan cara '
        'menjaga kesehatan. Bidang ini sebaiknya tidak dijadikan pilihan utama, '
        'kecuali ada pertimbangan lain yang kuat. Minat yang rendah tidak berarti '
        'kamu tidak mampu melakukannya.',
  ),
  'PHYS': BasicInterestInterpretation(
    code: 'PHYS',
    nameId: 'Ilmu Alam',
    description: 'Minat pada kegiatan mempelajari fenomena alam, seperti benda langit, '
        'struktur bumi, gempa bumi, dan sifat materi.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan mempelajari fenomena alam seperti benda '
        'langit, bumi, dan materi. Minat ini tergolong sangat kuat dan layak '
        'menjadi pertimbangan utama saat memilih jurusan dan karier. Olimpiade '
        'fisika, kebumian, atau astronomi, klub astronomi, dan eksperimen sains '
        'bisa membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan mempelajari fenomena alam seperti benda langit, '
        'bumi, dan materi. Bidang ini patut dijajaki lebih jauh sebagai salah satu '
        'pilihan jurusan atau karier. Olimpiade fisika, kebumian, atau astronomi, '
        'klub astronomi, dan eksperimen sains bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan mempelajari fenomena alam seperti '
        'benda langit, bumi, dan materi. Kamu mungkin bisa menjalaninya, tetapi '
        'kegiatan ini belum menjadi sumber semangat utamamu. Pengalaman langsung '
        'dapat membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan mempelajari fenomena alam seperti benda '
        'langit, bumi, dan materi. Bidang ini sebaiknya tidak dijadikan pilihan '
        'utama, kecuali ada pertimbangan lain yang kuat. Minat yang rendah tidak '
        'berarti kamu tidak mampu melakukannya.',
  ),
  'SSCI': BasicInterestInterpretation(
    code: 'SSCI',
    nameId: 'Ilmu Sosial',
    description: 'Minat pada kegiatan meneliti perilaku manusia dan persoalan masyarakat, '
        'seperti kemiskinan, pendidikan, kebijakan publik, dan prasangka.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan meneliti perilaku manusia dan persoalan '
        'masyarakat. Minat ini tergolong sangat kuat dan layak menjadi pertimbangan '
        'utama saat memilih jurusan dan karier. Karya ilmiah remaja bidang sosial, '
        'lomba debat, atau membaca tentang isu sosial bisa membantumu mengasah '
        'minat ini.',
    tinggi: 'Kamu menyukai kegiatan meneliti perilaku manusia dan persoalan masyarakat. '
        'Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan jurusan '
        'atau karier. Karya ilmiah remaja bidang sosial, lomba debat, atau membaca '
        'tentang isu sosial bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan meneliti perilaku manusia dan '
        'persoalan masyarakat. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini '
        'belum menjadi sumber semangat utamamu. Pengalaman langsung dapat '
        'membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan meneliti perilaku manusia dan persoalan '
        'masyarakat. Bidang ini sebaiknya tidak dijadikan pilihan utama, kecuali '
        'ada pertimbangan lain yang kuat. Minat yang rendah tidak berarti kamu '
        'tidak mampu melakukannya.',
  ),
  'ARTS': BasicInterestInterpretation(
    code: 'ARTS',
    nameId: 'Seni',
    description: 'Minat pada kegiatan menggambar, melukis, dan membuat karya seni visual '
        'seperti sketsa atau ilustrasi.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan menggambar, melukis, dan membuat karya seni '
        'visual. Minat ini tergolong sangat kuat dan layak menjadi pertimbangan '
        'utama saat memilih jurusan dan karier. Membuat portofolio karya serta '
        'mengikuti lomba atau ekstrakurikuler seni rupa bisa membantumu mengasah '
        'minat ini.',
    tinggi: 'Kamu menyukai kegiatan menggambar, melukis, dan membuat karya seni visual. '
        'Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan jurusan '
        'atau karier. Membuat portofolio karya serta mengikuti lomba atau '
        'ekstrakurikuler seni rupa bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan menggambar, melukis, dan membuat karya '
        'seni visual. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini belum '
        'menjadi sumber semangat utamamu. Pengalaman langsung dapat membantumu '
        'memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan menggambar, melukis, dan membuat karya '
        'seni visual. Bidang ini sebaiknya tidak dijadikan pilihan utama, kecuali '
        'ada pertimbangan lain yang kuat. Minat yang rendah tidak berarti kamu '
        'tidak mampu melakukannya.',
  ),
  'DESI': BasicInterestInterpretation(
    code: 'DESI',
    nameId: 'Desain',
    description: 'Minat pada kegiatan merancang benda, ruang, atau tata tampilan yang indah '
        'sekaligus fungsional, seperti furnitur, tata panggung, atau tata letak '
        'pameran.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan merancang benda, ruang, dan tata tampilan '
        'yang indah sekaligus fungsional. Minat ini tergolong sangat kuat dan layak '
        'menjadi pertimbangan utama saat memilih jurusan dan karier. Mendesain '
        'ulang kamar, membuat maket, atau menjadi panitia dekorasi acara bisa '
        'membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan merancang benda, ruang, dan tata tampilan yang '
        'indah sekaligus fungsional. Bidang ini patut dijajaki lebih jauh sebagai '
        'salah satu pilihan jurusan atau karier. Mendesain ulang kamar, membuat '
        'maket, atau menjadi panitia dekorasi acara bisa membantumu mengasah minat '
        'ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan merancang benda, ruang, dan tata '
        'tampilan yang indah sekaligus fungsional. Kamu mungkin bisa menjalaninya, '
        'tetapi kegiatan ini belum menjadi sumber semangat utamamu. Pengalaman '
        'langsung dapat membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan merancang benda, ruang, dan tata '
        'tampilan yang indah sekaligus fungsional. Bidang ini sebaiknya tidak '
        'dijadikan pilihan utama, kecuali ada pertimbangan lain yang kuat. Minat '
        'yang rendah tidak berarti kamu tidak mampu melakukannya.',
  ),
  'WRIT': BasicInterestInterpretation(
    code: 'WRIT',
    nameId: 'Menulis',
    description: 'Minat pada kegiatan menulis cerita, novel, dan karya tulis kreatif '
        'lainnya.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan menulis cerita dan karya tulis kreatif. '
        'Minat ini tergolong sangat kuat dan layak menjadi pertimbangan utama saat '
        'memilih jurusan dan karier. Rutin menulis di blog, mengikuti lomba cerpen, '
        'atau ekstrakurikuler jurnalistik bisa membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan menulis cerita dan karya tulis kreatif. Bidang ini '
        'patut dijajaki lebih jauh sebagai salah satu pilihan jurusan atau karier. '
        'Rutin menulis di blog, mengikuti lomba cerpen, atau ekstrakurikuler '
        'jurnalistik bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan menulis cerita dan karya tulis '
        'kreatif. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini belum menjadi '
        'sumber semangat utamamu. Pengalaman langsung dapat membantumu memastikan '
        'apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan menulis cerita dan karya tulis kreatif. '
        'Bidang ini sebaiknya tidak dijadikan pilihan utama, kecuali ada '
        'pertimbangan lain yang kuat. Minat yang rendah tidak berarti kamu tidak '
        'mampu melakukannya.',
  ),
  'COUN': BasicInterestInterpretation(
    code: 'COUN',
    nameId: 'Konseling',
    description: 'Minat pada kegiatan mendampingi dan membantu orang yang sedang menghadapi '
        'masalah pribadi, keluarga, atau hubungan dengan orang lain.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan mendengarkan dan membantu orang menghadapi '
        'masalah pribadinya. Minat ini tergolong sangat kuat dan layak menjadi '
        'pertimbangan utama saat memilih jurusan dan karier. Menjadi konselor '
        'sebaya, ikut kegiatan relawan, atau mempelajari dasar-dasar psikologi bisa '
        'membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan mendengarkan dan membantu orang menghadapi masalah '
        'pribadinya. Bidang ini patut dijajaki lebih jauh sebagai salah satu '
        'pilihan jurusan atau karier. Menjadi konselor sebaya, ikut kegiatan '
        'relawan, atau mempelajari dasar-dasar psikologi bisa membantumu mengasah '
        'minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan mendengarkan dan membantu orang '
        'menghadapi masalah pribadinya. Kamu mungkin bisa menjalaninya, tetapi '
        'kegiatan ini belum menjadi sumber semangat utamamu. Pengalaman langsung '
        'dapat membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan mendengarkan dan membantu orang '
        'menghadapi masalah pribadinya. Bidang ini sebaiknya tidak dijadikan '
        'pilihan utama, kecuali ada pertimbangan lain yang kuat. Minat yang rendah '
        'tidak berarti kamu tidak mampu melakukannya.',
  ),
  'CSER': BasicInterestInterpretation(
    code: 'CSER',
    nameId: 'Layanan Pelanggan',
    description: 'Minat pada kegiatan menyambut, melayani, dan membantu pelanggan atau '
        'klien, misalnya menjawab pertanyaan atau membantu merencanakan acara.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan melayani dan membantu pelanggan atau klien. '
        'Minat ini tergolong sangat kuat dan layak menjadi pertimbangan utama saat '
        'memilih jurusan dan karier. Menjadi panitia penerima tamu, bekerja paruh '
        'waktu di toko, atau aktif di OSIS bisa membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan melayani dan membantu pelanggan atau klien. Bidang '
        'ini patut dijajaki lebih jauh sebagai salah satu pilihan jurusan atau '
        'karier. Menjadi panitia penerima tamu, bekerja paruh waktu di toko, atau '
        'aktif di OSIS bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan melayani dan membantu pelanggan atau '
        'klien. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini belum menjadi '
        'sumber semangat utamamu. Pengalaman langsung dapat membantumu memastikan '
        'apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan melayani dan membantu pelanggan atau '
        'klien. Bidang ini sebaiknya tidak dijadikan pilihan utama, kecuali ada '
        'pertimbangan lain yang kuat. Minat yang rendah tidak berarti kamu tidak '
        'mampu melakukannya.',
  ),
  'TEAC': BasicInterestInterpretation(
    code: 'TEAC',
    nameId: 'Mengajar',
    description: 'Minat pada kegiatan mengajar, menjelaskan, dan membimbing orang lain agar '
        'bisa memahami atau melakukan sesuatu.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan mengajar dan menjelaskan sesuatu kepada '
        'orang lain. Minat ini tergolong sangat kuat dan layak menjadi pertimbangan '
        'utama saat memilih jurusan dan karier. Menjadi tutor sebaya, mengajari '
        'adik atau teman, atau menjadi mentor ekstrakurikuler bisa membantumu '
        'mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan mengajar dan menjelaskan sesuatu kepada orang lain. '
        'Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan jurusan '
        'atau karier. Menjadi tutor sebaya, mengajari adik atau teman, atau menjadi '
        'mentor ekstrakurikuler bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan mengajar dan menjelaskan sesuatu '
        'kepada orang lain. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini '
        'belum menjadi sumber semangat utamamu. Pengalaman langsung dapat '
        'membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan mengajar dan menjelaskan sesuatu kepada '
        'orang lain. Bidang ini sebaiknya tidak dijadikan pilihan utama, kecuali '
        'ada pertimbangan lain yang kuat. Minat yang rendah tidak berarti kamu '
        'tidak mampu melakukannya.',
  ),
  'LAWG': BasicInterestInterpretation(
    code: 'LAWG',
    nameId: 'Hukum dan Pemerintahan',
    description: 'Minat pada kegiatan beradu argumen, menyelesaikan sengketa, dan memutuskan '
        'kebijakan dalam bidang hukum, pemerintahan, dan politik.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan berargumen, menyelesaikan sengketa, dan '
        'memutuskan kebijakan. Minat ini tergolong sangat kuat dan layak menjadi '
        'pertimbangan utama saat memilih jurusan dan karier. Lomba debat, simulasi '
        'sidang (moot court), Model United Nations, atau kepengurusan OSIS bisa '
        'membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan berargumen, menyelesaikan sengketa, dan memutuskan '
        'kebijakan. Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan '
        'jurusan atau karier. Lomba debat, simulasi sidang (moot court), Model '
        'United Nations, atau kepengurusan OSIS bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan berargumen, menyelesaikan sengketa, '
        'dan memutuskan kebijakan. Kamu mungkin bisa menjalaninya, tetapi kegiatan '
        'ini belum menjadi sumber semangat utamamu. Pengalaman langsung dapat '
        'membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan berargumen, menyelesaikan sengketa, dan '
        'memutuskan kebijakan. Bidang ini sebaiknya tidak dijadikan pilihan utama, '
        'kecuali ada pertimbangan lain yang kuat. Minat yang rendah tidak berarti '
        'kamu tidak mampu melakukannya.',
  ),
  'MANA': BasicInterestInterpretation(
    code: 'MANA',
    nameId: 'Manajemen',
    description: 'Minat pada kegiatan mengelola organisasi, mengawasi pekerjaan orang lain, '
        'dan memegang posisi pimpinan.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan mengelola organisasi dan memimpin orang '
        'lain. Minat ini tergolong sangat kuat dan layak menjadi pertimbangan utama '
        'saat memilih jurusan dan karier. Menjadi pengurus OSIS atau organisasi, '
        'ketua panitia, atau mengelola usaha kecil bisa membantumu mengasah minat '
        'ini.',
    tinggi: 'Kamu menyukai kegiatan mengelola organisasi dan memimpin orang lain. '
        'Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan jurusan '
        'atau karier. Menjadi pengurus OSIS atau organisasi, ketua panitia, atau '
        'mengelola usaha kecil bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan mengelola organisasi dan memimpin '
        'orang lain. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini belum '
        'menjadi sumber semangat utamamu. Pengalaman langsung dapat membantumu '
        'memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan mengelola organisasi dan memimpin orang '
        'lain. Bidang ini sebaiknya tidak dijadikan pilihan utama, kecuali ada '
        'pertimbangan lain yang kuat. Minat yang rendah tidak berarti kamu tidak '
        'mampu melakukannya.',
  ),
  'SALE': BasicInterestInterpretation(
    code: 'SALE',
    nameId: 'Penjualan dan Pemasaran',
    description: 'Minat pada kegiatan membujuk pelanggan, mempromosikan, dan menjual produk '
        'atau jasa.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan mempromosikan dan menjual produk atau jasa. '
        'Minat ini tergolong sangat kuat dan layak menjadi pertimbangan utama saat '
        'memilih jurusan dan karier. Berjualan daring, ikut bazar sekolah, atau '
        'mengelola media sosial untuk promosi bisa membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan mempromosikan dan menjual produk atau jasa. Bidang '
        'ini patut dijajaki lebih jauh sebagai salah satu pilihan jurusan atau '
        'karier. Berjualan daring, ikut bazar sekolah, atau mengelola media sosial '
        'untuk promosi bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan mempromosikan dan menjual produk atau '
        'jasa. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini belum menjadi '
        'sumber semangat utamamu. Pengalaman langsung dapat membantumu memastikan '
        'apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan mempromosikan dan menjual produk atau '
        'jasa. Bidang ini sebaiknya tidak dijadikan pilihan utama, kecuali ada '
        'pertimbangan lain yang kuat. Minat yang rendah tidak berarti kamu tidak '
        'mampu melakukannya.',
  ),
  'COMP': BasicInterestInterpretation(
    code: 'COMP',
    nameId: 'Komputer',
    description: 'Minat pada kegiatan membuat basis data, memantau kinerja sistem komputer, '
        'serta mendiagnosis dan mengatasi masalah perangkat keras dan perangkat '
        'lunak.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan mengelola, memantau, dan memperbaiki sistem '
        'komputer. Minat ini tergolong sangat kuat dan layak menjadi pertimbangan '
        'utama saat memilih jurusan dan karier. Belajar pemrograman, merakit '
        'komputer, atau mengikuti lomba TIK bisa membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan mengelola, memantau, dan memperbaiki sistem '
        'komputer. Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan '
        'jurusan atau karier. Belajar pemrograman, merakit komputer, atau mengikuti '
        'lomba TIK bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan mengelola, memantau, dan memperbaiki '
        'sistem komputer. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini belum '
        'menjadi sumber semangat utamamu. Pengalaman langsung dapat membantumu '
        'memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan mengelola, memantau, dan memperbaiki '
        'sistem komputer. Bidang ini sebaiknya tidak dijadikan pilihan utama, '
        'kecuali ada pertimbangan lain yang kuat. Minat yang rendah tidak berarti '
        'kamu tidak mampu melakukannya.',
  ),
  'FINA': BasicInterestInterpretation(
    code: 'FINA',
    nameId: 'Keuangan dan Akuntansi',
    description: 'Minat pada kegiatan menganalisis laporan keuangan, memantau saldo, '
        'menyiapkan laporan, dan menghitung pajak.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan mengelola, menghitung, dan menganalisis '
        'keuangan. Minat ini tergolong sangat kuat dan layak menjadi pertimbangan '
        'utama saat memilih jurusan dan karier. Menjadi bendahara organisasi, '
        'belajar pembukuan sederhana, atau mengikuti lomba akuntansi bisa '
        'membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan mengelola, menghitung, dan menganalisis keuangan. '
        'Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan jurusan '
        'atau karier. Menjadi bendahara organisasi, belajar pembukuan sederhana, '
        'atau mengikuti lomba akuntansi bisa membantumu mengasah minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan mengelola, menghitung, dan '
        'menganalisis keuangan. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini '
        'belum menjadi sumber semangat utamamu. Pengalaman langsung dapat '
        'membantumu memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan mengelola, menghitung, dan menganalisis '
        'keuangan. Bidang ini sebaiknya tidak dijadikan pilihan utama, kecuali ada '
        'pertimbangan lain yang kuat. Minat yang rendah tidak berarti kamu tidak '
        'mampu melakukannya.',
  ),
  'OFFI': BasicInterestInterpretation(
    code: 'OFFI',
    nameId: 'Pekerjaan Kantor',
    description: 'Minat pada kegiatan memasukkan data, menyusun berkas, serta menyiapkan dan '
        'membagikan dokumen administrasi.',
    sangatTinggi: 'Kamu sangat menyukai kegiatan mengurus data, berkas, dan dokumen '
        'administrasi. Minat ini tergolong sangat kuat dan layak menjadi '
        'pertimbangan utama saat memilih jurusan dan karier. Menjadi sekretaris '
        'organisasi, membantu administrasi kegiatan sekolah, atau menguasai '
        'aplikasi perkantoran bisa membantumu mengasah minat ini.',
    tinggi: 'Kamu menyukai kegiatan mengurus data, berkas, dan dokumen administrasi. '
        'Bidang ini patut dijajaki lebih jauh sebagai salah satu pilihan jurusan '
        'atau karier. Menjadi sekretaris organisasi, membantu administrasi kegiatan '
        'sekolah, atau menguasai aplikasi perkantoran bisa membantumu mengasah '
        'minat ini.',
    sedang: 'Kamu cukup netral terhadap kegiatan mengurus data, berkas, dan dokumen '
        'administrasi. Kamu mungkin bisa menjalaninya, tetapi kegiatan ini belum '
        'menjadi sumber semangat utamamu. Pengalaman langsung dapat membantumu '
        'memastikan apakah minat ini bisa berkembang.',
    rendah: 'Kamu kurang tertarik pada kegiatan mengurus data, berkas, dan dokumen '
        'administrasi. Bidang ini sebaiknya tidak dijadikan pilihan utama, kecuali '
        'ada pertimbangan lain yang kuat. Minat yang rendah tidak berarti kamu '
        'tidak mampu melakukannya.',
  ),
};

// B2: pola tiga minat teratas. Placeholder diisi dari hasil tes pengguna.
const String patternOneDomain =
    'Tiga minat teratasmu berasal dari bidang yang sama, yaitu {DOMAIN}. '
    'Minatmu terarah dengan jelas, sehingga jurusan dan karier di bidang ini '
    'layak menjadi prioritas utama.';

const String patternTwoDomains =
    'Tiga minat teratasmu berasal dari dua bidang, yaitu {DOMAIN_1} dan '
    '{DOMAIN_2}. Pertimbangkan jurusan atau karier yang memadukan keduanya.';

const String patternThreeDomains =
    'Tiga minat teratasmu berasal dari tiga bidang berbeda, yaitu {DOMAIN_1}, '
    '{DOMAIN_2}, dan {DOMAIN_3}. Minatmu beragam. Cari jurusan yang memberi '
    'ruang untuk beberapa minat sekaligus, atau jadikan sebagian minat sebagai '
    'hobi dan kegiatan pendukung.';

// B3: profil khusus. Placeholder diisi dari hasil tes pengguna.
const String specialAllEqual =
    'Semua minat dasarmu memiliki skor yang sama, sehingga urutan minat teratas '
    'belum bermakna. Coba kerjakan ulang tes dan jawab setiap pernyataan sesuai '
    'rasa suka atau tidak sukamu yang sebenarnya.';

const String specialNoneHigh =
    'Belum ada minat dasar yang benar-benar menonjol. Tiga minat teratasmu '
    'adalah yang relatif paling kamu sukai dibanding yang lain. Cobalah '
    'berbagai kegiatan terkait minat tersebut untuk melihat apakah '
    'ketertarikanmu bisa berkembang.';

const String specialManyHigh =
    'Kamu menyukai banyak jenis kegiatan ({JUMLAH} dari 20 minat dasar '
    'tergolong tinggi). Untuk memilih jurusan, utamakan minat dengan skor '
    'paling tinggi, lalu pertimbangkan kemampuan dan cita-citamu.';

const String specialThirdTie =
    'Minat {BI_3} memiliki skor yang sama dengan {BI_SERI}. Urutan di antara '
    'keduanya ditentukan oleh skor bidangnya, sehingga kamu dapat menganggap '
    'keduanya sama kuat.';
