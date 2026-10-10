// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(credentialsHint)
final credentialsHintProvider = CredentialsHintProvider._();

final class CredentialsHintProvider
    extends
        $FunctionalProvider<
          AsyncValue<CredentialsHint>,
          CredentialsHint,
          FutureOr<CredentialsHint>
        >
    with $FutureModifier<CredentialsHint>, $FutureProvider<CredentialsHint> {
  CredentialsHintProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'credentialsHintProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$credentialsHintHash();

  @$internal
  @override
  $FutureProviderElement<CredentialsHint> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CredentialsHint> create(Ref ref) {
    return credentialsHint(ref);
  }
}

String _$credentialsHintHash() => r'69e70e1974ec56549a35089620d7608ba0e21fc7';

@ProviderFor(SignInPageRiverpodNotifier)
final signInPageRiverpodProvider = SignInPageRiverpodNotifierProvider._();

final class SignInPageRiverpodNotifierProvider
    extends
        $NotifierProvider<SignInPageRiverpodNotifier, SignInPageRiverpodState> {
  SignInPageRiverpodNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signInPageRiverpodProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signInPageRiverpodNotifierHash();

  @$internal
  @override
  SignInPageRiverpodNotifier create() => SignInPageRiverpodNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignInPageRiverpodState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignInPageRiverpodState>(value),
    );
  }
}

String _$signInPageRiverpodNotifierHash() =>
    r'6ab33736db97a2190cb0bf8c34ec938f68cf140c';

abstract class _$SignInPageRiverpodNotifier
    extends $Notifier<SignInPageRiverpodState> {
  SignInPageRiverpodState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<SignInPageRiverpodState, SignInPageRiverpodState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SignInPageRiverpodState, SignInPageRiverpodState>,
              SignInPageRiverpodState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
