import 'dart:convert';

class RedFlag {
  final String text;
  final String reason;
  final String severity;
  final String type;

  const RedFlag({
    required this.text,
    required this.reason,
    required this.severity,
    required this.type,
  });

  factory RedFlag.fromJson(Map<String, dynamic> json) {
    return RedFlag(
      text: json['text'] as String? ?? '',
      reason: json['reason'] as String? ?? '',
      severity: json['severity'] as String? ?? 'low',
      type: json['type'] as String? ?? 'ambiguity',
    );
  }

  Map<String, dynamic> toJson() => {
        'text': text,
        'reason': reason,
        'severity': severity,
        'type': type,
      };
}

class AnalysisResult {
  final String summary;
  final String riskLevel;
  final int manipulationScore;
  final List<RedFlag> flags;
  final List<String> keyPoints;
  final List<String> hiddenMeanings;
  final String toneAnalysis;
  final String suggestedResponse;
  final String inputText;
  final DateTime timestamp;

  const AnalysisResult({
    required this.summary,
    required this.riskLevel,
    required this.manipulationScore,
    required this.flags,
    required this.keyPoints,
    required this.hiddenMeanings,
    required this.toneAnalysis,
    required this.suggestedResponse,
    required this.inputText,
    required this.timestamp,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json,
      {String inputText = '', DateTime? timestamp}) {
    return AnalysisResult(
      summary: json['summary'] as String? ?? '',
      riskLevel: json['riskLevel'] as String? ?? 'safe',
      manipulationScore: (json['manipulationScore'] as num?)?.toInt() ?? 0,
      flags: (json['flags'] as List<dynamic>?)
              ?.map((f) => RedFlag.fromJson(f as Map<String, dynamic>))
              .toList() ??
          [],
      keyPoints: (json['keyPoints'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      hiddenMeanings: (json['hiddenMeanings'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      toneAnalysis: json['toneAnalysis'] as String? ?? '',
      suggestedResponse: json['suggestedResponse'] as String? ?? '',
      inputText: json['inputText'] as String? ?? inputText,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : (timestamp ?? DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() => {
        'summary': summary,
        'riskLevel': riskLevel,
        'manipulationScore': manipulationScore,
        'flags': flags.map((f) => f.toJson()).toList(),
        'keyPoints': keyPoints,
        'hiddenMeanings': hiddenMeanings,
        'toneAnalysis': toneAnalysis,
        'suggestedResponse': suggestedResponse,
        'inputText': inputText,
        'timestamp': timestamp.toIso8601String(),
      };

  String toShareText() {
    final buffer = StringBuffer();
    buffer.writeln('Contextify Analysis');
    buffer.writeln('==============================');
    buffer.writeln();
    buffer.writeln('Risk Level: ${riskLevel.toUpperCase()}');
    buffer.writeln('Manipulation Score: $manipulationScore/100');
    buffer.writeln();
    buffer.writeln('Summary:');
    buffer.writeln(summary);
    buffer.writeln();
    if (keyPoints.isNotEmpty) {
      buffer.writeln('Key Points:');
      for (final point in keyPoints) {
        buffer.writeln('  - $point');
      }
      buffer.writeln();
    }
    if (flags.isNotEmpty) {
      buffer.writeln('Red Flags:');
      for (final flag in flags) {
        buffer.writeln('  [${flag.severity.toUpperCase()}] ${flag.reason}');
      }
      buffer.writeln();
    }
    if (hiddenMeanings.isNotEmpty) {
      buffer.writeln('Hidden Meanings:');
      for (final meaning in hiddenMeanings) {
        buffer.writeln('  - $meaning');
      }
      buffer.writeln();
    }
    buffer.writeln('Tone: $toneAnalysis');
    buffer.writeln();
    buffer.writeln('Suggested Response:');
    buffer.writeln(suggestedResponse);
    buffer.writeln();
    buffer.writeln('Analyzed by Contextify - AI Text Decoder');
    return buffer.toString();
  }

  String toJsonString() => jsonEncode(toJson());

  static AnalysisResult fromJsonString(String jsonString) {
    return AnalysisResult.fromJson(
        jsonDecode(jsonString) as Map<String, dynamic>);
  }
}
