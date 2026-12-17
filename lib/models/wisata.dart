import 'kategori.dart';

class Wisata {
  String _nama;
  String _lokasi;
  String _rating;
  String _kategori;
  String _gambar;
  String _latitude;
  String _longitude;
  String _deskripsi;

  final int? id;
  final String slug;
  final String pulau;
  final String provinsi;
  final List<Kategori> daftarKategori;
  final List<String> fotoGaleri;

  Wisata({
    required String nama,
    required String lokasi,
    required String rating,
    required String kategori,
    required String gambar,
    required String latitude,
    required String longitude,
    required String deskripsi,
    this.id,
    this.slug = '',
    this.pulau = '',
    this.provinsi = '',
    this.daftarKategori = const [],
    this.fotoGaleri = const [],
  }) : _nama = nama,
       _lokasi = lokasi,
       _rating = rating,
       _kategori = kategori,
       _gambar = gambar,
       _latitude = latitude,
       _longitude = longitude,
       _deskripsi = deskripsi;

  factory Wisata.fromJson(Map<String, dynamic> json) {
    final kategoriJson = json['categories'] as List? ?? [];

    final daftarKategori = kategoriJson
        .whereType<Map<String, dynamic>>()
        .map((item) => Kategori.fromJson(item))
        .toList();

    final island = json['vacation_island'];
    final province = json['vacation_province'];

    final fotoGaleri = <String>[];
    final urlUtama = json['image_url']?.toString() ?? '';
    if (urlUtama.trim().isNotEmpty) {
      fotoGaleri.add(urlUtama);
    }

    final fotoJson = json['photos'];
    if (fotoJson is List) {
      for (final foto in fotoJson.whereType<Map>()) {
        final url =
            (foto['image_url'] ?? foto['url'] ?? foto['src'])?.toString() ?? '';
        if (url.trim().isNotEmpty && !fotoGaleri.contains(url)) {
          fotoGaleri.add(url);
        }
      }
    }

    final urlGambar = fotoGaleri.isNotEmpty ? fotoGaleri.first : '';
    final koordinat = json['coordinates'];
    final latitude = json['latitude'] ?? json['lat'] ??
        (koordinat is Map ? koordinat['latitude'] ?? koordinat['lat'] : null);
    final longitude = json['longitude'] ?? json['lng'] ?? json['lon'] ??
        (koordinat is Map ? koordinat['longitude'] ?? koordinat['lng'] ?? koordinat['lon'] : null);

    return Wisata(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      nama: json['name']?.toString() ?? 'Tanpa nama',
      lokasi: json['location']?.toString() ?? 'Lokasi tidak tersedia',
      rating: '—',
      kategori: daftarKategori.isNotEmpty
          ? daftarKategori.first.nama
          : 'Lainnya',

      gambar: urlGambar,
      fotoGaleri: fotoGaleri,
      latitude: latitude?.toString() ?? '',
      longitude: longitude?.toString() ?? '',
      deskripsi:
          json['description']?.toString() ?? 'Belum ada deskripsi destinasi.',
      slug: json['slug']?.toString() ?? '',
      pulau: island is Map ? island['name']?.toString() ?? '' : '',
      provinsi: province is Map ? province['name']?.toString() ?? '' : '',
      daftarKategori: daftarKategori,
    );
  }

  bool get gambarDariInternet {
    final uri = Uri.tryParse(_gambar);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  // API lama belum mengirim koordinat. Isi lokasi yang dikenal agar peta
  // tetap tersedia; koordinat Bali di sini adalah titik tengah pulau.
  ({double latitude, double longitude})? get koordinatPeta {
    final lat = double.tryParse(latitude);
    final lon = double.tryParse(longitude);
    if (lat != null && lon != null) return (latitude: lat, longitude: lon);

    final namaLokasi = '$nama $lokasi'.toLowerCase();
    const lokasiDikenal = <String, (double, double)>{
      'tanah lot': (-8.6212, 115.0868),
      'gunung bromo': (-7.9425, 112.9530),
      'raja ampat': (-0.2346, 130.5169),
      'borobudur': (-7.6080, 110.2038),
      'labuan bajo': (-8.4961, 119.8856),
      'pantai kuta': (-8.719266, 115.168640),
      'gunung rinjani': (-8.4117, 116.4581),
    };
    for (final entri in lokasiDikenal.entries) {
      if (namaLokasi.contains(entri.key)) {
        return (latitude: entri.value.$1, longitude: entri.value.$2);
      }
    }
    if (namaLokasi.contains('bali')) {
      return (latitude: -8.409518, longitude: 115.188919);
    }
    return null;
  }

  String get gambarFallbackLokal {
    final kataKunci = [
      nama,
      lokasi,
      pulau,
      provinsi,
      ...daftarKategori.map((item) => item.nama),
    ].join(' ').toLowerCase();
    if (kataKunci.contains('raja ampat')) {
      return 'assets/images/rajaampat.jpg';
    }
    if (kataKunci.contains('merauke') || kataKunci.contains('papua')) {
      return 'assets/images/rajaampat.jpg';
    }
    if (kataKunci.contains('labuan bajo') || kataKunci.contains('kupang')) {
      return 'assets/images/labuanbajo.jpg';
    }
    if (kataKunci.contains('sumbawa')) {
      return 'assets/images/pantaikuta.jpg';
    }
    if (kataKunci.contains('rinjani')) {
      return 'assets/images/gunungrinjani.jpg';
    }
    if (kataKunci.contains('bromo') ||
        kataKunci.contains('kintamani') ||
        kataKunci.contains('mountain') ||
        kataKunci.contains('gunung') ||
        kataKunci.contains('volcano')) {
      return 'assets/images/gunungbromo.jpg';
    }
    if (kataKunci.contains('beach') ||
        kataKunci.contains('pantai') ||
        kataKunci.contains('sanur') ||
        kataKunci.contains('seminyak') ||
        kataKunci.contains('bali')) {
      return 'assets/images/pantaikuta.jpg';
    }
    return '';
  }

  String get deskripsiIndonesia {
    final kataKunci = '$nama $lokasi $pulau $provinsi'.toLowerCase();
    const deskripsiKhusus = <String, String>{
      'tanah lot':
          'Tanah Lot adalah pura laut yang berdiri di atas batu karang di pesisir Tabanan, Bali. Tempat ini terkenal dengan pemandangan laut dan matahari terbenamnya.',
      'gunung bromo':
          'Gunung Bromo berada di kawasan Taman Nasional Bromo Tengger Semeru, Jawa Timur. Kawah aktif, lautan pasir, dan pemandangan matahari terbit menjadi daya tarik utamanya.',
      'raja ampat':
          'Raja Ampat di Papua Barat Daya dikenal dengan gugusan pulau karst, pantai, dan kekayaan bawah lautnya. Kawasan ini menjadi tujuan wisata bahari dan menyelam.',
      'borobudur':
          'Candi Borobudur di Magelang, Jawa Tengah, merupakan kompleks candi Buddha dengan relief dan stupa bersejarah. Dari area candi, pengunjung dapat menikmati lanskap perbukitan di sekitarnya.',
      'labuan bajo':
          'Labuan Bajo di Nusa Tenggara Timur merupakan pintu gerbang menuju Taman Nasional Komodo. Kota pelabuhan ini juga dikenal dengan pulau-pulau, perairan, dan pemandangan senjanya.',
      'pantai kuta':
          'Pantai Kuta di Bali memiliki garis pantai berpasir dan ombak yang populer untuk berselancar. Kawasan sekitarnya juga ramai dengan pilihan kuliner dan tempat bersantai.',
      'gunung rinjani':
          'Gunung Rinjani di Lombok merupakan gunung berapi dengan jalur pendakian dan pemandangan alam pegunungan. Danau Segara Anak menjadi salah satu daya tarik di kawasan ini.',
      'nusa penida':
          'Nusa Penida di Bali dikenal dengan tebing pantai, teluk, dan perairan jernih. Pulau ini menawarkan beragam pemandangan alam pesisir.',
      'uluwatu':
          'Uluwatu di Bali terkenal dengan pura yang berdiri di atas tebing menghadap Samudra Hindia. Kawasan ini juga menawarkan pemandangan laut dan matahari terbenam.',
      'danau toba':
          'Danau Toba di Sumatera Utara merupakan danau vulkanik luas dengan Pulau Samosir di tengahnya. Lanskap dan budaya Batak menjadi daya tarik utama kawasan ini.',
      'kawah ijen':
          'Kawah Ijen di Jawa Timur memiliki danau kawah berwarna toska di dalam kaldera. Kawasan pegunungan ini dikenal dengan panorama alam dan aktivitas penambangan belerangnya.',
      'toraja':
          'Tana Toraja di Sulawesi Selatan dikenal dengan rumah adat tongkonan, lanskap pegunungan, dan tradisi budayanya. Wilayah ini menawarkan pengalaman wisata budaya yang khas.',
    };
    for (final entri in deskripsiKhusus.entries) {
      if (kataKunci.contains(entri.key)) return entri.value;
    }

    final teksAsli = deskripsi.trim();
    if (teksAsli.isNotEmpty && _terlihatBerbahasaIndonesia(teksAsli)) {
      return teksAsli;
    }

    final lokasiWisata = lokasi.trim().isNotEmpty
        ? lokasi.trim()
        : (provinsi.trim().isNotEmpty ? provinsi.trim() : 'Indonesia');
    final kategoriTeks = [kategori, ...daftarKategori.map((item) => '${item.nama} ${item.slug}')]
        .join(' ')
        .toLowerCase();
    final jenis = kategoriTeks.contains('beach') || kategoriTeks.contains('pantai')
        ? 'pesisir, suasana pantai, dan pemandangan laut'
        : kategoriTeks.contains('mountain') || kategoriTeks.contains('gunung')
        ? 'alam pegunungan dan panorama kawasan sekitarnya'
        : kategoriTeks.contains('lake') || kategoriTeks.contains('danau')
        ? 'pemandangan dan suasana alam di sekitar perairan'
        : kategoriTeks.contains('architecture') ||
              kategoriTeks.contains('culture') ||
              kategoriTeks.contains('budaya')
        ? 'sejarah, arsitektur, dan kekayaan budaya setempat'
        : 'keindahan alam dan karakter khas daerah setempat';
    return '$nama merupakan destinasi wisata di $lokasiWisata. Tempat ini menawarkan $jenis dan menjadi salah satu cara untuk mengenal keunikan daerah tersebut.';
  }

  bool _terlihatBerbahasaIndonesia(String teks) {
    final teksKecil = ' ${teks.toLowerCase()} ';
    const penandaIndonesia = [
      ' adalah ',
      ' merupakan ',
      ' dikenal ',
      ' terkenal ',
      ' dengan ',
      ' dan ',
      ' yang ',
      ' menjadi ',
      ' berada ',
      ' menawarkan ',
      ' menyajikan ',
      ' memiliki ',
      ' wisata ',
    ];
    return penandaIndonesia.any((penanda) => teksKecil.contains(penanda));
  }

  String get nama => _nama;
  String get lokasi => _lokasi;
  String get rating => _rating;
  String get kategori => _kategori;
  String get gambar => _gambar;
  String get latitude => _latitude;
  String get longitude => _longitude;
  String get deskripsi => _deskripsi;

  set nama(String nilai) => _nama = nilai;
  set lokasi(String nilai) => _lokasi = nilai;
  set rating(String nilai) => _rating = nilai;
  set kategori(String nilai) => _kategori = nilai;
  set gambar(String nilai) => _gambar = nilai;
  set latitude(String nilai) => _latitude = nilai;
  set longitude(String nilai) => _longitude = nilai;
  set deskripsi(String nilai) => _deskripsi = nilai;
}
