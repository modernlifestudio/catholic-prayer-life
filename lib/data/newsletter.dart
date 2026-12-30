import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

enum NewsletterResult {
  pending,
  alreadySubscribed,
  invalid,
  rateLimited,
  failed,
  rejected,
  busy,
}

class NewsletterResponse {
  const NewsletterResponse(this.statusCode, this.body, {this.retryAfter});

  final int statusCode;
  final String body;
  final String? retryAfter;
}

typedef NewsletterTransport =
    Future<NewsletterResponse> Function(
      Uri uri,
      Map<String, String> headers,
      String body,
    );

class Newsletter extends ChangeNotifier {
  Newsletter({
    required this.source,
    required this.read,
    required this.write,
    this.onSuccess,
  });

  static final Uri endpoint = Uri.parse(
    'https://modernlife.studio/api/subscribe.php',
  );

  final String source;
  final String? Function() read;
  final FutureOr<void> Function(String? value) write;
  final void Function(NewsletterResult result)? onSuccess;

  NewsletterTransport? debugTransport;
  Future<bool> Function()? debugConnectivity;
  DateTime Function() clock = DateTime.now;

  bool _busy = false;
  bool get busy => _busy;
  Timer? _monitor;
  bool _active = false;
  bool _checking = false;
  bool _sawOffline = false;

  Map<String, dynamic> _data() {
    try {
      final String? raw = read();
      if (raw == null) return <String, dynamic>{};
      final Object? value = jsonDecode(raw);
      if (value is Map<String, dynamic>) return value;
    } catch (_) {}
    return <String, dynamic>{};
  }

  Future<void> _save(Map<String, dynamic> data) async {
    await write(data.isEmpty ? null : jsonEncode(data));
  }

  String? get savedEmail => _data()['email'] as String?;
  String? get savedFirstName => _data()['firstName'] as String?;

  NewsletterResult? get result {
    final Object? name = _data()['result'];
    for (final NewsletterResult r in NewsletterResult.values) {
      if (r.name == name) {
        if (r == NewsletterResult.failed || r == NewsletterResult.busy) {
          return NewsletterResult.failed;
        }
        return r;
      }
    }
    return null;
  }

  bool get accepted {
    final NewsletterResult? r = result;
    return r == NewsletterResult.pending ||
        r == NewsletterResult.alreadySubscribed;
  }

  bool get retryPending {
    final Map<String, dynamic> d = _data();
    return d['retry'] == true && d['email'] is String;
  }

  DateTime? get retryAfter {
    final Object? ms = _data()['retryAfter'];
    return ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  bool get limited {
    final DateTime? until = retryAfter;
    return until != null && clock().isBefore(until);
  }

  static bool isValidEmail(String input) {
    final String email = input.trim();
    if (email.isEmpty || email.length > 254) return false;
    final List<String> parts = email.split('@');
    if (parts.length != 2) return false;
    final String local = parts[0];
    final String domain = parts[1];
    if (local.isEmpty ||
        local.length > 64 ||
        local.startsWith('.') ||
        local.endsWith('.') ||
        local.contains('..') ||
        !RegExp(r"^[A-Za-z0-9.!#$%&'*+/=?^_{}|~-]+$").hasMatch(local)) {
      return false;
    }
    final List<String> labels = domain.split('.');
    if (labels.length < 2) return false;
    final RegExp label = RegExp(
      r'^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$',
    );
    if (labels.any((String l) => !label.hasMatch(l))) return false;
    return RegExp(r'^[A-Za-z]{2,63}$').hasMatch(labels.last);
  }

  static Future<NewsletterResponse> _post(
    Uri uri,
    Map<String, String> headers,
    String body,
  ) async {
    final HttpClient client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    Future<NewsletterResponse> send() async {
      final HttpClientRequest request = await client.postUrl(uri);
      request.followRedirects = false;
      headers.forEach(request.headers.set);
      final List<int> bytes = utf8.encode(body);
      request.contentLength = bytes.length;
      request.add(bytes);
      final HttpClientResponse response = await request.close();
      final String? retryAfter = response.headers.value('retry-after');
      if (response.statusCode == 429) {
        return NewsletterResponse(429, '', retryAfter: retryAfter);
      }
      final String text = await response
          .transform(const Utf8Decoder(allowMalformed: true))
          .join();
      return NewsletterResponse(
        response.statusCode,
        text,
        retryAfter: retryAfter,
      );
    }

    try {
      return await send().timeout(const Duration(seconds: 15));
    } finally {
      client.close(force: true);
    }
  }

  static Future<bool> _reachable() async {
    try {
      final Socket socket = await Socket.connect(
        endpoint.host,
        443,
        timeout: const Duration(seconds: 4),
      );
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  DateTime _parseRetryAfter(String? header) {
    final DateTime now = clock();
    final String value = (header ?? '').trim();
    final int? seconds = int.tryParse(value);
    if (seconds != null && seconds >= 0) {
      return now.add(Duration(seconds: seconds));
    }
    if (value.isNotEmpty) {
      try {
        final DateTime date = HttpDate.parse(value);
        return date.isAfter(now) ? date : now;
      } catch (_) {}
    }
    return now.add(const Duration(minutes: 1));
  }

  Future<NewsletterResult> subscribe(String input, {String? firstName}) async {
    final String email = input.trim();
    if (!isValidEmail(email)) {
      if (!_busy) {
        await cancel();
      }
      return NewsletterResult.invalid;
    }
    if (_busy) return NewsletterResult.busy;
    final String? name = firstName == null
        ? null
        : String.fromCharCodes(firstName.trim().runes.take(80));
    return _send(email, name, automatic: false);
  }

  Future<NewsletterResult> _send(
    String email,
    String? firstName, {
    required bool automatic,
  }) async {
    if (_busy) return NewsletterResult.busy;
    if (limited) {
      _busy = true;
      try {
        final Map<String, dynamic> d = _data();
        await _save(<String, dynamic>{
          'email': email,
          'firstName': ?firstName,
          'result': NewsletterResult.rateLimited.name,
          'retryAfter': d['retryAfter'],
        });
        _stopMonitor();
      } finally {
        _busy = false;
        notifyListeners();
      }
      return NewsletterResult.rateLimited;
    }

    _busy = true;
    _stopMonitor();
    notifyListeners();
    final Map<String, Object> payload = <String, Object>{
      'email': email,
      'first_name': ?firstName,
      'source': source,
      'list': 'modernlife',
      'website': '',
    };
    final Map<String, dynamic> stored = <String, dynamic>{
      'email': email,
      'firstName': ?firstName,
    };
    NewsletterResult outcome = NewsletterResult.failed;
    try {
      await _save(<String, dynamic>{
        ...stored,
        'result': NewsletterResult.busy.name,
        'retry': !automatic,
      });
      bool networkFailure = false;
      try {
        final NewsletterResponse response = await (debugTransport ?? _post)(
          endpoint,
          const <String, String>{
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          jsonEncode(payload),
        );
        Map<dynamic, dynamic> body = const <dynamic, dynamic>{};
        try {
          final Object? decoded = jsonDecode(response.body);
          if (decoded is Map) body = decoded;
        } catch (_) {}

        if (response.statusCode == 429) {
          outcome = NewsletterResult.rateLimited;
          stored['retryAfter'] = _parseRetryAfter(
            response.retryAfter,
          ).millisecondsSinceEpoch;
        } else if (response.statusCode >= 500 && response.statusCode <= 599) {
          outcome = NewsletterResult.failed;
        } else if (response.statusCode == 400 &&
            (body['error'] == 'invalid_email' ||
                body['error'] == 'email_required')) {
          outcome = NewsletterResult.invalid;
        } else if (response.statusCode == 200 &&
            body['ok'] == true &&
            body['status'] == 'pending') {
          outcome = NewsletterResult.pending;
        } else if (response.statusCode == 200 &&
            body['ok'] == true &&
            body['status'] == 'already_subscribed') {
          outcome = NewsletterResult.alreadySubscribed;
        } else {
          outcome = NewsletterResult.rejected;
        }
      } catch (_) {
        outcome = NewsletterResult.failed;
        networkFailure = true;
      }

      if (outcome == NewsletterResult.pending ||
          outcome == NewsletterResult.alreadySubscribed) {
        await _save(<String, dynamic>{'result': outcome.name});
        onSuccess?.call(outcome);
      } else {
        await _save(<String, dynamic>{
          ...stored,
          'result': outcome.name,
          'retry': outcome == NewsletterResult.failed && !automatic,
        });
        _sawOffline = networkFailure;
      }
      return outcome;
    } finally {
      _busy = false;
      _startMonitor();
      notifyListeners();
    }
  }

  Future<void> retryIfNeeded() async {
    if (_busy || !retryPending) return;
    final String? email = savedEmail;
    if (email == null) return;
    await _send(email, savedFirstName, automatic: true);
  }

  Future<void> checkConnectivity() async {
    if (_busy || _checking || !retryPending) return;
    _checking = true;
    try {
      bool online = false;
      try {
        online = await (debugConnectivity ?? _reachable)();
      } catch (_) {}
      if (!retryPending || _busy) return;
      if (!online) {
        _sawOffline = true;
      } else if (_sawOffline) {
        await retryIfNeeded();
      }
    } finally {
      _checking = false;
    }
  }

  Future<void> cancel() async {
    if (_busy) return;
    _stopMonitor();
    final Map<String, dynamic> d = _data();
    final bool hadLimit = limited;
    await _save(
      hadLimit ? <String, dynamic>{'retryAfter': d['retryAfter']} : {},
    );
    notifyListeners();
  }

  Future<void> edited(String value) async {
    if (_busy || accepted) return;
    final Map<String, dynamic> d = _data();
    if (d.isEmpty) return;
    if (value.trim() != savedEmail) {
      _stopMonitor();
      await _save(<String, dynamic>{
        if (value.trim().isNotEmpty) 'email': value.trim(),
        if (limited) 'retryAfter': d['retryAfter'],
      });
      notifyListeners();
    }
  }

  Future<void> start() async {
    _active = true;
    await opened();
  }

  Future<void> opened() async {
    _active = true;
    await retryIfNeeded();
    _startMonitor();
  }

  void pause() {
    _active = false;
    _stopMonitor();
  }

  void stop() => pause();

  void _startMonitor() {
    if (!_active || !retryPending || _busy || _monitor != null) return;
    _monitor = Timer.periodic(const Duration(seconds: 5), (_) {
      unawaited(checkConnectivity());
    });
  }

  void _stopMonitor() {
    _monitor?.cancel();
    _monitor = null;
  }

  void debugReset() {
    _stopMonitor();
    _busy = false;
    _active = false;
    _checking = false;
    _sawOffline = false;
    debugTransport = null;
    debugConnectivity = null;
    clock = DateTime.now;
  }
}
