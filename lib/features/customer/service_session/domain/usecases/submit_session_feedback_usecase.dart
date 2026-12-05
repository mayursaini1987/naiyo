import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/service_session/domain/entities/session_feedback.dart';
import 'package:naiyo/features/customer/service_session/domain/repositories/service_session_repository.dart';

final class SubmitSessionFeedbackParams {
  const SubmitSessionFeedbackParams({
    required this.bookingId,
    required this.rating,
    this.comment,
  });

  final String bookingId;
  final int rating;
  final String? comment;
}

class SubmitSessionFeedbackUseCase
    implements UseCase<SessionFeedback, SubmitSessionFeedbackParams> {
  const SubmitSessionFeedbackUseCase(this._repository);

  final ServiceSessionRepository _repository;

  @override
  Future<Result<SessionFeedback>> call(SubmitSessionFeedbackParams params) {
    return _repository.submitFeedback(
      bookingId: params.bookingId,
      rating: params.rating,
      comment: params.comment,
    );
  }
}
