import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class WisataMap extends StatelessWidget {
  final String namaWisata;
  final String lokasiSingkat;

  const WisataMap({
    super.key,
    required this.namaWisata,
    required this.lokasiSingkat,
  });

  Future<void> _bukaPeta(BuildContext context) async {
    // Cari berdasarkan nama tempat dan alamat supaya Google Maps memilih
    // tempat yang benar, tanpa memakai koordinat perkiraan dari aplikasi.
    final query = Uri.encodeComponent('$namaWisata, $lokasiSingkat');
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );
    final berhasil = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!berhasil && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka Google Maps.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.location_on, size: 35, color: colors.primary),
          const SizedBox(height: 8),
          Text(
            namaWisata,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lokasiSingkat,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _bukaPeta(context),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Buka di Google Maps'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
