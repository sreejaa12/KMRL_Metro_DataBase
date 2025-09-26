import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

/// A service class for interacting with the Google Gemini AI for text summarization
/// and content analysis tasks. It includes robust error handling and fallbacks.
class AiService {
  // Centralized configuration for API key and model names.
  // This is a secure way to load secrets provided during the build process.
  static final String _apiKey =
      const String.fromEnvironment('api_key', defaultValue: '');
  static final String _summaryModel = const String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-2.0-flash', // Updated to a modern, capable model
  );
  static final String _designateModel = const String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-1.5-flash',
  );

  /// Generates a simple multi-line summary of the given text.
  static Future<String> summarizeText(String text) async {
    if (_apiKey.isEmpty) {
      debugPrint(
        'AiService: api_key not provided; using local summarizer.',
      );
      return _extractiveSummary(text);
    }

    try {
      final model = GenerativeModel(model: _summaryModel, apiKey: _apiKey);

      final prompt = '''
Please provide a concise summary of the following document. 
Return exactly 4 to 5 short lines, with each line being a distinct point.
Keep language neutral and factual.

Document:
${text.length > 20000 ? text.substring(0, 20000) : text}
''';

      debugPrint(
        'AiService: sending summary request to model=$_summaryModel; prompt length=${prompt.length}',
      );

      final response = await model.generateContent([Content.text(prompt)]);
      final output = response.text?.trim();

      if (output == null || output.isEmpty) {
        debugPrint(
          'AiService: empty response.text; falling back to local summarizer',
        );
        return _extractiveSummary(text);
      }

      // Process the response to ensure it's in the desired format
      final lines =
          output.split('\n').where((l) => l.trim().isNotEmpty).toList();
      return lines.take(5).join('\n');
    } catch (e, st) {
      debugPrint('AiService: Gemini API call for summary failed: $e');
      debugPrint(st.toString());
      return _extractiveSummary(text); // Fallback on any error
    }
  }

  /// Produces a summary and assigns a designation from a list of roles.
  /// Returns a map with 'summary' and 'designation'.
  /// Uses Gemini's dedicated JSON mode for reliable, structured output.
  static Future<Map<String, String>> summarizeAndDesignate(
    String text, {
    List<String>? roles,
  }) async {
    // Default roles if none are provided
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

    final fallbackResult = {
      'summary': _extractiveSummary(text),
      'designation': 'Pending'
    };

    if (_apiKey.isEmpty) {
      debugPrint(
        'AiService: api_key not provided; returning local summary and Pending designation',
      );
      return fallbackResult;
    }

    final allowedRoles = roles.map((r) => '"$r"').join(', ');

    final prompt = '''
You are an assistant that summarizes documents and assigns a single responsible designation from a fixed list.
Please output a JSON object with exactly two keys: "summary" and "designation".
- The "summary" value should be a concise factual summary of the document, as a single string with newline characters (\\n) for line breaks (4 to 5 lines).
- The "designation" value must be exactly one item chosen from this list: [$allowedRoles].

Return only the raw JSON object and nothing else.

Document:
${text.length > 20000 ? text.substring(0, 20000) : text}
''';

    try {
      // ** IMPROVEMENT: Use dedicated JSON mode for reliable structured output **
      final generationConfig = GenerationConfig(
        responseMimeType: 'application/json',
      );

      final model = GenerativeModel(
        model: _designateModel,
        apiKey: _apiKey,
        generationConfig: generationConfig, // Apply the JSON mode config
      );

      debugPrint(
        'AiService: requesting summary+designation (model=$_designateModel, JSON mode)',
      );
      final response = await model.generateContent([Content.text(prompt)]);
      final rawOutput = response.text?.trim() ?? '';
      debugPrint(
        'AiService: raw summarize+designate response: ${rawOutput.length} chars',
      );

      if (rawOutput.isEmpty) {
        return fallbackResult;
      }

      // Inner try-catch specifically for parsing, in case the model
      // fails to produce valid JSON despite the configuration.
      try {
        final Map<String, dynamic> parsedJson =
            jsonDecode(rawOutput) as Map<String, dynamic>;
        final summary =
            (parsedJson['summary'] as String?)?.trim() ?? _extractiveSummary(text);

        String designation =
            (parsedJson['designation'] as String?)?.trim() ?? 'Pending';

        // Validate that the returned designation is in the allowed list
        final match = roles.firstWhere(
          (r) => r.toLowerCase() == designation.toLowerCase(),
          orElse: () => 'Pending',
        );
        designation = (match == 'Pending') ? 'Pending' : match;

        return {'summary': summary, 'designation': designation};
      } catch (e) {
        debugPrint(
            'AiService: failed to parse JSON from model response: $e');
        debugPrint('AiService: Raw response was: $rawOutput');
        return fallbackResult;
      }
    } catch (e, st) {
      debugPrint('AiService: summarizeAndDesignate API call failed: $e');
      debugPrint(st.toString());
      return fallbackResult;
    }
  }

  /// A local, non-AI fallback summarizer that scores sentences based on
  /// word frequency to extract the most "important" ones.
  static String _extractiveSummary(String text, {int lines = 4}) {
    if (text.trim().isEmpty) return 'No text available to summarize.';

    // 1. Split text into sentences
    final sentences = text
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (sentences.length <= lines) return sentences.join('\n');

    // 2. Calculate frequency of each important word
    final words = text
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2) // Ignore short words
        .toList();

    final wordFrequencies = <String, int>{};
    for (var word in words) {
      wordFrequencies[word] = (wordFrequencies[word] ?? 0) + 1;
    }

    // 3. Score each sentence based on the words it contains
    final sentenceScores = <int, double>{};
    for (var i = 0; i < sentences.length; i++) {
      final sentenceWords = sentences[i]
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
          .split(RegExp(r'\s+'))
          .where((w) => w.isNotEmpty)
          .toList();

      if (sentenceWords.isEmpty) {
        sentenceScores[i] = 0;
        continue;
      }

      double score = 0;
      for (var word in sentenceWords) {
        score += (wordFrequencies[word] ?? 0);
      }
      sentenceScores[i] = score / sentenceWords.length; // Normalize by length
    }

    // 4. Get the indices of the top-scoring sentences
    final topSentenceIndices = sentenceScores.keys.toList()
      ..sort((a, b) => sentenceScores[b]!.compareTo(sentenceScores[a]!));

    // 5. Select the top N sentences and sort them by their original order
    final selectedIndices = topSentenceIndices.take(lines).toList()..sort();

    // 6. Join them to form the final summary
    return selectedIndices.map((i) => sentences[i]).join('\n');
  }
}