import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGuard {
  static final ValueNotifier<Session?> session = ValueNotifier<Session?>(null);
  static StreamSubscription<AuthState>? _authSubscription;
  static final _lifecycleObserver = _AuthLifecycleObserver();
  static bool _initialized = false;

  static void initialize() {
    if (_initialized) return;
    _initialized = true;

    final auth = Supabase.instance.client.auth;
    refreshSession();
    _authSubscription ??= auth.onAuthStateChange.listen((state) {
      final currentSession = auth.currentSession;
      final nextSession = state.event == AuthChangeEvent.signedOut
          ? null
          : state.session ?? currentSession;
      session.value = nextSession;
      if (kDebugMode) {
        debugPrint(
          '[NusaTrip auth] event=${state.event}, '
          'eventSession=${state.session != null}, '
          'currentSession=${currentSession != null}, '
          'publishedSession=${nextSession != null}',
        );
      }
    });
    WidgetsBinding.instance.addObserver(_lifecycleObserver);
  }

  static void refreshSession() {
    final currentSession = Supabase.instance.client.auth.currentSession;
    session.value = currentSession;
    if (kDebugMode) {
      debugPrint('[NusaTrip auth] refresh, session=${currentSession != null}');
    }
  }

  static bool get isLoggedIn => session.value != null;

  static User? get currentUser => session.value?.user;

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
        icon: const Icon(
          Icons.lock_outline,
          color: Color(0xFF2563EB),
          size: 32,
        ),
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

class _AuthLifecycleObserver extends WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      AuthGuard.refreshSession();
    }
  }
}
