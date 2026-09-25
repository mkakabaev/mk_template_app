// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(MyPosts)
final myPostsProvider = MyPostsProvider._();

final class MyPostsProvider
    extends $StreamNotifierProvider<MyPosts, ValueState<Posts>> {
  MyPostsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'myPostsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$myPostsHash();

  @$internal
  @override
  MyPosts create() => MyPosts();
}

String _$myPostsHash() => r'1f8034ce95629ae8f2411cfa822a3b3ba84759e1';

abstract class _$MyPosts extends $StreamNotifier<ValueState<Posts>> {
  Stream<ValueState<Posts>> build();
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
    return element.handleCreate(ref, build);
  }
}
