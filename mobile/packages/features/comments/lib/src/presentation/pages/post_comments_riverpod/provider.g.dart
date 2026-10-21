// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CommentsForPost)
final commentsForPostProvider = CommentsForPostFamily._();

final class CommentsForPostProvider
    extends $StreamNotifierProvider<CommentsForPost, ValueState<Comments>> {
  CommentsForPostProvider._({
    required CommentsForPostFamily super.from,
    required PostId super.argument,
  }) : super(
         retry: null,
         name: r'commentsForPostProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$commentsForPostHash();

  @override
  String toString() {
    return r'commentsForPostProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CommentsForPost create() => CommentsForPost();

  @override
  bool operator ==(Object other) {
    return other is CommentsForPostProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$commentsForPostHash() => r'430ca3b6587ca21e0fe620a459dd6253e1e2f2e2';

final class CommentsForPostFamily extends $Family
    with
        $ClassFamilyOverride<
          CommentsForPost,
          AsyncValue<ValueState<Comments>>,
          ValueState<Comments>,
          Stream<ValueState<Comments>>,
          PostId
        > {
  CommentsForPostFamily._()
    : super(
        retry: null,
        name: r'commentsForPostProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  CommentsForPostProvider call(PostId postId) =>
      CommentsForPostProvider._(argument: postId, from: this);

  @override
  String toString() => r'commentsForPostProvider';
}

abstract class _$CommentsForPost extends $StreamNotifier<ValueState<Comments>> {
  late final _$args = ref.$arg as PostId;
  PostId get postId => _$args;

  Stream<ValueState<Comments>> build(PostId postId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<ValueState<Comments>>, ValueState<Comments>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<ValueState<Comments>>,
                ValueState<Comments>
              >,
              AsyncValue<ValueState<Comments>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
