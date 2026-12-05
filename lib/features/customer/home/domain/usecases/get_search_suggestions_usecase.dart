import 'package:naiyo/core/usecases/usecase.dart';
import 'package:naiyo/core/utils/result.dart';
import 'package:naiyo/features/customer/home/domain/repositories/customer_home_repository.dart';

class GetSearchSuggestionsUseCase implements UseCase<List<String>, String> {
  const GetSearchSuggestionsUseCase(this._repository);

  final CustomerHomeRepository _repository;

  @override
  Future<Result<List<String>>> call(String query) {
    return _repository.getSearchSuggestions(query);
  }
}
