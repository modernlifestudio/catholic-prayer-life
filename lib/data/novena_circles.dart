import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/day_math.dart';
import '../core/entitlement.dart';
import 'app_storage.dart';
import 'journeys.dart';
import 'spiritual_days.dart';

/// One member of a circle, as the server returns it.
@immutable
class CircleMember {
  const CircleMember({
    required this.device,
    required this.name,
    required this.host,
    required this.prayed,
  });

  final String device;

  /// First name or initial only.
  final String name;
  final bool host;

  /// Local calendar days (yyyy-mm-dd) this member marked as prayed.
  final Set<String> prayed;

  bool prayedOn(DateTime day) => prayed.contains(SpiritualDays.dayKey(day));
}

/// A circle as last seen from the server.
@immutable
class CircleState {
  const CircleState({
    required this.code,
    required this.novenaId,
    required this.start,
    required this.members,
  });

  final String code;
  final String novenaId;

  /// The circle's first day (the host's local date when it was created).
  final DateTime start;
  final List<CircleMember> members;

  static const int length = 9;

  /// Which day of the novena the circle is on: 1 to 9. Before the start it
  /// is 1; after the ninth day it stays 9 and [finished] is true.
  int dayOn(DateTime now) {
    final int d = DayMath.daysBetween(start, DayMath.dateOnly(now)) + 1;
    return d.clamp(1, length);
  }

  bool finished(DateTime now) =>
      DayMath.daysBetween(start, DayMath.dateOnly(now)) + 1 > length;

  bool notStarted(DateTime now) => DayMath.dateOnly(now).isBefore(start);

  List<CircleMember> prayedOn(DateTime day) => <CircleMember>[
    for (final CircleMember m in members)
      if (m.prayedOn(day)) m,
  ];

  CircleMember? member(String device) {
    for (final CircleMember m in members) {
      if (m.device == device) return m;
    }
    return null;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'code': code,
    'novena': novenaId,
    'start': SpiritualDays.dayKey(start),
    'members': <Object?>[
      for (final CircleMember m in members)
        <String, Object?>{
          'device': m.device,
          'name': m.name,
          'host': m.host,
          'prayed': m.prayed.toList()..sort(),
        },
    ],
  };

  static CircleState? fromJson(Object? o) {
    if (o is! Map) return null;
    final Object? code = o['code'];
    final Object? novena = o['novena'];
    final DateTime? start = parseDay(o['start']);
    final Object? members = o['members'];
    if (code is! String || novena is! String || start == null || members is! List) {
      return null;
    }
    return CircleState(
      code: code,
      novenaId: novena,
      start: start,
      members: <CircleMember>[
        for (final Object? m in members)
          if (m is Map && m['device'] is String && m['name'] is String)
            CircleMember(
              device: m['device'] as String,
              name: m['name'] as String,
              host: m['host'] == true,
              prayed: <String>{
                if (m['prayed'] is List)
                  for (final Object? d in m['prayed'] as List)
                    if (d is String) d,
              },
            ),
      ],
    );
  }

  static DateTime? parseDay(Object? s) {
    if (s is! String) return null;
    final RegExpMatch? m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
    if (m == null) return null;
    return DateTime(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
  }
}

/// A circle this device belongs to, kept on the device.
@immutable
class CircleMembership {
  const CircleMembership({
    required this.code,
    required this.secret,
    required this.host,
    this.cached,
    this.remindersOn = true,
  });

  final String code;

  /// Random secret that proves this device is the member. Never shown.
  final String secret;
  final bool host;
  final CircleState? cached;
  final bool remindersOn;

  CircleMembership copyWith({CircleState? cached, bool? remindersOn}) =>
      CircleMembership(
        code: code,
        secret: secret,
        host: host,
        cached: cached ?? this.cached,
        remindersOn: remindersOn ?? this.remindersOn,
      );

  Map<String, Object?> toJson() => <String, Object?>{
    'code': code,
    'secret': secret,
    'host': host,
    'reminders': remindersOn,
    if (cached != null) 'cached': cached!.toJson(),
  };

  static CircleMembership? fromJson(Object? o) {
    if (o is! Map) return null;
    if (o['code'] is! String || o['secret'] is! String) return null;
    return CircleMembership(
      code: o['code'] as String,
      secret: o['secret'] as String,
      host: o['host'] == true,
      remindersOn: o['reminders'] != false,
      cached: CircleState.fromJson(o['cached']),
    );
  }
}

enum CircleError { network, notFound, notMember, full, badName, badCode, server }

class CircleException implements Exception {
  const CircleException(this.error);
  final CircleError error;
}

/// Sends one request and returns the decoded JSON reply.
typedef CircleTransport =
    Future<Map<String, Object?>> Function(Map<String, Object?> body);

/// Novena Circles: invite family to pray the same novena together.
///
/// The server keeps only the circle code, the novena, its start date, and for
/// each member a first name or initial, an anonymous device id, a hashed
/// member secret and the days marked as prayed. There is no account.
class NovenaCircles {
  const NovenaCircles._();

  static const String endpoint =
      'https://modernlife.studio/prayerlife/circle/api.php';
  static const String inviteBase =
      'https://modernlife.studio/prayerlife/circle/index.php?code=';

  static const String storageKey = 'novena_circles_v1';
  static const String deviceKey = 'novena_circles_device_v1';
  static const String nameKey = 'novena_circles_name_v1';

  static const String alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const int codeLength = 10;
  static const int maxName = 20;

  static final ValueNotifier<int> changes = ValueNotifier<int>(0);

  /// Test hook.
  @visibleForTesting
  static CircleTransport? debugTransport;

  static void _changed() => changes.value++;

  static String _hex(int bytes) {
    final math.Random r = math.Random.secure();
    return <String>[
      for (int i = 0; i < bytes; i++)
        r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  /// This device's anonymous id, created once.
  static String deviceId() {
    final String? saved = AppStorage.getStr(deviceKey);
    if (saved != null && RegExp(r'^[a-f0-9]{32}$').hasMatch(saved)) {
      return saved;
    }
    final String id = _hex(16);
    AppStorage.setStr(deviceKey, id);
    return id;
  }

  static String? savedName() => AppStorage.getStr(nameKey);

  /// Keeps the first word only, without a trailing full stop.
  static String normaliseName(String raw) {
    final String first = raw.trim().split(RegExp(r'\s+')).first;
    final String n = first.replaceAll(RegExp(r'\.$'), '');
    return n;
  }

  static bool validName(String raw) {
    final String n = normaliseName(raw);
    return n.isNotEmpty &&
        n.runes.length <= maxName &&
        RegExp(r"^\p{L}[\p{L}\p{M}'’-]*$", unicode: true).hasMatch(n);
  }

  static String normaliseCode(String raw) =>
      raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  static bool validCode(String code) =>
      code.length == codeLength && code.split('').every(alphabet.contains);

  /// A code typed or pasted, or taken from an invite link.
  static String? codeFrom(String raw) {
    final String t = raw.trim();
    final Uri? uri = Uri.tryParse(t);
    if (uri != null && uri.queryParameters['code'] != null) {
      final String c = normaliseCode(uri.queryParameters['code']!);
      return validCode(c) ? c : null;
    }
    final String c = normaliseCode(t);
    return validCode(c) ? c : null;
  }

  static String inviteLink(String code) => '$inviteBase$code';

  static String appLink(String code) => 'catholicprayerlife://circle/join?code=$code';

  /// Novenas a circle can pray: the original nine-day novena and the catalogue.
  static bool isNovena(String id) =>
      id == Journeys.novenaId || id.startsWith('novena-');

  static List<CircleMembership> all() {
    final String? raw = AppStorage.getStr(storageKey);
    if (raw == null) return <CircleMembership>[];
    try {
      final Object? o = jsonDecode(raw);
      if (o is! List) return <CircleMembership>[];
      return <CircleMembership>[
        for (final Object? e in o)
          if (CircleMembership.fromJson(e) case final CircleMembership m) m,
      ];
    } on FormatException {
      return <CircleMembership>[];
    }
  }

  static CircleMembership? membership(String code) {
    for (final CircleMembership m in all()) {
      if (m.code == code) return m;
    }
    return null;
  }

  static void _save(List<CircleMembership> list) {
    AppStorage.setStr(
      storageKey,
      jsonEncode(<Object?>[for (final CircleMembership m in list) m.toJson()]),
    );
    _changed();
  }

  static void _put(CircleMembership m) {
    final List<CircleMembership> list = all();
    final int i = list.indexWhere((CircleMembership e) => e.code == m.code);
    if (i < 0) {
      list.add(m);
    } else {
      list[i] = m;
    }
    _save(list);
  }

  static void _remove(String code) {
    _save(<CircleMembership>[
      for (final CircleMembership m in all())
        if (m.code != code) m,
    ]);
  }

  static void setReminders(String code, bool on) {
    final CircleMembership? m = membership(code);
    if (m == null) return;
    _put(m.copyWith(remindersOn: on));
  }

  /// Hosting needs the lifetime unlock or the monthly subscription.
  static bool get canHost => Entitlement.instance.hasPaidAccess;

  static Future<Map<String, Object?>> _send(Map<String, Object?> body) async {
    final CircleTransport? hook = debugTransport;
    final Map<String, Object?> reply;
    try {
      reply = hook != null ? await hook(body) : await _post(body);
    } on CircleException {
      rethrow;
    } catch (_) {
      throw const CircleException(CircleError.network);
    }
    if (reply['ok'] == true) return reply;
    throw CircleException(switch (reply['error']) {
      'not_found' => CircleError.notFound,
      'not_member' => CircleError.notMember,
      'full' => CircleError.full,
      'bad_name' => CircleError.badName,
      'bad_code' => CircleError.badCode,
      'network' => CircleError.network,
      _ => CircleError.server,
    });
  }

  static Future<Map<String, Object?>> _post(Map<String, Object?> body) async {
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final HttpClientRequest req = await client
          .postUrl(Uri.parse(endpoint))
          .timeout(const Duration(seconds: 10));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(body));
      final HttpClientResponse res = await req.close().timeout(
        const Duration(seconds: 15),
      );
      final String text = await res
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 15));
      final Object? o = jsonDecode(text);
      if (o is Map) return o.cast<String, Object?>();
      throw const CircleException(CircleError.server);
    } finally {
      client.close(force: true);
    }
  }

  static CircleState _state(Map<String, Object?> reply) {
    final CircleState? s = CircleState.fromJson(reply);
    if (s == null) throw const CircleException(CircleError.server);
    return s;
  }

  static Future<CircleMembership> create({
    required String novenaId,
    required String name,
    DateTime? now,
  }) async {
    if (!canHost) throw const CircleException(CircleError.notMember);
    if (!validName(name)) throw const CircleException(CircleError.badName);
    final String secret = _hex(32);
    final Map<String, Object?> reply = await _send(<String, Object?>{
      'action': 'create',
      'novena': novenaId,
      'start': SpiritualDays.dayKey(now ?? DateTime.now()),
      'name': normaliseName(name),
      'device': deviceId(),
      'secret': secret,
    });
    final CircleState s = _state(reply);
    AppStorage.setStr(nameKey, normaliseName(name));
    final CircleMembership m = CircleMembership(
      code: s.code,
      secret: secret,
      host: true,
      cached: s,
    );
    _put(m);
    return m;
  }

  static Future<CircleMembership> join({
    required String code,
    required String name,
  }) async {
    final String? c = codeFrom(code);
    if (c == null) throw const CircleException(CircleError.badCode);
    if (!validName(name)) throw const CircleException(CircleError.badName);
    final CircleMembership? existing = membership(c);
    final String secret = existing?.secret ?? _hex(32);
    final Map<String, Object?> reply = await _send(<String, Object?>{
      'action': 'join',
      'code': c,
      'name': normaliseName(name),
      'device': deviceId(),
      'secret': secret,
    });
    final CircleState s = _state(reply);
    AppStorage.setStr(nameKey, normaliseName(name));
    final CircleMembership m = CircleMembership(
      code: s.code,
      secret: secret,
      host: s.member(deviceId())?.host ?? false,
      cached: s,
      remindersOn: existing?.remindersOn ?? true,
    );
    _put(m);
    return m;
  }

  static Future<CircleState> refresh(String code) async {
    final CircleMembership? m = membership(code);
    if (m == null) throw const CircleException(CircleError.notMember);
    try {
      final Map<String, Object?> reply = await _send(<String, Object?>{
        'action': 'state',
        'code': code,
        'device': deviceId(),
        'secret': m.secret,
      });
      final CircleState s = _state(reply);
      _put(m.copyWith(cached: s));
      return s;
    } on CircleException catch (e) {
      if (e.error == CircleError.notFound || e.error == CircleError.notMember) {
        _remove(code);
      }
      rethrow;
    }
  }

  static Future<void> markPrayed(String code, DateTime day, {bool on = true}) async {
    final CircleMembership? m = membership(code);
    if (m == null) throw const CircleException(CircleError.notMember);
    final Map<String, Object?> reply = await _send(<String, Object?>{
      'action': 'pray',
      'code': code,
      'day': SpiritualDays.dayKey(day),
      'on': on,
      'device': deviceId(),
      'secret': m.secret,
    });
    _put(m.copyWith(cached: _state(reply)));
  }

  /// If this device has prayed the circle's novena today in the app, tell
  /// the circle, so members do not have to tick it twice.
  static Future<void> syncPrayed(String code, DateTime now) async {
    final CircleMembership? m = membership(code);
    final CircleState? s = m?.cached;
    if (m == null || s == null) return;
    final CircleMember? me = s.member(deviceId());
    if (me == null || me.prayedOn(now)) return;
    final JourneyProgress? p = Journeys.progress(s.novenaId);
    if (p == null || !p.prayedDays.contains(SpiritualDays.dayKey(now))) return;
    await markPrayed(code, now);
  }

  /// Leaves the circle and deletes this member's name and prayed days from
  /// the server. If the host leaves, the circle closes for everyone.
  static Future<void> leave(String code) async {
    final CircleMembership? m = membership(code);
    if (m == null) return;
    try {
      await _send(<String, Object?>{
        'action': 'leave',
        'code': code,
        'device': deviceId(),
        'secret': m.secret,
      });
    } on CircleException catch (e) {
      if (e.error != CircleError.notFound && e.error != CircleError.notMember) {
        rethrow;
      }
    }
    _remove(code);
  }

  /// Circles whose reminders are on and whose novena has not ended.
  static List<CircleMembership> reminderCircles(DateTime now) =>
      <CircleMembership>[
        for (final CircleMembership m in all())
          if (m.remindersOn &&
              m.cached != null &&
              !m.cached!.finished(DayMath.addDays(now, -1)))
            m,
      ];
}
