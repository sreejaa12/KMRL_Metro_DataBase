import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

class AiService {
  static Future<String> summarizeText(String text) async {
    final apiKey = const String.fromEnvironment('api_key', defaultValue: '');
    final modelName = const String.fromEnvironment(
      'GEMINI_MODEL',
      defaultValue: 'gemini-1.5-flash',
    );

    if (apiKey.isEmpty) {
      debugPrint(
        'AiService: api_key not provided via --dart-define; using local summarizer.',
      );
      if (kIsWeb) {
        debugPrint(
          'AiService: running on Web; direct API calls may be blocked by CORS.',
        );
      }
      return _extractiveSummary(text);
    }

    try {
      final model = GenerativeModel(model: modelName, apiKey: apiKey);

      final prompt = '''
Please provide a concise summary of the following document. 
Return exactly 4 to 5 short lines, each on its own line. 
Keep language neutral and factual.

Document:
${text.length > 20000 ? text.substring(0, 20000) : text}
''';

      debugPrint(
        'AiService: sending request to Gemini model=$modelName; prompt length=${prompt.length}',
      );
      if (kIsWeb) {
        debugPrint(
          'AiService: running on web; if request fails, CORS is likely the cause.',
        );
      }

      final response = await model.generateContent([Content.text(prompt)]);

      final output = response.text?.trim();
      if (output == null || output.isEmpty) {
        debugPrint(
          'AiService: empty response.text; falling back to local summarizer',
        );
        return _extractiveSummary(text);
      }

      final lines =
          output.split('\n').where((l) => l.trim().isNotEmpty).toList();
      return lines.take(5).join('\n');
    } catch (e, st) {
      debugPrint('AiService: error during API call: $e\n$st');
      return _extractiveSummary(text);
    }
  }

  static String _extractiveSummary(String text, {int lines = 4}) {
    if (text.trim().isEmpty) return 'No text available to summarize.';

    final sentences =
        text
            .split(RegExp(r'(?<=[.!?])\s+'))
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList();

    if (sentences.length <= lines) return sentences.join('\n');

    final words =
        text
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
            .split(RegExp(r'\s+'))
            .where((w) => w.length > 2)
            .toList();

    final freq = <String, int>{};
    for (var w in words) {
      freq[w] = (freq[w] ?? 0) + 1;
    }

    final scores = <int, double>{};
    for (var i = 0; i < sentences.length; i++) {
      final sWords =
          sentences[i]
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
              .split(RegExp(r'\s+'))
              .where((w) => w.isNotEmpty)
              .toList();

      if (sWords.isEmpty) {
        scores[i] = 0;
        continue;
      }

      double score = 0;
      for (var w in sWords) {
        score += (freq[w] ?? 0);
      }
      scores[i] = score / sWords.length;
    }

    final top =
        scores.keys.toList()..sort((a, b) => scores[b]!.compareTo(scores[a]!));

    final selected = top.take(lines).toList()..sort();
    return selected.map((i) => sentences[i]).join('\n');
  }
}
