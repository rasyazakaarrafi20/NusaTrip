import 'package:flutter/material.dart';

import '../fungsi/trip_data.dart';
import '../fungsi/auth_guard.dart';
import '../models/trip_plan.dart';
import 'profile_page.dart';

class TripPage extends StatefulWidget {
  final bool sebagaiRiwayat;

  const TripPage({
    super.key,
    this.sebagaiRiwayat = false,
  });

  @override
  State<TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<TripPage> {
  bool _memuat = true;
  bool _sedangMenghapus = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    AuthGuard.session.addListener(_onAuthChanged);
    _muatRencana();
  }

  void _onAuthChanged() {
    if (!mounted) return;

    if (!AuthGuard.isLoggedIn) {
      TripData.rencana.clear();
      setState(() {
        _memuat = false;
        _error = null;
      });
      return;
    }

    _muatRencana();
  }

  @override
  void dispose() {
    AuthGuard.session.removeListener(_onAuthChanged);
    super.dispose();
  }

  Future<void> _muatRencana() async {
    if (!AuthGuard.isLoggedIn) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _memuat = true;
      _error = null;
    });

    try {
      await TripData.muatRencana();

      if (!mounted) return;

      setState(() {
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _memuat = false;
        _error = 'Gagal memuat perjalanan. Periksa koneksi internet.';
      });
    }
  }

  Future<void> _masukDanMuatRiwayat() async {
    final lanjut = await AuthGuard.checkAuthAndProceed(
      context,
      feature: 'melihat riwayat dan rencana perjalananmu',
    );
    if (!mounted || !lanjut) return;
    await _muatRencana();
  }

  String formatTanggal(DateTime tanggal) {
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  int durasi(TripPlan trip) {
    return trip.tanggalSelesai.difference(trip.tanggalMulai).inDays + 1;
  }

  Future<void> hapusTrip(TripPlan trip) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus perjalanan?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus rencana '
          '${trip.namaWisata}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (konfirmasi != true || !mounted) return;

    setState(() {
      _sedangMenghapus = true;
    });

    try {
      await TripData.hapus(trip);

      if (!mounted) return;

      setState(() {
        _sedangMenghapus = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Rencana perjalanan berhasil dihapus.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _sedangMenghapus = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal menghapus perjalanan. Coba lagi.'),
        ),
      );
    }
  }

  void bukaDetail(TripPlan trip) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TripDetailPage(trip: trip),
      ),
    ).then((_) {
      if (mounted) {
        _muatRencana();
      }
    });
  }

  Widget _tampilanKosong(
    ThemeData theme,
    ColorScheme colors,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.luggage_outlined,
                  size: 70,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 15),
                Text(
                  widget.sebagaiRiwayat
                      ? 'Belum ada riwayat perjalanan'
                      : 'Belum ada rencana perjalanan',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.sebagaiRiwayat
                      ? 'Rencana perjalanan yang kamu simpan akan muncul di sini.'
                      : 'Buat rencana dari halaman detail wisata.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _tampilanError(ThemeData theme) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.cloud_off_outlined,
                  size: 65,
                  color: Colors.grey,
                ),
                const SizedBox(height: 15),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _muatRencana,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final daftarTrip = TripData.rencana;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final appBarBackground =
        theme.appBarTheme.backgroundColor ?? colors.primary;

    final appBarForeground =
        theme.appBarTheme.foregroundColor ?? colors.onPrimary;

    Widget konten;

    if (!AuthGuard.isLoggedIn) {
      konten = Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_outline, size: 64, color: colors.primary),
              const SizedBox(height: 16),
              Text(
                'Masuk untuk melihat riwayat',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text('Riwayat dan rencana perjalanan tersimpan di akunmu.'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _masukDanMuatRiwayat,
                child: const Text('Login untuk Melihat Riwayat'),
              ),
            ],
          ),
        ),
      );
    } else if (_memuat) {
      konten = const Center(
        child: CircularProgressIndicator(),
      );
    } else if (_error != null) {
      konten = _tampilanError(theme);
    } else if (daftarTrip.isEmpty) {
      konten = _tampilanKosong(theme, colors);
    } else {
      konten = RefreshIndicator(
        onRefresh: _muatRencana,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          itemCount: daftarTrip.length,
          itemBuilder: (context, index) {
            final trip = daftarTrip[index];

            return Card(
              color: colors.surface,
              margin: const EdgeInsets.only(bottom: 14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => bukaDetail(trip),
                child: Padding(
                  padding: const EdgeInsets.all(17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.place_outlined,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              trip.namaWisata,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: _sedangMenghapus
                                ? null
                                : () => hapusTrip(trip),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 17,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${formatTanggal(trip.tanggalMulai)} – '
                              '${formatTanggal(trip.tanggalSelesai)}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.timelapse,
                            size: 17,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${durasi(trip)} hari',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const Spacer(),
                          Text(
                            'Lihat detail',
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 13,
                            color: colors.primary,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

      // RefreshIndicator juga bisa digunakan pada daftar perjalanan.
    }

    if (!_memuat && _error == null &&
        daftarTrip.isEmpty) {
      konten = RefreshIndicator(
        onRefresh: _muatRencana,
        child: konten,
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.sebagaiRiwayat,
        title: Text(
          widget.sebagaiRiwayat
              ? 'Riwayat Perjalanan'
              : 'Rencana Perjalanan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: appBarForeground,
          ),
        ),
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _memuat ? null : _muatRencana,
            icon: Icon(
              Icons.refresh,
              color: appBarForeground,
            ),
          ),
          if (widget.sebagaiRiwayat)
            TextButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfilePage(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: appBarForeground,
              ),
              icon: Icon(
                Icons.person_outline,
                color: appBarForeground,
              ),
              label: Text(
                'Profil',
                style: TextStyle(
                  color: appBarForeground,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          if (widget.sebagaiRiwayat)
            const SizedBox(width: 10),
        ],
      ),
      body: konten,
    );
  }
}


class TripDetailPage extends StatefulWidget {
  final TripPlan trip;

  const TripDetailPage({
    super.key,
    required this.trip,
  });

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

class _TripDetailPageState extends State<TripDetailPage> {
  late TripPlan trip;

  @override
  void initState() {
    super.initState();
    trip = widget.trip;
  }

  String formatTanggal(DateTime tanggal) {
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  Future<void> bukaEdit() async {
    final hasil = await Navigator.push<TripPlan>(
      context,
      MaterialPageRoute(
        builder: (context) => EditTripPage(trip: trip),
      ),
    );

    if (hasil != null && mounted) {
      setState(() {
        trip = hasil;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalHari =
        trip.tanggalSelesai.difference(trip.tanggalMulai).inDays + 1;

    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final appBarBackground =
        theme.appBarTheme.backgroundColor ?? colors.primary;

    final appBarForeground =
        theme.appBarTheme.foregroundColor ?? colors.onPrimary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Detail Perjalanan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: appBarForeground,
          ),
        ),
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  colors.primary,
                  colors.primary.withValues(alpha: 0.75),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.luggage,
                  color: Colors.white,
                  size: 34,
                ),
                const SizedBox(height: 18),
                const Text(
                  'DESTINASI PERJALANAN',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  trip.namaWisata,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$totalHari hari perjalanan',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          _detailCard(
            context: context,
            icon: Icons.date_range,
            title: 'Jadwal Perjalanan',
            child: Column(
              children: [
                _dateRow(
                  context,
                  'Tanggal mulai',
                  formatTanggal(trip.tanggalMulai),
                ),
                const Divider(height: 22),
                _dateRow(
                  context,
                  'Tanggal selesai',
                  formatTanggal(trip.tanggalSelesai),
                ),
                const Divider(height: 22),
                _dateRow(
                  context,
                  'Durasi',
                  '$totalHari hari',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          _detailCard(
            context: context,
            icon: Icons.notes,
            title: 'Catatan Perjalanan',
            child: Text(
              trip.catatan.isEmpty
                  ? 'Belum ada catatan untuk perjalanan ini.'
                  : trip.catatan,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                height: 1.6,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 14),

          _detailCard(
            context: context,
            icon: Icons.info_outline,
            title: 'Informasi',
            child: Text(
              'Pastikan jadwal dan perlengkapan perjalanan '
              'sudah dipersiapkan sebelum berangkat.',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                height: 1.6,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: bukaEdit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text(
                'Edit Rencana Perjalanan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: colors.primary,
              ),
              const SizedBox(width: 9),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _dateRow(
    BuildContext context,
    String label,
    String value,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// HALAMAN EDIT RENCANA PERJALANAN

class EditTripPage extends StatefulWidget {
  final TripPlan trip;

  const EditTripPage({
    super.key,
    required this.trip,
  });

  @override
  State<EditTripPage> createState() => _EditTripPageState();
}

class _EditTripPageState extends State<EditTripPage> {
  late DateTime tanggalMulai;
  late DateTime tanggalSelesai;

  late TextEditingController catatanController;

  bool _sedangMenyimpan = false;

  @override
  void initState() {
    super.initState();

    tanggalMulai = widget.trip.tanggalMulai;
    tanggalSelesai = widget.trip.tanggalSelesai;

    catatanController = TextEditingController(
      text: widget.trip.catatan,
    );
  }

  @override
  void dispose() {
    catatanController.dispose();
    super.dispose();
  }

  String formatTanggal(DateTime tanggal) {
    const bulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
  }

  Future<void> pilihTanggalMulai() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggalMulai,
      firstDate: DateTime(2000),
      lastDate: tanggalSelesai,
      helpText: 'Pilih tanggal mulai',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (hasil != null && mounted) {
      setState(() {
        tanggalMulai = hasil;
      });
    }
  }

  Future<void> pilihTanggalSelesai() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggalSelesai,
      firstDate: tanggalMulai,
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal selesai',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (hasil != null && mounted) {
      setState(() {
        tanggalSelesai = hasil;
      });
    }
  }

  Future<void> simpanPerubahan() async {
    if (tanggalSelesai.isBefore(tanggalMulai)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tanggal selesai tidak boleh sebelum tanggal mulai.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _sedangMenyimpan = true;
    });

    final tripTerbaru = TripPlan(
      id: widget.trip.id,
      wisataId: widget.trip.wisataId,
      namaWisata: widget.trip.namaWisata,
      tanggalMulai: tanggalMulai,
      tanggalSelesai: tanggalSelesai,
      catatan: catatanController.text.trim(),
    );

    try {
      await TripData.update(tripTerbaru);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Rencana perjalanan berhasil diperbarui!',
          ),
        ),
      );

      Navigator.pop(context, tripTerbaru);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _sedangMenyimpan = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memperbarui perjalanan: $e',
          ),
        ),
      );
    }
  }

  Widget _tanggalField({
    required String label,
    required DateTime tanggal,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;

    return InkWell(
      onTap: _sedangMenyimpan ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_month),
          suffixIcon: const Icon(Icons.edit_calendar),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colors.outline,
            ),
          ),
        ),
        child: Text(
          formatTanggal(tanggal),
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Rencana Perjalanan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Destinasi',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          TextFormField(
            initialValue: widget.trip.namaWisata,
            readOnly: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.place_outlined),
              labelText: 'Nama destinasi',
              helperText: 'Destinasi tidak dapat diubah.',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'Jadwal Perjalanan',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          _tanggalField(
            label: 'Tanggal mulai',
            tanggal: tanggalMulai,
            onTap: pilihTanggalMulai,
          ),

          const SizedBox(height: 16),

          _tanggalField(
            label: 'Tanggal selesai',
            tanggal: tanggalSelesai,
            onTap: pilihTanggalSelesai,
          ),

          const SizedBox(height: 24),

          Text(
            'Catatan Perjalanan',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),

          TextField(
            controller: catatanController,
            enabled: !_sedangMenyimpan,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: 'Tulis catatan perjalanan...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

          const SizedBox(height: 30),

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed:
                  _sedangMenyimpan ? null : simpanPerubahan,
              icon: _sedangMenyimpan
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _sedangMenyimpan
                    ? 'Menyimpan...'
                    : 'Simpan Perubahan',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
