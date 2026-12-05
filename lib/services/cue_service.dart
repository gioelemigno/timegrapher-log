import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Side effects of a session: the photo cue and keeping the screen awake.
abstract class CueService {
  /// Beep and/or vibrate (the photo cue; used nowhere else).
  Future<void> cue({required bool beep, required bool vibrate});

  /// Keep the screen on while a session is open.
  Future<void> keepAwake(bool on);
}

/// A short double beep as a 16-bit mono WAV, built in code so that no audio
/// asset is needed.
Uint8List buildBeepWav() {
  const rate = 22050;
  final samples = <int>[];

  void tone(double seconds) {
    final n = (rate * seconds).round();
    final fade = rate * 0.01;
    for (var i = 0; i < n; i++) {
      final env = math.min(1.0, math.min(i, n - i) / fade);
      final v = math.sin(2 * math.pi * 1000 * i / rate) * 0.8 * env;
      samples.add((v * 32767).round());
    }
  }

  void silence(double seconds) =>
      samples.addAll(List.filled((rate * seconds).round(), 0));

  tone(0.22);
  silence(0.12);
  tone(0.22);

  final bytes = ByteData(44 + samples.length * 2);
  void text(int offset, String s) {
    for (var i = 0; i < s.length; i++) {
      bytes.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  text(0, 'RIFF');
  bytes.setUint32(4, 36 + samples.length * 2, Endian.little);
  text(8, 'WAVE');
  text(12, 'fmt ');
  bytes.setUint32(16, 16, Endian.little);
  bytes.setUint16(20, 1, Endian.little); // PCM
  bytes.setUint16(22, 1, Endian.little); // mono
  bytes.setUint32(24, rate, Endian.little);
  bytes.setUint32(28, rate * 2, Endian.little);
  bytes.setUint16(32, 2, Endian.little);
  bytes.setUint16(34, 16, Endian.little);
  text(36, 'data');
  bytes.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    bytes.setInt16(44 + i * 2, samples[i], Endian.little);
  }
  return bytes.buffer.asUint8List();
}

class DeviceCueService implements CueService {
  AudioPlayer? _player;
  Uint8List? _wav;

  @override
  Future<void> cue({required bool beep, required bool vibrate}) async {
    if (vibrate) {
      try {
        if (await Vibration.hasVibrator()) {
          await Vibration.vibrate(pattern: [0, 300, 150, 300]);
        }
      } catch (_) {
        // No vibrator or no permission: the beep still plays.
      }
    }
    if (beep) {
      try {
        _wav ??= buildBeepWav();
        final player = _player ??= AudioPlayer();
        await player.play(BytesSource(_wav!, mimeType: 'audio/wav'));
      } catch (_) {
        // Silent device or audio error: the screen still shows the cue.
      }
    }
  }

  @override
  Future<void> keepAwake(bool on) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } catch (_) {
      // Not available (for example in tests).
    }
  }
}

final cueServiceProvider = Provider<CueService>((ref) {
  final service = DeviceCueService();
  return service;
});
