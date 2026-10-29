// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(resolvedPostsUserId)
final resolvedPostsUserIdProvider = ResolvedPostsUserIdFamily._();

final class ResolvedPostsUserIdProvider
    extends
        $FunctionalProvider<(UserId?, bool), (UserId?, bool), (UserId?, bool)>
    with $Provider<(UserId?, bool)> {
  ResolvedPostsUserIdProvider._({
    required ResolvedPostsUserIdFamily super.from,
    required UserId? super.argument,
  }) : super(
         retry: null,
         name: r'resolvedPostsUserIdProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$resolvedPostsUserIdHash();

  @override
  String toString() {
    return r'resolvedPostsUserIdProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<(UserId?, bool)> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  (UserId?, bool) create(Ref ref) {
    final argument = this.argument as UserId?;
    return resolvedPostsUserId(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue((UserId?, bool) value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<(UserId?, bool)>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ResolvedPostsUserIdProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$resolvedPostsUserIdHash() =>
    r'a9a58a10d3d0d8d16fa31f011c9202707eb745a5';

final class ResolvedPostsUserIdFamily extends $Family
    with $FunctionalFamilyOverride<(UserId?, bool), UserId?> {
  ResolvedPostsUserIdFamily._()
    : super(
        retry: null,
        name: r'resolvedPostsUserIdProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ResolvedPostsUserIdProvider call(UserId? userId) =>
      ResolvedPostsUserIdProvider._(argument: userId, from: this);

  @override
  String toString() => r'resolvedPostsUserIdProvider';
}

@ProviderFor(postsUserAvatarUrl)
final postsUserAvatarUrlProvider = PostsUserAvatarUrlFamily._();

final class PostsUserAvatarUrlProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, Stream<String?>>
    with $FutureModifier<String?>, $StreamProvider<String?> {
  PostsUserAvatarUrlProvider._({
    required PostsUserAvatarUrlFamily super.from,
    required UserId super.argument,
  }) : super(
         retry: null,
         name: r'postsUserAvatarUrlProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$postsUserAvatarUrlHash();

  @override
  String toString() {
    return r'postsUserAvatarUrlProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<String?> create(Ref ref) {
    final argument = this.argument as UserId;
    return postsUserAvatarUrl(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PostsUserAvatarUrlProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$postsUserAvatarUrlHash() =>
    r'cd1bef2be5c6dfdd9069d366b94304b46c3e0ba6';

final class PostsUserAvatarUrlFamily extends $Family
    with $FunctionalFamilyOverride<Stream<String?>, UserId> {
  PostsUserAvatarUrlFamily._()
    : super(
        retry: null,
        name: r'postsUserAvatarUrlProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PostsUserAvatarUrlProvider call(UserId userId) =>
      PostsUserAvatarUrlProvider._(argument: userId, from: this);

  @override
  String toString() => r'postsUserAvatarUrlProvider';
}

@ProviderFor(PostsForUser)
final postsForUserProvider = PostsForUserFamily._();

final class PostsForUserProvider
    extends $StreamNotifierProvider<PostsForUser, ValueState<Posts>> {
  PostsForUserProvider._({
    required PostsForUserFamily super.from,
    required UserId super.argument,
  }) : super(
         retry: null,
         name: r'postsForUserProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$postsForUserHash();

  @override
  String toString() {
    return r'postsForUserProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PostsForUser create() => PostsForUser();

  @override
  bool operator ==(Object other) {
    return other is PostsForUserProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$postsForUserHash() => r'e0bf901b2bd50dedfbbdd30da74c5b971b44d8cb';

final class PostsForUserFamily extends $Family
    with
        $ClassFamilyOverride<
          PostsForUser,
          AsyncValue<ValueState<Posts>>,
          ValueState<Posts>,
          Stream<ValueState<Posts>>,
          UserId
        > {
  PostsForUserFamily._()
    : super(
        retry: null,
        name: r'postsForUserProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  PostsForUserProvider call(UserId userId) =>
      PostsForUserProvider._(argument: userId, from: this);

  @override
  String toString() => r'postsForUserProvider';
}

abstract class _$PostsForUser extends $StreamNotifier<ValueState<Posts>> {
  late final _$args = ref.$arg as UserId;
  UserId get userId => _$args;

  Stream<ValueState<Posts>> build(UserId userId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ValueState<Posts>>, ValueState<Posts>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ValueState<Posts>>, ValueState<Posts>>,
              AsyncValue<ValueState<Posts>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
