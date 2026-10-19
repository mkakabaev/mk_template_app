import 'package:equatable/equatable.dart';

import 'error.dart';

sealed class InputValidation extends Equatable {
  const InputValidation();
  const factory InputValidation.empty() = InputValidationEmpty;
  const factory InputValidation.valid() = InputValidationValid;
  const factory InputValidation.invalid(AppError error) = InputValidationInvalid;

  bool get isValid => false;
  bool get isEmpty => false;

  @override
  List<Object?> get props => const [];
}

class InputValidationEmpty extends InputValidation {
  const InputValidationEmpty();

  @override
  bool get isEmpty => true;
}

class InputValidationValid extends InputValidation {
  const InputValidationValid();

  @override
  bool get isValid => true;
}

class InputValidationInvalid extends InputValidation {
  final AppError error;
  const InputValidationInvalid(this.error);

  @override
  List<Object?> get props => [error];
}
