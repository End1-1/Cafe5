import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class NewOrderSound {
  NewOrderSound();

  final AudioPlayer _player = AudioPlayer();
  bool _ready = false;

  Future<void> prepare() async {
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      _ready = true;
    } catch (e) {
      if (kDebugMode) debugPrint('sound prepare: $e');
      _ready = false;
    }
  }

  Future<void> play() async {
    try {
      if (_ready) {
        await _player.stop();
        await _player.play(AssetSource('sounds/new_order.wav'));
        return;
      }
    } catch (e) {
      if (kDebugMode) debugPrint('asset sound failed: $e');
    }
    await SystemSound.play(SystemSoundType.alert);
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
