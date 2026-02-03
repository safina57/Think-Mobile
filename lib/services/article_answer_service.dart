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

            // Skip metadata events and [DONE] marker, process only data events
            if (data != null && data.isNotEmpty && data != '[DONE]') {
              try {
                // Parse JSON data
                final jsonData = jsonDecode(data);
                if (jsonData is Map) {
                  // Extract delta from {"delta": "..."}
                  if (jsonData.containsKey('delta')) {
                    final delta = jsonData['delta'];
                    if (delta != null && delta.toString().isNotEmpty) {
                      yield delta.toString();
                    }
                  } else if (jsonData.containsKey('content')) {
                    final content = jsonData['content'];
                    if (content != null && content.toString().isNotEmpty) {
                      yield content.toString();
                    }
                  } else if (jsonData.containsKey('text')) {
                    final text = jsonData['text'];
                    if (text != null && text.toString().isNotEmpty) {
                      yield text.toString();
                    }
                  } else if (jsonData.containsKey('done') && jsonData['done'] == true) {
                    // Handle {"done": true} format
                    return;
                  }
                }
              } catch (e) {
                print('[ArticleAnswerService] JSON parse error: $e, data: $data');
                // If not JSON, yield raw data (unless it's metadata)
                if (eventType != 'metadata' && data != 'done' && data != '[DONE]') {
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
