import 'dart:convert';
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

      debugPrint('AiService: raw response object: $response');
      debugPrint('AiService: response text: ${response.text}');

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
      debugPrint('AiService: Gemini API call failed: $e');
      debugPrint(st.toString());
      return _extractiveSummary(text);
    }
  }

  /// Ask the model to produce both a concise summary and a single designation
  /// (one of the provided roles). Returns a map with keys 'summary' and
  /// 'designation'. Falls back to local summary and 'Pending' designation on
  /// failure.
  static Future<Map<String, String>> summarizeAndDesignate(
    String text, {
    List<String>? roles,
  }) async {
    final apiKey = const String.fromEnvironment('api_key', defaultValue: '');
    final modelName = const String.fromEnvironment(
      'GEMINI_MODEL',
      defaultValue: 'gemini-1.5-flash',
    );

    roles ??= [
      'Operations Manager',
      'Chief Engineer',
      'Rolling Stock Engineer',
      'Signal Engineer',
      'Procurement Officer',
      'Finance Manager',
      'HR Manager',
      'Head of Legal',
      'Safety Officer',
      'Managing Director (MD)',
    ];

    if (apiKey.isEmpty) {
      debugPrint(
        'AiService: api_key not provided; returning local summary and Pending designation',
      );
      return {'summary': _extractiveSummary(text), 'designation': 'Pending'};
    }

    final allowed = roles.map((r) => r).join(', ');

    final prompt =
        '''You are an assistant that summarizes documents and assigns a single responsible designation from a fixed list.
Please output a JSON object with exactly two keys: "summary" and "designation".
- "summary": a concise factual summary of the document, 4 to 5 short lines, each on a separate line.
- "designation": exactly one item chosen from the following list (match spelling/casing exactly): $allowed

Return only the JSON object, and nothing else.

Example output:
{"summary":"Line1.\nLine2.\nLine3.\nLine4.","designation":"Operations Manager"}

Now summarize this document and choose the best designation for it. Document:\n${text.length > 20000 ? text.substring(0, 20000) : text}
''';

    try {
      final model = GenerativeModel(model: modelName, apiKey: apiKey);
      debugPrint(
        'AiService: requesting summary+designation (model=$modelName)',
      );
      final response = await model.generateContent([Content.text(prompt)]);
      final out = response.text?.trim() ?? '';
      debugPrint(
        'AiService: raw summarize+designate response: ${out.length} chars',
      );

      if (out.isEmpty) {
        return {'summary': _extractiveSummary(text), 'designation': 'Pending'};
      }

      // Try to locate a JSON object in the response
      String raw = out;
      final start = raw.indexOf('{');
      final end = raw.lastIndexOf('}');
      if (start != -1 && end != -1 && end > start) {
        raw = raw.substring(start, end + 1);
      }

      try {
        final Map<String, dynamic> j = jsonDecode(raw) as Map<String, dynamic>;
        final summary =
            (j['summary'] as String?)?.trim() ?? _extractiveSummary(text);
        String designation = (j['designation'] as String?)?.trim() ?? 'Pending';
        // Validate designation is in allowed list (case-insensitive match)
        final match = roles.firstWhere(
          (r) => r.toLowerCase() == designation.toLowerCase(),
          orElse: () => 'Pending',
        );
        if (match == 'Pending') {
          designation = 'Pending';
        } else {
          designation = match;
        }

        return {'summary': summary, 'designation': designation};
      } catch (e) {
        debugPrint('AiService: failed to parse JSON from model response: $e');
        return {'summary': _extractiveSummary(text), 'designation': 'Pending'};
      }
    } catch (e, st) {
      debugPrint('AiService: summarizeAndDesignate failed: $e');
      debugPrint(st.toString());
      return {'summary': _extractiveSummary(text), 'designation': 'Pending'};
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
