import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week12_ai_notes/core/failures.dart';
import 'package:week12_ai_notes/features/assistant/data/repositories/gemini_assistant_repository.dart';

import 'helpers/fakes.dart';

/// Adapter Dio palsu yang merekam request dan mengembalikan respons statis.
class _CapturingAdapter implements HttpClientAdapter {
  _CapturingAdapter(this.payload, {this.statusCode = 200});

  final String payload;
  final int statusCode;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      payload,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  const replyJson =
      '{"candidates":[{"content":{"parts":[{"text":"Halo, jadwal 08.00."}]}}]}';

  GeminiAssistantRepository repositoryWith({
    String? apiKey,
    _CapturingAdapter? adapter,
  }) {
    final dio = Dio();
    if (adapter != null) dio.httpClientAdapter = adapter;
    return GeminiAssistantRepository(
      prefs: FakePrefsRepository(apiKey: apiKey),
      dio: dio,
    );
  }

  test(
    'tanpa API key mengembalikan ValidationFailure tanpa memanggil API',
    () async {
      final adapter = _CapturingAdapter(replyJson);
      final repo = repositoryWith(apiKey: null, adapter: adapter);

      final result = await repo.ask('Halo');
      expect(result.failure, isA<ValidationFailure>());
      expect(result.reply, isEmpty);
      expect(adapter.lastRequest, isNull);
    },
  );

  test(
    'sukses mengirim system prompt dan pertanyaan lalu membaca balasan',
    () async {
      final adapter = _CapturingAdapter(replyJson);
      final repo = repositoryWith(apiKey: 'kunci-uji', adapter: adapter);

      final result = await repo.ask('Jadwal Senin?');
      expect(result.failure, isNull);
      expect(result.reply, 'Halo, jadwal 08.00.');

      final request = adapter.lastRequest!;
      expect(request.queryParameters['key'], 'kunci-uji');
      final body = request.data as Map<String, dynamic>;
      final systemText =
          (body['systemInstruction']['parts'] as List).first['text'];
      expect(systemText, GeminiAssistantRepository.systemPrompt);
      final userText = (body['contents'] as List).first['parts'][0]['text'];
      expect(userText, 'Jadwal Senin?');
    },
  );

  test('HTTP 401 diterjemahkan jadi pesan API key tidak valid', () async {
    final repo = repositoryWith(
      apiKey: 'kunci-salah',
      adapter: _CapturingAdapter('{"error":{"code":401}}', statusCode: 401),
    );

    final result = await repo.ask('Halo');
    expect(result.failure, isA<NetworkFailure>());
    expect(result.failure!.message, contains('API key tidak valid'));
  });

  test('HTTP 500 diterjemahkan jadi pesan layanan tidak tersedia', () async {
    final repo = repositoryWith(
      apiKey: 'kunci-uji',
      adapter: _CapturingAdapter('{"error":{"code":500}}', statusCode: 500),
    );

    final result = await repo.ask('Halo');
    expect(result.failure, isA<NetworkFailure>());
    expect(result.failure!.message, contains('tidak tersedia'));
  });
}
