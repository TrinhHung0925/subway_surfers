import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';

class SoundService {
  static final SoundService instance = SoundService._();
  SoundService._();

  final AudioPlayer _coinPlayer = AudioPlayer();
  final AudioPlayer _crashPlayer = AudioPlayer();
  final AudioPlayer _bgmPlayer = AudioPlayer();

  bool _initialized = false;
  late String _coinPath;
  late String _crashPath;
  late String _bgmPath;

  bool get soundEnabled => GetStorage().read('soundEnabled') ?? true;
  bool get vibrationEnabled => GetStorage().read('vibrationEnabled') ?? true;

  Future<void> init() async {
    if (_initialized) return;

    final tempDir = Directory.systemTemp;
    _coinPath = '${tempDir.path}/ss_coin.wav';
    _crashPath = '${tempDir.path}/ss_crash.wav';
    _bgmPath = '${tempDir.path}/ss_bgm.wav';

    await Future.wait([
      File(_coinPath).writeAsBytes(_generateCoinSound()),
      File(_crashPath).writeAsBytes(_generateCrashSound()),
      File(_bgmPath).writeAsBytes(_generateBgm()),
    ]);

    await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
    await _bgmPlayer.setVolume(0.3);
    _initialized = true;
  }

  Future<void> playCoinSound() async {
    if (!soundEnabled) return;
    await _coinPlayer.stop();
    await _coinPlayer.play(DeviceFileSource(_coinPath));
  }

  Future<void> playCrashSound() async {
    if (!soundEnabled) return;
    await _crashPlayer.stop();
    await _crashPlayer.play(DeviceFileSource(_crashPath));
  }

  Future<void> startBgm() async {
    if (!soundEnabled) return;
    await _bgmPlayer.play(DeviceFileSource(_bgmPath));
  }

  Future<void> stopBgm() async {
    await _bgmPlayer.stop();
  }

  void vibrateCoin() {
    if (!vibrationEnabled) return;
    HapticFeedback.lightImpact();
  }

  void vibrateCrash() {
    if (!vibrationEnabled) return;
    HapticFeedback.heavyImpact();
  }

  void dispose() {
    _coinPlayer.dispose();
    _crashPlayer.dispose();
    _bgmPlayer.dispose();
  }

  // --- WAV Generation ---

  Uint8List _buildWav(List<int> samples, {int sampleRate = 22050}) {
    int dataSize = samples.length * 2;
    int fileSize = 44 + dataSize;
    var bytes = ByteData(fileSize);

    // RIFF header
    _writeString(bytes, 0, 'RIFF');
    bytes.setUint32(4, fileSize - 8, Endian.little);
    _writeString(bytes, 8, 'WAVE');

    // fmt chunk
    _writeString(bytes, 12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little);
    bytes.setUint16(20, 1, Endian.little); // PCM
    bytes.setUint16(22, 1, Endian.little); // mono
    bytes.setUint32(24, sampleRate, Endian.little);
    bytes.setUint32(28, sampleRate * 2, Endian.little);
    bytes.setUint16(32, 2, Endian.little);
    bytes.setUint16(34, 16, Endian.little);

    // data chunk
    _writeString(bytes, 36, 'data');
    bytes.setUint32(40, dataSize, Endian.little);

    for (int i = 0; i < samples.length; i++) {
      bytes.setInt16(44 + i * 2, samples[i].clamp(-32768, 32767), Endian.little);
    }

    return bytes.buffer.asUint8List();
  }

  void _writeString(ByteData bytes, int offset, String str) {
    for (int i = 0; i < str.length; i++) {
      bytes.setUint8(offset + i, str.codeUnitAt(i));
    }
  }

  Uint8List _generateCoinSound() {
    const sampleRate = 22050;
    const duration = 0.18;
    int numSamples = (sampleRate * duration).toInt();
    var samples = <int>[];

    for (int i = 0; i < numSamples; i++) {
      double t = i / sampleRate;
      double envelope = (1.0 - t / duration);
      envelope *= envelope;
      // Two ascending tones: E6 → A6
      double freq = t < duration / 2 ? 1318.5 : 1760.0;
      double sample = sin(2 * pi * freq * t) * 0.5 * envelope;
      samples.add((sample * 32767).toInt());
    }

    return _buildWav(samples, sampleRate: sampleRate);
  }

  Uint8List _generateCrashSound() {
    const sampleRate = 22050;
    const duration = 0.4;
    int numSamples = (sampleRate * duration).toInt();
    var samples = <int>[];
    var rng = Random(42);

    for (int i = 0; i < numSamples; i++) {
      double t = i / sampleRate;
      double envelope = (1.0 - t / duration);
      envelope *= envelope * envelope;
      // Low frequency noise burst + impact
      double noise = (rng.nextDouble() * 2 - 1) * 0.4 * envelope;
      double impact = sin(2 * pi * 80 * t) * 0.5 * envelope;
      double sample = noise + impact;
      samples.add((sample * 32767).toInt());
    }

    return _buildWav(samples, sampleRate: sampleRate);
  }

  Uint8List _generateBgm() {
    const sampleRate = 22050;
    const bpm = 140.0;
    const beats = 32;
    double beatDuration = 60.0 / bpm;
    double totalDuration = beatDuration * beats;
    int numSamples = (sampleRate * totalDuration).toInt();
    var samples = <int>[];

    // Bass notes pattern (E2, G2, A2, B2)
    List<double> bassNotes = [82.41, 98.0, 110.0, 123.47];

    for (int i = 0; i < numSamples; i++) {
      double t = i / sampleRate;
      int beat = (t / beatDuration).floor() % beats;
      double beatT = (t % beatDuration) / beatDuration;

      // Bass
      double bassFreq = bassNotes[(beat ~/ 4) % bassNotes.length];
      double bassEnv = (1.0 - beatT).clamp(0, 1);
      bassEnv *= bassEnv;
      double bass = sin(2 * pi * bassFreq * t) * 0.25 * bassEnv;

      // Hi-hat on every beat
      double hihatEnv = beatT < 0.05 ? (1.0 - beatT / 0.05) : 0;
      double hihat = (Random(i).nextDouble() * 2 - 1) * 0.08 * hihatEnv;

      // Kick on beats 0, 4, 8...
      double kick = 0;
      if (beat % 4 == 0) {
        double kickEnv = beatT < 0.1 ? (1.0 - beatT / 0.1) : 0;
        kickEnv *= kickEnv;
        kick = sin(2 * pi * 55 * t * (1.0 - beatT * 0.5)) * 0.3 * kickEnv;
      }

      // Snare on beats 2, 6, 10...
      double snare = 0;
      if (beat % 4 == 2) {
        double snareEnv = beatT < 0.08 ? (1.0 - beatT / 0.08) : 0;
        snare = (Random(i + 1000).nextDouble() * 2 - 1) * 0.15 * snareEnv;
      }

      double sample = (bass + hihat + kick + snare).clamp(-0.9, 0.9);
      samples.add((sample * 32767).toInt());
    }

    return _buildWav(samples, sampleRate: sampleRate);
  }
}
