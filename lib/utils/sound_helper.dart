import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundHelper {
  static final AudioPlayer _touchPlayer = AudioPlayer();
  static final AudioPlayer _selectionPlayer = AudioPlayer();
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // Configure audio players
      await _touchPlayer.setReleaseMode(ReleaseMode.stop);
      await _selectionPlayer.setReleaseMode(ReleaseMode.stop);
      
      // Set volume
      await _touchPlayer.setVolume(0.5);
      await _selectionPlayer.setVolume(0.7);
      
      _isInitialized = true;
    } catch (e) {
      if (kDebugMode) {
        print('Failed to initialize sounds: $e');
      }
    }
  }

  static Future<void> playTouchSound() async {
    try {
      if (!_isInitialized) await initialize();
      
      // Play touch sound
      await _touchPlayer.play(AssetSource('sounds/touch.wav'));
    } catch (e) {
      if (kDebugMode) {
        print('Failed to play touch sound: $e');
      }
    }
  }

  static Future<void> playSelectionSound() async {
    try {
      if (!_isInitialized) await initialize();
      
      // Play selection sound
      await _selectionPlayer.play(AssetSource('sounds/selection.wav'));
    } catch (e) {
      if (kDebugMode) {
        print('Failed to play selection sound: $e');
      }
    }
  }

  static void dispose() {
    _touchPlayer.dispose();
    _selectionPlayer.dispose();
    _isInitialized = false;
  }
}