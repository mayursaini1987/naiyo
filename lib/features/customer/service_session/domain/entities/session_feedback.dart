/// Domain entity returned after submitting post-session star rating & review.
class SessionFeedback {
  const SessionFeedback({
    required this.bookingId,
    required this.rating,
    required this.coinsEarned,
    this.comment,
  });

  final String bookingId;
  final int rating;
  final int coinsEarned;
  final String? comment;
}
