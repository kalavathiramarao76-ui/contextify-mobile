import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/analysis_result.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static const String _endpoint =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String _model = 'llama-3.3-70b-versatile';
  static const double _temperature = 0.3;
  static const int _maxTokens = 2048;

  static const String _systemPrompt = '''You are Contextify AI. Analyze the given text thoroughly and return ONLY valid JSON (no markdown, no code fences). The JSON must have this exact structure:
{
  "summary": "A clear, plain-English explanation of what this text actually says and means. Write as if explaining to a friend.",
  "riskLevel": "safe|caution|warning|danger",
  "manipulationScore": 0-100,
  "flags": [
    {
      "text": "exact quoted text from the input that is flagged",
      "reason": "why this is concerned",
      "severity": "low|medium|high|critical",
      "type": "manipulation|legal|financial|emotional|deception|pressure|ambiguity"
    }
  ],
  "keyPoints": ["array of the most important takeaways"],
  "hiddenMeanings": ["things the text implies but doesn't explicitly state"],
  "toneAnalysis": "Description of the overall tone",
  "suggestedResponse": "A suggested response or action the reader should take"
}
Rules:
- manipulationScore: 0 = completely transparent, 100 = highly manipulative
- riskLevel: safe (0-25), caution (26-50), warning (51-75), danger (76-100)
- Always find at least one key point
- If text is benign, say so clearly with a low score
- Be thorough but concise
- Focus on what matters to the reader''';

  static Future<AnalysisResult> analyzeText(
      String text, String apiKey) async {
    if (apiKey.isEmpty) {
      throw const ApiException(
          'API key is required. Please add your Groq API key in Settings.');
    }

    if (text.trim().isEmpty) {
      throw const ApiException('Please enter some text to analyze.');
    }

    final body = jsonEncode({
      'model': _model,
      'temperature': _temperature,
      'max_tokens': _maxTokens,
      'response_format': {'type': 'json_object'},
      'messages': [
        {'role': 'system', 'content': _systemPrompt},
        {'role': 'user', 'content': text},
      ],
    });

    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $apiKey',
            },
            body: body,
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode == 200) {
        final responseData =
            jsonDecode(response.body) as Map<String, dynamic>;
        final choices = responseData['choices'] as List<dynamic>;
        if (choices.isEmpty) {
          throw const ApiException('No response from AI model.');
        }
        final message =
            choices[0]['message'] as Map<String, dynamic>;
        final content = message['content'] as String;

        try {
          final analysisJson =
              jsonDecode(content) as Map<String, dynamic>;
          return AnalysisResult.fromJson(
            analysisJson,
            inputText: text,
            timestamp: DateTime.now(),
          );
        } catch (e) {
          throw ApiException(
              'Failed to parse AI response. Please try again. Error: $e');
        }
      } else if (response.statusCode == 401) {
        throw const ApiException(
            'Invalid API key. Please check your Groq API key in Settings.',
            statusCode: 401);
      } else if (response.statusCode == 429) {
        throw const ApiException(
            'Rate limit exceeded. Please wait a moment and try again.',
            statusCode: 429);
      } else if (response.statusCode == 503) {
        throw const ApiException(
            'Service temporarily unavailable. Please try again later.',
            statusCode: 503);
      } else {
        final errorBody = jsonDecode(response.body) as Map<String, dynamic>?;
        final errorMsg = errorBody?['error']?['message'] as String? ??
            'Unknown error occurred';
        throw ApiException('API Error (${ response.statusCode}): $errorMsg',
            statusCode: response.statusCode);
      }
    } on SocketException {
      throw const ApiException(
          'No internet connection. Please check your network and try again.');
    } on HttpException {
      throw const ApiException(
          'Network error occurred. Please try again.');
    } on FormatException {
      throw const ApiException(
          'Invalid response format. Please try again.');
    } catch (e) {
      if (e is ApiException) rethrow;
      if (e.toString().contains('TimeoutException')) {
        throw const ApiException(
            'Request timed out. Please try again.');
      }
      throw ApiException('Unexpected error: $e');
    }
  }
}
