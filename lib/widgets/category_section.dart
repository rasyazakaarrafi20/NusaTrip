import 'package:flutter/material.dart';
import '../models/kategori.dart';

class CategorySection extends StatelessWidget {
  final String kategoriDipilih;
  final List<Kategori> daftarKategori;
  final ValueChanged<String> onKategoriChanged;

  const CategorySection({
    super.key,
    required this.kategoriDipilih,
    required this.daftarKategori,
    required this.onKategoriChanged,
  });

  IconData _ikon(String slug) => switch (slug) {
    'semua' => Icons.grid_view,
    'architecture' => Icons.account_balance,
    'beach' => Icons.beach_access,
    'lake' => Icons.water,
    'mountain' => Icons.terrain,
    _ => Icons.grid_view,
  };

  @override
  Widget build(BuildContext context) {
    const biru = Color(0xFF2563EB);
    return SizedBox(
      height: 90,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: daftarKategori.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = daftarKategori[index];
          final aktif = kategoriDipilih == item.nama;
          return GestureDetector(
            onTap: () => onKategoriChanged(item.nama),
            child: SizedBox(
              width: 64,
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: aktif ? biru : const Color(0xFFEFF4FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _ikon(item.slug),
                      color: aktif ? Colors.white : const Color(0xFF475569),
                      size: 25,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: aktif ? biru : const Color(0xFF475569),
                      fontSize: 11,
                      fontWeight: aktif ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
