import 'dart:async';
import 'dart:typed_data';

import 'package:record/record.dart';

class AudioFrame {
  AudioFrame({required this.bytes, required this.amplitude, required this.timestamp});

  final Uint8List bytes;
  final double amplitude;
  final DateTime timestamp;
}

class AudioStreamService {
  final AudioRecorder _recorder = AudioRecorder();
  final StreamController<AudioFrame> _controller = StreamController.broadcast();

  StreamSubscription<Uint8List>? _sub;

  Stream<AudioFrame> get frames => _controller.stream;

  Future<void> start() async {
    if (!await _recorder.hasPermission()) {
      throw StateError('Permissão de microfone negada.');
    }

    final stream = await _recorder.startStream(const RecordConfig(
      encoder: AudioEncoder.pcm16bits,
      sampleRate: 16000,
      numChannels: 1,
      bitRate: 128000,
    ));

    _sub = stream.listen((bytes) {
      _controller.add(AudioFrame(
        bytes: bytes,
        amplitude: _estimateAmplitude(bytes),
        timestamp: DateTime.now(),
      ));
    });
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    if (await _recorder.isRecording()) {
      await _recorder.stop();
    }
  }

  Future<void> dispose() async {
    await stop();
    await _controller.close();
    _recorder.dispose();
  }

  double _estimateAmplitude(Uint8List bytes) {
    if (bytes.isEmpty) return 0;
    var peaks = 0;
    for (var i = 0; i < bytes.length; i += 2) {
      final sample = bytes[i];
      if (sample > peaks) peaks = sample;
    }
    return peaks / 255;
  }
}
