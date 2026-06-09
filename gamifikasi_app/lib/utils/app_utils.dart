import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppUtils {
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showAlertDialog(
    BuildContext context,
    String title,
    String message, {
    VoidCallback? onConfirm,
    String confirmText = 'OK',
    String? cancelText,
    VoidCallback? onCancel,
  }) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          if (cancelText != null)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                onCancel?.call();
              },
              child: Text(cancelText),
            ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm?.call();
            },
            child: Text(confirmText),
          ),
        ],
      ),
    );
  }

  static String formatDate(DateTime date) {
    try {
      return DateFormat('dd MMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return DateFormat('dd MMM yyyy').format(date);
    }
  }

  static String formatDateTime(DateTime dateTime) {
    try {
      return DateFormat('dd MMM yyyy HH:mm', 'id_ID').format(dateTime);
    } catch (e) {
      return DateFormat('dd MMM yyyy HH:mm').format(dateTime);
    }
  }

  static String formatTime(DateTime dateTime) {
    try {
      return DateFormat('HH:mm', 'id_ID').format(dateTime);
    } catch (e) {
      return DateFormat('HH:mm').format(dateTime);
    }
  }

  static String formatPoints(int points) {
    if (points >= 1000000) {
      return '${(points / 1000000).toStringAsFixed(1)}M';
    } else if (points >= 1000) {
      return '${(points / 1000).toStringAsFixed(1)}K';
    }
    return points.toString();
  }

  static String formatAccuracy(double accuracy) {
    return '${(accuracy * 100).toStringAsFixed(1)}%';
  }

  static Color getScoreColor(double score) {
    if (score >= 0.8) return Colors.green;
    if (score >= 0.6) return Colors.orange;
    return Colors.red;
  }

  static String getDifficultyLabel(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return 'Mudah';
      case 'medium':
        return 'Sedang';
      case 'hard':
        return 'Sulit';
      case 'expert':
        return 'Expert';
      default:
        return 'Unknown';
    }
  }

  static Color getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'hard':
        return Colors.red;
      case 'expert':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
