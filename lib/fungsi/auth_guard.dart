import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGuard {
  static bool get isLoggedIn =>
      Supabase.instance.client.auth.currentUser != null;

  static Future<bool> checkAuthAndProceed(
    BuildContext context, {
    String feature = 'menyimpan destinasi favorit dan rencana perjalananmu',
  }) async {
    if (isLoggedIn) return true;
    if (!context.mounted) return false;

    final loginDipilih = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        icon: const Icon(Icons.lock_outline, color: Color(0xFF2563EB), size: 32),
        title: const Text('Masuk untuk Melanjutkan'),
        content: Text(
          'Silakan login terlebih dahulu untuk $feature.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Nanti Saja'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Login Sekarang'),
          ),
        ],
      ),
    );

    if (loginDipilih == true && context.mounted) {
      await Navigator.pushNamed(context, '/login');
      return isLoggedIn;
    }
    return false;
  }
}
