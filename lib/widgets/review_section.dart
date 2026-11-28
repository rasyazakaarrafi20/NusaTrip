
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'review_form.dart';

class ReviewSection extends StatefulWidget {
  final dynamic wisata;
  final VoidCallback onReviewAdded;

  const ReviewSection({
    super.key,
    required this.wisata,
    required this.onReviewAdded,
  });

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  List<Map<String, dynamic>> _reviews = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _ambilDataReview();
  }

  Future<void> _ambilDataReview() async {
    if (!mounted) return;

    setState(() => _isLoading = true);

    try {
      final response = await Supabase.instance.client
          .from('reviews')
          .select(
            '*, profiles!reviews_user_profile_fkey('
            'full_name, avatar_url, avatar_mode'
            ')',
          )
          .eq('wisata_id', widget.wisata.id.toString())
          .order('created_at', ascending: false);

      if (!mounted) return;

      setState(() {
        _reviews = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      debugPrint('Gagal mengambil review: $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void bukaFormReview(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan login terlebih dahulu.'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: ReviewForm(
              wisataId: widget.wisata.id.toString(),
            ),
          ),
        );
      },
    ).then((_) {
      if (!mounted) return;

      _ambilDataReview();
      widget.onReviewAdded();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '⭐ Review Pengunjung',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),
            Text(
              _isLoading ? 'Memuat...' : '${_reviews.length} review',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (_isLoading)
          const Center(
            child: CircularProgressIndicator(),
          )
        else if (_reviews.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: colors.outlineVariant,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.rate_review_outlined,
                  size: 40,
                  color: colors.onSurfaceVariant,
                ),
                const SizedBox(height: 8),
                Text(
                  'Belum ada review',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Jadilah yang pertama memberikan review.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          Column(
            children: _reviews.map((review) {
              final profileData = review['profiles'];

              final profile = profileData is Map
                  ? Map<String, dynamic>.from(profileData)
                  : <String, dynamic>{};

              final nama = profile['full_name']
                      ?.toString()
                      .trim()
                      .isNotEmpty ==
                  true
                  ? profile['full_name'].toString()
                  : 'Pengguna NusaTrip';

              final avatarUrl =
                  profile['avatar_url']?.toString() ?? '';

              final avatarMode =
                  profile['avatar_mode']?.toString() ?? 'photo';

              final rating = ((review['rating'] as num?)
                          ?.round() ??
                      0)
                  .clamp(0, 5)
                  .toInt();

              final komentar =
                  review['komentar']?.toString() ?? '';

              final gunakanFoto = avatarMode != 'fluttermoji' &&
                  avatarUrl.isNotEmpty;

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: colors.outlineVariant,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipOval(
                          child: SizedBox(
                            width: 38,
                            height: 38,
                            child: gunakanFoto
                                ? Image.network(
                                    avatarUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (
                                      context,
                                      error,
                                      stackTrace,
                                    ) {
                                      return Container(
                                        color: colors.primaryContainer,
                                        child: Icon(
                                          Icons.person,
                                          color: colors.onPrimaryContainer,
                                        ),
                                      );
                                    },
                                  )
                                : Container(
                                    color: colors.primaryContainer,
                                    child: Icon(
                                      Icons.person,
                                      color: colors.onPrimaryContainer,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: Text(
                            nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: colors.onSurface,
                            ),
                          ),
                        ),

                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            rating,
                            (index) => const Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Text(
                      komentar,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => bukaFormReview(context),
            icon: const Icon(Icons.edit),
            label: const Text('Tulis Review'),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.primary,
              side: BorderSide(
                color: colors.primary,
              ),
              padding: const EdgeInsets.symmetric(
                vertical: 13,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
