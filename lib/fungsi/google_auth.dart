import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _webClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

Future<void>? _initialization;

Future<void> signInWithGoogle() async {
  final supabase = Supabase.instance.client;
  final gunakanNativeGoogle =
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      _webClientId.isNotEmpty;
  if (kDebugMode) {
    debugPrint(
      '[NusaTrip auth] googleSignIn strategy='
      '${gunakanNativeGoogle ? 'native' : 'supabase_oauth'}',
    );
  }

  // Pakai OAuth Supabase jika client ID native belum dikonfigurasi. Alur ini
  // tetap membuat sesi Supabase dan kembali lewat deep link aplikasi.
  if (!gunakanNativeGoogle) {
    await _mulaiOAuthSupabase(supabase);
    return;
  }

  final google = GoogleSignIn.instance;
  _initialization ??= google.initialize(
    serverClientId: _webClientId.isEmpty ? null : _webClientId,
  );
  await _initialization;

  final account = await google.authenticate();
  final idToken = account.authentication.idToken;
  if (idToken == null) {
    if (kDebugMode) {
      debugPrint(
        '[NusaTrip auth] googleSignIn nativeToken=missing; fallback=oauth',
      );
    }
    await _mulaiOAuthSupabase(supabase);
    return;
  }

  try {
    await supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
    );
    if (kDebugMode) {
      debugPrint('[NusaTrip auth] googleSignIn nativeTokenExchange=completed');
    }
  } on AuthException {
    if (kDebugMode) {
      debugPrint(
        '[NusaTrip auth] googleSignIn nativeTokenExchange=failed; fallback=oauth',
      );
    }
    // Token Google native dapat ditolak jika audience/client ID tidak cocok.
    // Beralih ke OAuth Supabase agar sesi aplikasi tetap terbentuk.
    await _mulaiOAuthSupabase(supabase);
  }
}

Future<void> _mulaiOAuthSupabase(SupabaseClient supabase) async {
  final diluncurkan = await supabase.auth.signInWithOAuth(
    OAuthProvider.google,
    redirectTo: kIsWeb ? Uri.base.origin : 'nusatrip://login-callback/',
    authScreenLaunchMode: kIsWeb
        ? LaunchMode.platformDefault
        : LaunchMode.externalApplication,
  );
  if (!diluncurkan) {
    throw const AuthException('Halaman login Google tidak dapat dibuka.');
  }
  if (kDebugMode) {
    debugPrint('[NusaTrip auth] supabaseOAuth browserLaunch=started');
  }
}
