import 'dart:convert';
import 'dart:math' as math;

import 'app_storage.dart';

/// Invite a friend: a personal invitation code and, optionally, the code of
/// whoever invited this person. Both stay on the device (and iCloud when sync
/// is on). There is no server and codes never unlock anything: Prayer Life
/// Complete is only ever bought or restored through the App Store.
///
/// Attribution of installs is measured by App Store Connect's own campaign
/// links (provider token + campaign token), aggregated by Apple.
class Referral {
  const Referral._();

  static const String codeKey = 'ref_code_v1';
  static const String invitedKey = 'ref_invited_v1';

  /// App Store Connect provider token for Modern Life Studio.
  static const String providerToken = '129238607';
  static const String appId = '6820480958';

  /// No 0/O or 1/I/L, so a code read aloud or retyped stays unambiguous.
  static const String alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const int length = 6;

  static String normalise(String raw) =>
      raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  static bool isValid(String code) =>
      code.length == length && code.split('').every(alphabet.contains);

  /// This person's own code, created once.
  static String myCode({math.Random? random}) {
    final String? saved = AppStorage.getStr(codeKey);
    if (saved != null && isValid(saved)) return saved;
    final math.Random r = random ?? math.Random.secure();
    final String code = List<String>.generate(
      length,
      (_) => alphabet[r.nextInt(alphabet.length)],
    ).join();
    AppStorage.setStr(codeKey, code);
    return code;
  }

  /// App Store link carrying an App Store Connect campaign token.
  static String link(String code) =>
      'https://apps.apple.com/app/apple-store/id$appId?pt=$providerToken&ct=ref-${code.toLowerCase()}&mt=8';

  /// The code this person was invited with, if any.
  static String? invitedBy() {
    final String? raw = AppStorage.getStr(invitedKey);
    if (raw == null) return null;
    try {
      final Object? m = jsonDecode(raw);
      if (m is Map && m['code'] is String) return m['code'] as String;
    } catch (_) {}
    return null;
  }

  /// Records an incoming code. First code wins (no re-attribution), and a
  /// person cannot use their own code.
  static ReferralResult recordInvite(String raw, DateTime now) {
    final String code = normalise(raw);
    if (!isValid(code)) return ReferralResult.invalid;
    if (code == AppStorage.getStr(codeKey)) return ReferralResult.own;
    if (invitedBy() != null) return ReferralResult.alreadySet;
    AppStorage.setStr(
      invitedKey,
      jsonEncode(<String, String>{
        'code': code,
        'at': now.toUtc().toIso8601String(),
        'source': 'manual',
      }),
    );
    return ReferralResult.saved;
  }
}

enum ReferralResult { saved, invalid, own, alreadySet }
