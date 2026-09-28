// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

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

String _$postsForUserHash() => r'dbed97de5cac80b491f81f7c5e933919289f6811';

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
