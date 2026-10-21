import 'package:core/core.dart';

class ValidatePasswordUseCase {
  const ValidatePasswordUseCase();

  InputValidation call(String password, {required bool forSignUp}) {
    if (password.isEmpty) {
      return const InputValidation.empty();
    }
    if (forSignUp) {
      if (password.replaceFirst(RegExp(r'[^A-Z0-9a-z_.]'), '').length != password.length) {
        return InputValidation.invalid(
          AppError(
            'Password may contain only letters, numbers, underscores, and periods. No spaces or special characters are allowed.',
          ),
        );
      }
      if (password.length < 6) {
        return InputValidation.invalid(AppError('Password must be at least 6 characters long'));
      }
    }
    return const InputValidation.valid();
  }
}
