import 'package:equatable/equatable.dart';

import 'error.dart';

sealed class const InputValidation() with Equatable {
  const factory empty() = InputValidationEmpty;
  const factory valid() = InputValidationValid;
  const factory invalid(AppError error) = InputValidationInvalid;

  bool get isValid => false;
  bool get isEmpty => false;

  @override
  List<Object?> get props => const [];
}

class const InputValidationEmpty() extends InputValidation {
  @override
  bool get isEmpty => true;
}

class const InputValidationValid() extends InputValidation {
  @override
  bool get isValid => true;
}

class const InputValidationInvalid(final AppError error) extends InputValidation {
  @override
  List<Object?> get props => [error];
}
