enum SpeakerSide { me, other }

enum PipelineStatus { idle, listening, processing, speaking, error }

class SetupConfig {
  const SetupConfig({
    required this.myLang,
    required this.otherLang,
    required this.autoSpeak,
    required this.noisyMode,
  });

  final String myLang;
  final String otherLang;
  final bool autoSpeak;
  final bool noisyMode;

  SetupConfig copyWith({
    String? myLang,
    String? otherLang,
    bool? autoSpeak,
    bool? noisyMode,
  }) {
    return SetupConfig(
      myLang: myLang ?? this.myLang,
      otherLang: otherLang ?? this.otherLang,
      autoSpeak: autoSpeak ?? this.autoSpeak,
      noisyMode: noisyMode ?? this.noisyMode,
    );
  }
}

class ConversationPanelData {
  const ConversationPanelData({
    this.partialOriginal = '',
    this.finalOriginal = '',
    this.partialTranslation = '',
    this.finalTranslation = '',
  });

  final String partialOriginal;
  final String finalOriginal;
  final String partialTranslation;
  final String finalTranslation;

  ConversationPanelData copyWith({
    String? partialOriginal,
    String? finalOriginal,
    String? partialTranslation,
    String? finalTranslation,
  }) {
    return ConversationPanelData(
      partialOriginal: partialOriginal ?? this.partialOriginal,
      finalOriginal: finalOriginal ?? this.finalOriginal,
      partialTranslation: partialTranslation ?? this.partialTranslation,
      finalTranslation: finalTranslation ?? this.finalTranslation,
    );
  }
}

class ConversationState {
  const ConversationState({
    required this.config,
    this.status = PipelineStatus.idle,
    this.mePanel = const ConversationPanelData(),
    this.otherPanel = const ConversationPanelData(),
    this.micLevel = 0,
    this.warning = '',
    this.lastError = '',
  });

  final SetupConfig config;
  final PipelineStatus status;
  final ConversationPanelData mePanel;
  final ConversationPanelData otherPanel;
  final double micLevel;
  final String warning;
  final String lastError;

  ConversationState copyWith({
    SetupConfig? config,
    PipelineStatus? status,
    ConversationPanelData? mePanel,
    ConversationPanelData? otherPanel,
    double? micLevel,
    String? warning,
    String? lastError,
  }) {
    return ConversationState(
      config: config ?? this.config,
      status: status ?? this.status,
      mePanel: mePanel ?? this.mePanel,
      otherPanel: otherPanel ?? this.otherPanel,
      micLevel: micLevel ?? this.micLevel,
      warning: warning ?? this.warning,
      lastError: lastError ?? this.lastError,
    );
  }
}

class InterpretResponse {
  const InterpretResponse({
    required this.partialTranscript,
    required this.partialTranslation,
    required this.isFinal,
    this.finalSentence,
    this.ttsAudioBase64,
  });

  final String partialTranscript;
  final String partialTranslation;
  final bool isFinal;
  final String? finalSentence;
  final String? ttsAudioBase64;

  factory InterpretResponse.fromJson(Map<String, dynamic> json) {
    return InterpretResponse(
      partialTranscript: json['partialTranscript'] as String? ?? '',
      partialTranslation: json['partialTranslation'] as String? ?? '',
      isFinal: json['isFinal'] as bool? ?? false,
      finalSentence: json['finalSentence'] as String?,
      ttsAudioBase64: json['ttsAudio'] as String?,
    );
  }
}
