import 'package:logger/logger.dart';
import '../config/constants.dart';

class AIAnalysisService {
  final Logger _logger = Logger();

  Future<double> analyzeAnswer({
    required String userAnswer,
    required String expectedAnswer,
  }) async {
    try {
      double score = 0.0;

      score += _calculateExactMatch(userAnswer, expectedAnswer);
      score += _calculateKeywordMatch(userAnswer, expectedAnswer);
      score += _calculateSimilarity(userAnswer, expectedAnswer);
      score += _calculateStructuralMatch(userAnswer, expectedAnswer);

      score = score / 4;

      score = score.clamp(0.0, 1.0);

      _logger.i('Answer analyzed. Score: $score');
      return score;
    } catch (e) {
      _logger.e('Error analyzing answer: $e');
      return 0.0;
    }
  }

  double _calculateExactMatch(String userAnswer, String expectedAnswer) {
    final userNormalized = _normalizeText(userAnswer);
    final expectedNormalized = _normalizeText(expectedAnswer);

    if (userNormalized == expectedNormalized) {
      return 1.0;
    }
    return 0.0;
  }

  double _calculateKeywordMatch(String userAnswer, String expectedAnswer) {
    final userKeywords = _extractKeywords(userAnswer);
    final expectedKeywords = _extractKeywords(expectedAnswer);

    if (expectedKeywords.isEmpty) {
      return 0.0;
    }

    if (userKeywords.isEmpty) {
      return 0.0;
    }

    int matchCount = 0;
    for (var keyword in expectedKeywords) {
      if (userKeywords.contains(keyword)) {
        matchCount++;
      }
    }

    return matchCount / expectedKeywords.length;
  }

  double _calculateSimilarity(String userAnswer, String expectedAnswer) {
    final userNormalized = _normalizeText(userAnswer);
    final expectedNormalized = _normalizeText(expectedAnswer);

    final similarity = _levenshteinDistance(userNormalized, expectedNormalized);
    final maxLength = [userNormalized.length, expectedNormalized.length].reduce((a, b) => a > b ? a : b);

    if (maxLength == 0) {
      return 1.0;
    }

    return 1.0 - (similarity / maxLength);
  }

  double _calculateStructuralMatch(String userAnswer, String expectedAnswer) {
    final userLines = userAnswer.split('\n').where((line) => line.trim().isNotEmpty).toList();
    final expectedLines = expectedAnswer.split('\n').where((line) => line.trim().isNotEmpty).toList();

    if (expectedLines.isEmpty) {
      return 0.5;
    }

    final lineMatchCount = _calculateLineMatches(userLines, expectedLines);
    return lineMatchCount / expectedLines.length;
  }

  int _calculateLineMatches(List<String> userLines, List<String> expectedLines) {
    int matches = 0;

    for (var expectedLine in expectedLines) {
      for (var userLine in userLines) {
        if (_normalizeText(userLine) == _normalizeText(expectedLine)) {
          matches++;
          break;
        }
      }
    }

    return matches;
  }

  int _levenshteinDistance(String s1, String s2) {
    final List<List<int>> dp = List.generate(
      s1.length + 1,
      (i) => List.generate(s2.length + 1, (j) => 0),
    );

    for (int i = 0; i <= s1.length; i++) {
      dp[i][0] = i;
    }

    for (int j = 0; j <= s2.length; j++) {
      dp[0][j] = j;
    }

    for (int i = 1; i <= s1.length; i++) {
      for (int j = 1; j <= s2.length; j++) {
        if (s1[i - 1] == s2[j - 1]) {
          dp[i][j] = dp[i - 1][j - 1];
        } else {
          dp[i][j] = 1 + [dp[i - 1][j], dp[i][j - 1], dp[i - 1][j - 1]].reduce((a, b) => a < b ? a : b);
        }
      }
    }

    return dp[s1.length][s2.length];
  }

  String _normalizeText(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .trim();
  }

  List<String> _extractKeywords(String text) {
    final words = text.split(RegExp(r'\s+'));
    const stopWords = {
      'the', 'a', 'an', 'and', 'or', 'but', 'in', 'on', 'at', 'to', 'for',
      'of', 'with', 'by', 'from', 'is', 'are', 'was', 'were', 'be', 'been',
      'being', 'have', 'has', 'had', 'do', 'does', 'did', 'will', 'would',
      'could', 'should', 'may', 'might', 'must', 'can', 'shall', 'this',
      'that', 'these', 'those', 'i', 'you', 'he', 'she', 'it', 'we', 'they'
    };

    return words
        .where((word) => word.isNotEmpty && !stopWords.contains(word.toLowerCase()))
        .toList();
  }

  int calculatePoints({
    required double aiScore,
    required int maxPoints,
  }) {
    final percentage = aiScore * 100;

    if (percentage > 80) {
      return maxPoints;
    } else if (percentage >= 10) {
      return ((aiScore * maxPoints) / 1.0).round();
    } else {
      return 0;
    }
  }

  String generateFeedback(double aiScore) {
    final percentage = (aiScore * 100).round();

    if (aiScore >= 0.95) {
      return 'Sempurna! 🌟 Jawaban Anda sangat akurat ($percentage%). Poin penuh diberikan!';
    } else if (aiScore >= 0.80) {
      return 'Baik! 👍 Jawaban Anda hampir sempurna ($percentage%). Poin penuh diberikan!';
    } else if (aiScore >= 0.70) {
      return 'Cukup Baik! 📊 Keakuratan jawaban Anda mencapai $percentage%. Poin sebagian diberikan berdasarkan akurasi.';
    } else if (aiScore >= 0.50) {
      return 'Cukup. 📝 Jawaban Anda $percentage% akurat. Ada beberapa bagian yang perlu diperbaiki. Poin sebagian diberikan.';
    } else if (aiScore >= 0.10) {
      return 'Kurang. ⚠️ Jawaban hanya $percentage% akurat. Perbaiki pemahaman konsep dasar. Poin minimal diberikan.';
    } else {
      return 'Kurang Memuaskan. ❌ Jawaban Anda ($percentage%) tidak memenuhi standar minimum (10%). Coba ulang dengan pemahaman lebih mendalam.';
    }
  }
}
