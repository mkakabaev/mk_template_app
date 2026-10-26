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

@ProviderFor(SignInForm)
final signInFormProvider = SignInFormProvider._();

final class SignInFormProvider
    extends $NotifierProvider<SignInForm, SignInFormState> {
  SignInFormProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signInFormProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signInFormHash();

  @$internal
  @override
  SignInForm create() => SignInForm();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignInFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignInFormState>(value),
    );
  }
}

String _$signInFormHash() => r'370adb79477db317d4bb4cf7f68a274846b6b4e7';

abstract class _$SignInForm extends $Notifier<SignInFormState> {
  SignInFormState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SignInFormState, SignInFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SignInFormState, SignInFormState>,
              SignInFormState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
