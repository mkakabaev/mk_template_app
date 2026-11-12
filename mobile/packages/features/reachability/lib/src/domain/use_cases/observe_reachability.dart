import 'package:injectable/injectable.dart';

import 'package:core/core.dart';

import '../entities/reachability.dart';
import '../repositories/reachability_repository.dart';

@injectable
class const ObserveReachabilityUseCase(final ReachabilityRepository _repository) {
  ValueStream<Reachability> call() => _repository.observe();
}
