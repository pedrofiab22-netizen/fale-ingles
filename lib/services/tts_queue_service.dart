import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:just_audio/just_audio.dart';

class TtsQueueService {
  final AudioPlayer _player = AudioPlayer();
  final List<Uint8List> _queue = <Uint8List>[];
  bool _playing = false;

  Future<void> enqueueBase64(String base64Audio) async {
    _queue.add(base64Decode(base64Audio));
    await _playNext();
  }

  Future<void> enqueueBytes(Uint8List bytes) async {
    _queue.add(bytes);
    await _playNext();
  }

  Future<void> _playNext() async {
    if (_playing || _queue.isEmpty) return;
    _playing = true;

    while (_queue.isNotEmpty) {
      final bytes = _queue.removeAt(0);
      await _player.setAudioSource(_MemoryAudioSource(bytes));
      await _player.play();
      await _player.playerStateStream.firstWhere(
        (state) => state.processingState == ProcessingState.completed,
      );
    }

    _playing = false;
  }

  Future<void> clear() async {
    _queue.clear();
    await _player.stop();
  }

  Future<void> dispose() async {
    await clear();
    await _player.dispose();
  }
}

class _MemoryAudioSource extends StreamAudioSource {
  _MemoryAudioSource(this.bytes);

  final Uint8List bytes;

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final safeStart = start ?? 0;
    final safeEnd = end ?? bytes.length;
    return StreamAudioResponse(
      sourceLength: bytes.length,
      contentLength: safeEnd - safeStart,
      offset: safeStart,
      stream: Stream<List<int>>.value(bytes.sublist(safeStart, safeEnd)),
      contentType: 'audio/mpeg',
    );
  }
}
