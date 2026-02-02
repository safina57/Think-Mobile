import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:think/config/constant.dart';
import 'package:think/config/hive_store.dart';
import 'package:think/model/user_model.dart';
import 'package:hive_flutter/adapters.dart';

class ArticleAnswerService {
  static final ArticleAnswerService instance = ArticleAnswerService._internal();
  ArticleAnswerService._internal();

  StreamController<String>? _streamController;
  http.Client? _client;

  /// Send a question about an article and receive streaming response
  /// messages should be in format: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "..."}]
  Stream<String> askQuestion({
    required String slug,
    required List<Map<String, String>> messages,
  }) async* {
    _streamController = StreamController<String>();
    _client = http.Client();

    try {
      // Get authentication token
      Box<UserAccessData>? userData = await hiveStore.isExistUserAccessData();
      String token = '';
      if (userData != null && userData.values.isNotEmpty) {
        token = userData.values.first.token ?? '';
      }

      final url = Uri.parse('${ApiConstant.ARTICLE_ANSWER}$slug/answer');
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'text/event-stream',
        'Authorization': 'Token $token',
      };
      final body = jsonEncode({
        'messages': messages,
      });

      // Make streaming request
      final request = http.Request('POST', url);
      request.headers.addAll(headers);
      request.body = body;

      final streamedResponse = await _client!.send(request);

      if (streamedResponse.statusCode == 200) {
        // Process SSE stream
        await for (var chunk in streamedResponse.stream.transform(utf8.decoder)) {
          // Parse SSE format
          final lines = chunk.split('\n');
          for (var line in lines) {
            if (line.startsWith('data: ')) {
              final data = line.substring(6).trim();
              if (data.isNotEmpty && data != '[DONE]') {
                try {
                  // Try to parse as JSON in case the API sends structured data
                  final jsonData = jsonDecode(data);
                  if (jsonData is Map && jsonData.containsKey('content')) {
                    yield jsonData['content'] as String;
                  } else if (jsonData is Map && jsonData.containsKey('text')) {
                    yield jsonData['text'] as String;
                  } else {
                    yield data;
                  }
                } catch (e) {
                  // If not JSON, yield the raw data
                  yield data;
                }
              }
            } else if (line.trim().isNotEmpty && !line.startsWith(':')) {
              // Handle non-SSE formatted responses (plain text chunks)
              yield line.trim();
            }
          }
        }
      } else {
        final errorBody = await streamedResponse.stream.bytesToString();
        throw Exception('Failed to get answer: ${streamedResponse.statusCode} - $errorBody');
      }
    } catch (e) {
      yield* Stream.error(e);
    } finally {
      await _streamController?.close();
      _streamController = null;
      _client?.close();
      _client = null;
    }
  }

  /// Stop the current streaming request
  void stopStreaming() {
    _streamController?.close();
    _streamController = null;
    _client?.close();
    _client = null;
  }
}
