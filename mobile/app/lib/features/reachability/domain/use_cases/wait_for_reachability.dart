import 'package:app/di/di.dart';

import '../repositories/reachability_repository.dart';

@injectable
class WaitForReachabilityUseCase {
  final ReachabilityRepository _repository;

  const WaitForReachabilityUseCase(this._repository);

  Future<void> call() => _repository.ready;
}
