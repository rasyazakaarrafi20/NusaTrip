class TripPlan {
  final String id;
  final String wisataId;
  final String namaWisata;
  final DateTime tanggalMulai;
  final DateTime tanggalSelesai;
  final String catatan;

  TripPlan({
    required this.id,
    required this.wisataId,
    required this.namaWisata,
    required this.tanggalMulai,
    required this.tanggalSelesai,
    required this.catatan,
  });

  factory TripPlan.fromMap(Map<String, dynamic> map) {
    return TripPlan(
      id: map['id'].toString(),
      wisataId: map['wisata_id'].toString(),
      namaWisata: map['nama_wisata'] ?? '',
      tanggalMulai: DateTime.parse(map['tanggal_mulai']),
      tanggalSelesai: DateTime.parse(map['tanggal_selesai']),
      catatan: map['catatan'] ?? '',
    );
  }
}