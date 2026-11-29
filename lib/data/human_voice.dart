import 'dart:async';
import 'dart:convert';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../models/prayer.dart';
import 'rights_flags.dart';

/// One bundled natural-voice recording of an English prayer.
@immutable
class VoiceClip {
  const VoiceClip({required this.id, required this.asset, required this.textHash, required this.ms});
  final String id;
  final String asset;
  final String textHash;
  final int ms;
}

/// Natural-voice recordings of the cleared English prayers, rendered ahead
/// of time (Kokoro, voice af_heart) and bundled in the app: nothing is
/// downloaded and nothing leaves the phone. A recording is used only when
/// the manifest's hash matches the exact words the prayer shows, so a text
/// change falls back to the device voice instead of playing stale audio.
class HumanVoice {
  const HumanVoice._();

  static const String manifestAsset = 'assets/audio/voice/manifest.json';

  static Map<String, VoiceClip> _clips = <String, VoiceClip>{};

  static int get count => _clips.length;

  static Future<void> load() async {
    try {
      install(await rootBundle.loadString(manifestAsset));
    } catch (_) {
      _clips = <String, VoiceClip>{};
    }
  }

  static void install(String raw) {
    final Map<String, dynamic> decoded = jsonDecode(raw) as Map<String, dynamic>;
    final String dir = decoded['dir'] as String;
    final Map<String, VoiceClip> clips = <String, VoiceClip>{};
    for (final dynamic item in decoded['clips'] as List<dynamic>) {
      final Map<String, dynamic> m = item as Map<String, dynamic>;
      final String id = m['id'] as String;
      if (isRightsFlagged(id)) continue;
      clips[id] = VoiceClip(
        id: id,
        asset: '$dir/$id.m4a',
        textHash: m['h'] as String,
        ms: (m['ms'] as num).toInt(),
      );
    }
    _clips = clips;
  }

  @visibleForTesting
  static void debugReset() => _clips = <String, VoiceClip>{};

  /// FNV-1a (32-bit) over the UTF-16 code units of [text], as 8 hex digits.
  /// The render script computes the same value.
  static String textHash(String text) {
    int h = 0x811c9dc5;
    for (final int unit in text.codeUnits) {
      h ^= unit;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(16).padLeft(8, '0');
  }

  /// The recording for the prayer as shown, or null (other language, not
  /// cleared, rights-flagged, or the words changed).
  static VoiceClip? clipFor(Prayer shown) {
    if (shown.contentLanguage != 'en') return null;
    final String? id = shown.bookId;
    if (id == null || isRightsFlagged(id)) return null;
    final VoiceClip? clip = _clips[id];
    if (clip == null || clip.textHash != textHash(shown.spokenText)) return null;
    return clip;
  }
}

/// Plays one recording. A seam so SpeechService can be tested without audio.
abstract class VoicePlayer {
  /// Starts [asset] at [speed]; [onDone] runs when it ends by itself.
  Future<bool> play(String asset, {required double speed, required VoidCallback onDone});
  Future<void> stop();
}

class JustAudioVoicePlayer implements VoicePlayer {
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _sub;

  @override
  Future<bool> play(String asset, {required double speed, required VoidCallback onDone}) async {
    try {
      // Playback + spoken audio, as for the device voice: heard with the
      // ring/silent switch on (the default ambient session is muted).
      final AudioSession session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      await session.setActive(true);
      await _sub?.cancel();
      final AudioPlayer player = _player ??= AudioPlayer();
      await player.stop();
      await player.setAudioSource(AudioSource.asset(asset));
      await player.setSpeed(speed);
      _sub = player.playerStateStream.listen((PlayerState s) {
        if (s.processingState == ProcessingState.completed) {
          onDone();
          player.stop();
        }
      });
      unawaited(player.play().catchError((Object _) => onDone()));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _sub?.cancel();
      _sub = null;
      await _player?.stop();
    } catch (_) {}
  }
}
