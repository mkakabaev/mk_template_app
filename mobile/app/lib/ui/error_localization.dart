import 'package:app/l10n/l10n.dart';
import 'package:core/core.dart';

extension ErrorLocalization on AppError {
  String text({required bool isOffline, required AppLocalizations l10n}) {
    if (isOffline) {
      return l10n.noInternet;
    }
    return message;
  }
}
