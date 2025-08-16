import 'dart:math';
import 'dart:typed_data';
import 'dart:io';

/// Simple sound generator for creating basic touch and selection sounds
/// This creates WAV files that can be used as placeholders
class SoundGenerator {
  static const int sampleRate = 44100;
  
  /// Generate a simple sine wave tone
  static Float32List generateTone(double frequency, double duration, double amplitude) {
    final numSamples = (sampleRate * duration).round();
    final samples = Float32List(numSamples);
    
    for (int i = 0; i < numSamples; i++) {
      final t = i / sampleRate;
      samples[i] = (amplitude * sin(2 * pi * frequency * t)).toDouble();
    }
    
    return samples;
  }
  
  /// Generate a touch sound (short, soft beep)
  static Float32List generateTouchSound() {
    // 800Hz tone for 0.1 seconds with fade in/out
    final tone = generateTone(800, 0.1, 0.3);
    
    // Apply fade in/out envelope
    final fadeLength = (0.01 * sampleRate).round();
    for (int i = 0; i < fadeLength; i++) {
      final fade = i / fadeLength;
      tone[i] *= fade;
      tone[tone.length - 1 - i] *= fade;
    }
    
    return tone;
  }
  
  /// Generate a selection sound (melodic chime)
  static Float32List generateSelectionSound() {
    final samples = Float32List((0.5 * sampleRate).round());
    
    // Create a pleasant chord progression
    final frequencies = [523.25, 659.25, 783.99]; // C5, E5, G5
    final durations = [0.2, 0.15, 0.15];
    
    int offset = 0;
    for (int i = 0; i < frequencies.length; i++) {
      final tone = generateTone(frequencies[i], durations[i], 0.4);
      
      // Apply envelope
      final fadeLength = (0.02 * sampleRate).round();
      for (int j = 0; j < fadeLength && j < tone.length; j++) {
        final fade = j / fadeLength;
        tone[j] *= fade;
        tone[tone.length - 1 - j] *= fade;
      }
      
      // Mix into samples
      for (int j = 0; j < tone.length && offset + j < samples.length; j++) {
        samples[offset + j] += tone[j];
      }
      
      offset += (durations[i] * sampleRate * 0.8).round();
    }
    
    // Normalize
    double maxValue = 0;
    for (final sample in samples) {
      if (sample.abs() > maxValue) maxValue = sample.abs();
    }
    if (maxValue > 0) {
      for (int i = 0; i < samples.length; i++) {
        samples[i] = samples[i] / maxValue * 0.5;
      }
    }
    
    return samples;
  }
  
  /// Convert Float32List to WAV file bytes
  static Uint8List samplesToWav(Float32List samples) {
    final bytesPerSample = 2; // 16-bit
    final numChannels = 1; // Mono
    final byteRate = sampleRate * numChannels * bytesPerSample;
    final blockAlign = numChannels * bytesPerSample;
    final dataSize = samples.length * bytesPerSample;
    final fileSize = 36 + dataSize;
    
    final buffer = ByteData(44 + dataSize);
    int offset = 0;
    
    // RIFF header
    buffer.setUint8(offset++, 0x52); // R
    buffer.setUint8(offset++, 0x49); // I
    buffer.setUint8(offset++, 0x46); // F
    buffer.setUint8(offset++, 0x46); // F
    buffer.setUint32(offset, fileSize, Endian.little); offset += 4;
    buffer.setUint8(offset++, 0x57); // W
    buffer.setUint8(offset++, 0x41); // A
    buffer.setUint8(offset++, 0x56); // V
    buffer.setUint8(offset++, 0x45); // E
    
    // fmt chunk
    buffer.setUint8(offset++, 0x66); // f
    buffer.setUint8(offset++, 0x6D); // m
    buffer.setUint8(offset++, 0x74); // t
    buffer.setUint8(offset++, 0x20); // space
    buffer.setUint32(offset, 16, Endian.little); offset += 4; // Chunk size
    buffer.setUint16(offset, 1, Endian.little); offset += 2; // Audio format (PCM)
    buffer.setUint16(offset, numChannels, Endian.little); offset += 2;
    buffer.setUint32(offset, sampleRate, Endian.little); offset += 4;
    buffer.setUint32(offset, byteRate, Endian.little); offset += 4;
    buffer.setUint16(offset, blockAlign, Endian.little); offset += 2;
    buffer.setUint16(offset, 16, Endian.little); offset += 2; // Bits per sample
    
    // data chunk
    buffer.setUint8(offset++, 0x64); // d
    buffer.setUint8(offset++, 0x61); // a
    buffer.setUint8(offset++, 0x74); // t
    buffer.setUint8(offset++, 0x61); // a
    buffer.setUint32(offset, dataSize, Endian.little); offset += 4;
    
    // Convert samples to 16-bit PCM
    for (final sample in samples) {
      final value = (sample.clamp(-1.0, 1.0) * 32767).round();
      buffer.setInt16(offset, value, Endian.little);
      offset += 2;
    }
    
    return buffer.buffer.asUint8List();
  }
  
  /// Generate and save sound files
  static Future<void> generateSoundFiles() async {
    final touchSound = generateTouchSound();
    final selectionSound = generateSelectionSound();
    
    final touchWav = samplesToWav(touchSound);
    final selectionWav = samplesToWav(selectionSound);
    
    // Save files
    final touchFile = File('assets/sounds/touch.wav');
    final selectionFile = File('assets/sounds/selection.wav');
    
    await touchFile.writeAsBytes(touchWav);
    await selectionFile.writeAsBytes(selectionWav);
    
    print('Sound files generated successfully!');
  }
}