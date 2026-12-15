import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Short, soft cues. [platformEnabled] is off in tests so plugins are never touched.
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  bool enabled = true;
  bool platformEnabled = true;
  final Map<String, AudioPlayer> _players = {};

  Future<void> play(String name) async {
    if (!enabled || !platformEnabled) return;
    try {
      final player = _players.putIfAbsent(name, AudioPlayer.new);
      await player.stop();
      await player.play(AssetSource('sfx/$name.wav'));
    } catch (e) {
      debugPrint('Tidyalo audio: $e');
    }
  }

  Future<void> tap() => play('tap');
  Future<void> place() => play('place');
  Future<void> complete() => play('complete');
  Future<void> win() => play('win');
  Future<void> deny() => play('deny');
}

class Haptics {
  Haptics._();

  static bool enabled = true;
  static bool platformEnabled = true;

  static Future<void> _run(Future<void> Function() call) async {
    if (!enabled || !platformEnabled) return;
    try {
      await call();
    } catch (_) {}
  }

  static Future<void> tap() => _run(HapticFeedback.selectionClick);
  static Future<void> place() => _run(HapticFeedback.lightImpact);
  static Future<void> deny() => _run(HapticFeedback.lightImpact);
  static Future<void> win() => _run(HapticFeedback.mediumImpact);
}

/// Repeating decoration. Tests turn this off so pumps can settle.
class Motion {
  static bool ambient = true;
}
