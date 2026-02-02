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
        String buffer = '';
        await for (var chunk in streamedResponse.stream.transform(utf8.decoder)) {
          buffer += chunk;

          // Process complete SSE events (separated by double newlines)
          while (buffer.contains('\n\n')) {
            final eventEndIndex = buffer.indexOf('\n\n');
            final event = buffer.substring(0, eventEndIndex);
            buffer = buffer.substring(eventEndIndex + 2);

            // Parse the event
            final lines = event.split('\n');
            String? eventType;
            String? data;

            for (var line in lines) {
              if (line.startsWith('event: ')) {
                eventType = line.substring(7).trim();
              } else if (line.startsWith('data: ')) {
                data = line.substring(6).trim();
              }
            }

            // Skip metadata events, process only data events
            if (data != null && data.isNotEmpty && data != '[DONE]') {
              try {
                // Parse JSON data
                final jsonData = jsonDecode(data);
                if (jsonData is Map) {
                  // Extract delta from {"delta": "..."}
                  if (jsonData.containsKey('delta')) {
                    final delta = jsonData['delta'] as String;
                    if (delta.isNotEmpty) {
                      yield delta;
                    }
                  } else if (jsonData.containsKey('content')) {
                    yield jsonData['content'] as String;
                  } else if (jsonData.containsKey('text')) {
                    yield jsonData['text'] as String;
                  }
                }
              } catch (e) {
                // If not JSON, yield raw data
                if (eventType != 'metadata') {
                  yield data;
                }
              }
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
