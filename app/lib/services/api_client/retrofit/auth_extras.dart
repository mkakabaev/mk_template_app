import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

/// How a [RestClient] endpoint authorizes itself.
enum AuthMode { none, bearer }

///
/// Per-endpoint authorization config for [RestClient] methods.
///
/// Retrofit copies the field values of a [TypedExtras] subclass into `RequestOptions.extra`
/// (keyed by field name), where [ApiClient]'s interceptor reads them back via [AuthExtras].
/// Unlike a raw `@Extra({'auth': true})` map, this is an ordinary Dart class, so the analyzer
/// checks the annotation name, the parameter names and the value types at compile time.
///
/// Endpoints without `@Auth()` stay public — no header is attached.
///
class Auth extends TypedExtras {
  const Auth({this.mode = AuthMode.bearer, this.refreshOnExpiry = true});

  final AuthMode mode;

  /// Whether a `TOKEN_EXPIRED` response should trigger a token refresh and one retry.
  final bool refreshOnExpiry;
}

///
/// Reads back what [Auth] wrote. The keys are [Auth]'s field names and the enum arrives as the
/// constant's name rather than the enum value, which is why this lives right next to [Auth] —
/// it is the only place the two representations have to agree.
///
extension AuthExtras on RequestOptions {
  AuthMode get authMode => extra['mode'] == AuthMode.bearer.name ? AuthMode.bearer : AuthMode.none;

  bool get refreshOnExpiry => extra['refreshOnExpiry'] == true;
}
