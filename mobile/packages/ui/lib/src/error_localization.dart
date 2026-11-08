import 'package:core/core.dart';
import 'package:l10n/l10n.dart';

extension ErrorLocalization on AppError {
  /// User-facing text. Typed errors use localized copy; only [AppErrorType.other]
  /// falls back to the raw [message], which comes from the transport or the API.
  String text({required bool isOffline, required AppLocalizations l10n}) {
    if (isOffline) {
      return l10n.noInternet;
    }
    return switch (type) {
      .notFound => l10n.errorNotFound,
      .serverBusy => l10n.errorServerBusy,
      .network || .networkTimedOut => l10n.errorNetwork,
      .unauthenticated => l10n.errorUnauthenticated,
      .forbidden => l10n.errorForbidden,
      .badRequest => l10n.errorBadRequest,
      .internalServer => l10n.errorServer,
      .tokenExpired => l10n.errorTokenExpired,
      .invalidCredentials => l10n.errorInvalidCredentials,
      .other || .internalApp => message,
    };
  }
}
