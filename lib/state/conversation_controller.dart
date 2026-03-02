import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_models.dart';
import '../services/api_service.dart';
import '../services/audio_stream_service.dart';
import '../services/tts_queue_service.dart';

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(baseUrl: const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:3000'));
});

final conversationProvider = StateNotifierProvider.autoDispose<ConversationController, ConversationState>((ref) {
  final api = ref.watch(apiServiceProvider);
  return ConversationController(api);
});

class ConversationController extends StateNotifier<ConversationState> {
  ConversationController(this._api)
      : _audio = AudioStreamService(),
        _tts = TtsQueueService(),
        super(const ConversationState(
          config: SetupConfig(myLang: 'pt-BR', otherLang: 'en-US', autoSpeak: true, noisyMode: false),
        ));

  final ApiService _api;
  final AudioStreamService _audio;
  final TtsQueueService _tts;

  StreamSubscription<AudioFrame>? _frameSub;
  final List<int> _chunkBuffer = <int>[];
  DateTime? _lastVoiceAt;

  void updateConfig(SetupConfig config) => state = state.copyWith(config: config);

  Future<void> startListening() async {
    await _audio.start();
    state = state.copyWith(status: PipelineStatus.listening, lastError: '');

    _frameSub = _audio.frames.listen((frame) async {
      state = state.copyWith(micLevel: frame.amplitude, warning: _warningForAmplitude(frame.amplitude));

      final isSpeech = _isSpeech(frame.amplitude, state.config.noisyMode);
      if (isSpeech) {
        _lastVoiceAt = frame.timestamp;
      }

      _chunkBuffer.addAll(frame.bytes);
      if (_shouldFlushChunk(frame.timestamp, isSpeech)) {
        final closeSentence = _shouldCloseSentence(frame.timestamp);
        final bytes = Uint8List.fromList(List<int>.from(_chunkBuffer));
        _chunkBuffer.clear();
        await _processChunk(bytes, closeSentence: closeSentence);
      }
    }, onError: (error) {
      state = state.copyWith(status: PipelineStatus.error, lastError: error.toString());
    });
  }

  Future<void> stopListening() async {
    await _frameSub?.cancel();
    _frameSub = null;
    await _audio.stop();
    state = state.copyWith(status: PipelineStatus.idle);
  }

  Future<void> repeatLast10s() async {
    state = state.copyWith(warning: 'Repetição dos últimos 10s em roadmap (placeholder).');
  }

  Future<void> speakTranslationNow() async {
    final text = state.otherPanel.finalTranslation;
    if (text.isEmpty) return;
    state = state.copyWith(status: PipelineStatus.speaking);
    final bytes = await _api.tts(text: text, lang: state.config.myLang, voice: 'default');
    await _tts.enqueueBytes(bytes);
    state = state.copyWith(status: PipelineStatus.listening);
  }

  Future<void> _processChunk(Uint8List bytes, {required bool closeSentence}) async {
    state = state.copyWith(status: PipelineStatus.processing);
    final sw = Stopwatch()..start();

    try {
      final response = await _api.interpret(
        pcmChunk: bytes,
        srcLang: state.config.otherLang,
        tgtLang: state.config.myLang,
        noisyMode: state.config.noisyMode,
        closeSentence: closeSentence,
      );

      final panel = state.otherPanel.copyWith(
        partialOriginal: response.partialTranscript,
        partialTranslation: response.partialTranslation,
        finalOriginal: response.isFinal && response.finalSentence != null
            ? '${state.otherPanel.finalOriginal} ${response.finalSentence}'.trim()
            : state.otherPanel.finalOriginal,
        finalTranslation: response.isFinal
            ? '${state.otherPanel.finalTranslation} ${response.partialTranslation}'.trim()
            : state.otherPanel.finalTranslation,
      );

      state = state.copyWith(status: PipelineStatus.listening, otherPanel: panel);

      if (state.config.autoSpeak && response.isFinal && response.ttsAudioBase64 != null) {
        state = state.copyWith(status: PipelineStatus.speaking);
        await _tts.enqueueBase64(response.ttsAudioBase64!);
        state = state.copyWith(status: PipelineStatus.listening);
      }

      sw.stop();
      // ignore: avoid_print
      print('chunk processed in ${sw.elapsedMilliseconds}ms');
    } catch (e) {
      state = state.copyWith(status: PipelineStatus.error, lastError: e.toString());
    }
  }

  bool _isSpeech(double amplitude, bool noisyMode) {
    final threshold = noisyMode ? 0.22 : 0.14;
    return amplitude > threshold;
  }

  bool _shouldFlushChunk(DateTime ts, bool isSpeech) {
    if (_chunkBuffer.length > 16000 * 2) return true;
    if (!isSpeech && _lastVoiceAt != null && ts.difference(_lastVoiceAt!).inMilliseconds > 500) {
      return true;
    }
    return false;
  }

  bool _shouldCloseSentence(DateTime ts) {
    if (_lastVoiceAt == null) return false;
    return ts.difference(_lastVoiceAt!).inMilliseconds > 650;
  }

  String _warningForAmplitude(double amp) {
    if (amp < 0.06) return 'Áudio baixo';
    if (amp > 0.95) return 'Possível clipping detectado';
    if (state.config.noisyMode && amp > 0.5) return 'Ambiente ruidoso';
    return '';
  }

  @override
  void dispose() {
    _frameSub?.cancel();
    _audio.dispose();
    _tts.dispose();
    super.dispose();
  }
}
