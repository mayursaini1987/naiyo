import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/home/domain/entities/home_feed.dart';
import 'package:naiyo/features/customer/home/domain/repositories/customer_home_repository.dart';

final class GetHomeFeedParams {
  const GetHomeFeedParams({this.location});

  final String? location;
}

class GetHomeFeedUseCase implements UseCase<HomeFeed, GetHomeFeedParams> {
  const GetHomeFeedUseCase(this._repository);

  final CustomerHomeRepository _repository;

  @override
  Future<Result<HomeFeed>> call(GetHomeFeedParams params) {
    return _repository.getHomeFeed(location: params.location);
  }
}
