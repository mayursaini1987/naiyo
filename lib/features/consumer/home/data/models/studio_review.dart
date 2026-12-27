import 'package:naiyo/core/network/json_parsers.dart';

/// Customer review shown on the studio detail screen.
class StudioReview {
  const StudioReview({
    required this.id,
    required this.author,
    required this.rating,
    required this.comment,
    required this.dateLabel,
    this.createdAt,
  });

  final String id;
  final String author;
  final int rating;
  final String comment;
  final String dateLabel;
  final DateTime? createdAt;

  factory StudioReview.fromJson(Map<String, dynamic> json) {
    final rawCreatedAt = parseJsonFirstNonEmptyString([
      json['createdAt'],
      json['created_at'],
      json['createdOn'],
      json['created_on'],
      json['date'],
    ]);
    final createdAt = rawCreatedAt != null
        ? DateTime.tryParse(rawCreatedAt)
        : null;
    final rawDateLabel = parseJsonFirstNonEmptyString([
      json['dateLabel'],
      json['date_label'],
      json['relativeTime'],
      json['relative_time'],
    ]);

    return StudioReview(
      id: parseJsonString(
        json['id'] ??
            json['reviewId'] ??
            json['review_id'] ??
            json['feedbackId'] ??
            json['feedback_id'],
      ),
      author: parseJsonString(
        parseJsonFirstNonEmptyString([
              json['author'],
              json['authorName'],
              json['author_name'],
              json['customerName'],
              json['customer_name'],
              json['userName'],
              json['user_name'],
              json['name'],
            ]) ??
            '',
        'Verified Client',
      ),
      rating: parseJsonInt(json['rating'] ?? json['stars']),
      comment:
          parseJsonFirstNonEmptyString([
            json['comment'],
            json['review'],
            json['text'],
            json['feedback'],
          ]) ??
          '',
      dateLabel: rawDateLabel ?? _formatRelativeDate(createdAt),
      createdAt: createdAt,
    );
  }

  static String _formatRelativeDate(DateTime? createdAt) {
    if (createdAt == null) return '';
    final now = DateTime.now();
    final local = createdAt.toLocal();
    final diff = now.difference(local);
    if (diff.isNegative || diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) {
      final minutes = diff.inMinutes;
      return '$minutes ${minutes == 1 ? 'min' : 'mins'} ago';
    }
    if (diff.inHours < 24) {
      final hours = diff.inHours;
      return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
    }
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    if (diff.inDays < 14) return 'Last week';
    if (diff.inDays < 30) {
      final weeks = diff.inDays ~/ 7;
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final month = months[local.month - 1];
    return '${local.day} $month ${local.year}';
  }
}
