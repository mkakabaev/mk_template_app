import 'package:injectable/injectable.dart';

import '../repositories/reachability_repository.dart';

@injectable
class const WaitForReachabilityUseCase(final ReachabilityRepository _repository) {
  Future<void> call() => _repository.ready;
}
