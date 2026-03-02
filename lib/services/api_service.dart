import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../models/app_models.dart';

class ApiService {
  ApiService({required String baseUrl}) : _dio = Dio(BaseOptions(baseUrl: baseUrl));

  final Dio _dio;

  Future<InterpretResponse> interpret({
    required Uint8List pcmChunk,
    required String srcLang,
    required String tgtLang,
    required bool noisyMode,
    required bool closeSentence,
  }) async {
    final form = FormData.fromMap({
      'audio': MultipartFile.fromBytes(pcmChunk, filename: 'chunk.pcm'),
      'srcLang': srcLang,
      'tgtLang': tgtLang,
      'noisyMode': noisyMode.toString(),
      'closeSentence': closeSentence.toString(),
    });

    final response = await _dio.post<Map<String, dynamic>>('/interpret', data: form);
    return InterpretResponse.fromJson(response.data ?? const {});
  }

  Future<Uint8List> tts({
    required String text,
    required String lang,
    required String voice,
  }) async {
    final response = await _dio.post<List<int>>(
      '/tts',
      data: {'text': text, 'lang': lang, 'voice': voice},
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data ?? <int>[]);
  }
}
