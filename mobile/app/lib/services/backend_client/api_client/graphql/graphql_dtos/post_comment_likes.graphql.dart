import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Variables$Subscription$PostCommentLikes {
  factory Variables$Subscription$PostCommentLikes({required String postId}) =>
      Variables$Subscription$PostCommentLikes._({r'postId': postId});

  Variables$Subscription$PostCommentLikes._(this._$data);

  factory Variables$Subscription$PostCommentLikes.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$postId = data['postId'];
    result$data['postId'] = (l$postId as String);
    return Variables$Subscription$PostCommentLikes._(result$data);
  }

  Map<String, dynamic> _$data;

  String get postId => (_$data['postId'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$postId = postId;
    result$data['postId'] = l$postId;
    return result$data;
  }

  CopyWith$Variables$Subscription$PostCommentLikes<
    Variables$Subscription$PostCommentLikes
  >
  get copyWith =>
      CopyWith$Variables$Subscription$PostCommentLikes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Subscription$PostCommentLikes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$postId = postId;
    final lOther$postId = other.postId;
    if (l$postId != lOther$postId) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$postId = postId;
    return Object.hashAll([l$postId]);
  }
}

abstract class CopyWith$Variables$Subscription$PostCommentLikes<TRes> {
  factory CopyWith$Variables$Subscription$PostCommentLikes(
    Variables$Subscription$PostCommentLikes instance,
    TRes Function(Variables$Subscription$PostCommentLikes) then,
  ) = _CopyWithImpl$Variables$Subscription$PostCommentLikes;

  factory CopyWith$Variables$Subscription$PostCommentLikes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Subscription$PostCommentLikes;

  TRes call({String? postId});
}

class _CopyWithImpl$Variables$Subscription$PostCommentLikes<TRes>
    implements CopyWith$Variables$Subscription$PostCommentLikes<TRes> {
  _CopyWithImpl$Variables$Subscription$PostCommentLikes(
    this._instance,
    this._then,
  );

  final Variables$Subscription$PostCommentLikes _instance;

  final TRes Function(Variables$Subscription$PostCommentLikes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? postId = _undefined}) => _then(
    Variables$Subscription$PostCommentLikes._({
      ..._instance._$data,
      if (postId != _undefined && postId != null) 'postId': (postId as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Subscription$PostCommentLikes<TRes>
    implements CopyWith$Variables$Subscription$PostCommentLikes<TRes> {
  _CopyWithStubImpl$Variables$Subscription$PostCommentLikes(this._res);

  TRes _res;

  call({String? postId}) => _res;
}

class Subscription$PostCommentLikes {
  Subscription$PostCommentLikes({required this.postCommentLikes});

  factory Subscription$PostCommentLikes.fromJson(Map<String, dynamic> json) {
    final l$postCommentLikes = json['postCommentLikes'];
    return Subscription$PostCommentLikes(
      postCommentLikes: Subscription$PostCommentLikes$postCommentLikes.fromJson(
        (l$postCommentLikes as Map<String, dynamic>),
      ),
    );
  }

  final Subscription$PostCommentLikes$postCommentLikes postCommentLikes;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$postCommentLikes = postCommentLikes;
    _resultData['postCommentLikes'] = l$postCommentLikes.toJson();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$postCommentLikes = postCommentLikes;
    return Object.hashAll([l$postCommentLikes]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Subscription$PostCommentLikes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$postCommentLikes = postCommentLikes;
    final lOther$postCommentLikes = other.postCommentLikes;
    if (l$postCommentLikes != lOther$postCommentLikes) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Subscription$PostCommentLikes
    on Subscription$PostCommentLikes {
  CopyWith$Subscription$PostCommentLikes<Subscription$PostCommentLikes>
  get copyWith => CopyWith$Subscription$PostCommentLikes(this, (i) => i);
}

abstract class CopyWith$Subscription$PostCommentLikes<TRes> {
  factory CopyWith$Subscription$PostCommentLikes(
    Subscription$PostCommentLikes instance,
    TRes Function(Subscription$PostCommentLikes) then,
  ) = _CopyWithImpl$Subscription$PostCommentLikes;

  factory CopyWith$Subscription$PostCommentLikes.stub(TRes res) =
      _CopyWithStubImpl$Subscription$PostCommentLikes;

  TRes call({Subscription$PostCommentLikes$postCommentLikes? postCommentLikes});
  CopyWith$Subscription$PostCommentLikes$postCommentLikes<TRes>
  get postCommentLikes;
}

class _CopyWithImpl$Subscription$PostCommentLikes<TRes>
    implements CopyWith$Subscription$PostCommentLikes<TRes> {
  _CopyWithImpl$Subscription$PostCommentLikes(this._instance, this._then);

  final Subscription$PostCommentLikes _instance;

  final TRes Function(Subscription$PostCommentLikes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? postCommentLikes = _undefined}) => _then(
    Subscription$PostCommentLikes(
      postCommentLikes:
          postCommentLikes == _undefined || postCommentLikes == null
          ? _instance.postCommentLikes
          : (postCommentLikes
                as Subscription$PostCommentLikes$postCommentLikes),
    ),
  );

  CopyWith$Subscription$PostCommentLikes$postCommentLikes<TRes>
  get postCommentLikes {
    final local$postCommentLikes = _instance.postCommentLikes;
    return CopyWith$Subscription$PostCommentLikes$postCommentLikes(
      local$postCommentLikes,
      (e) => call(postCommentLikes: e),
    );
  }
}

class _CopyWithStubImpl$Subscription$PostCommentLikes<TRes>
    implements CopyWith$Subscription$PostCommentLikes<TRes> {
  _CopyWithStubImpl$Subscription$PostCommentLikes(this._res);

  TRes _res;

  call({Subscription$PostCommentLikes$postCommentLikes? postCommentLikes}) =>
      _res;

  CopyWith$Subscription$PostCommentLikes$postCommentLikes<TRes>
  get postCommentLikes =>
      CopyWith$Subscription$PostCommentLikes$postCommentLikes.stub(_res);
}

const documentNodeSubscriptionPostCommentLikes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.subscription,
      name: NameNode(value: 'PostCommentLikes'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'postId')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'postCommentLikes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'postId'),
                value: VariableNode(name: NameNode(value: 'postId')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'targetType'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'targetId'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'likesCount'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'likedByMe'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: '__typename'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  ],
);
Subscription$PostCommentLikes _parserFn$Subscription$PostCommentLikes(
  Map<String, dynamic> data,
) => Subscription$PostCommentLikes.fromJson(data);

class Options$Subscription$PostCommentLikes
    extends graphql.SubscriptionOptions<Subscription$PostCommentLikes> {
  Options$Subscription$PostCommentLikes({
    String? operationName,
    required Variables$Subscription$PostCommentLikes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Subscription$PostCommentLikes? typedOptimisticResult,
    graphql.Context? context,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeSubscriptionPostCommentLikes,
         parserFn: _parserFn$Subscription$PostCommentLikes,
       );
}

class WatchOptions$Subscription$PostCommentLikes
    extends graphql.WatchQueryOptions<Subscription$PostCommentLikes> {
  WatchOptions$Subscription$PostCommentLikes({
    String? operationName,
    required Variables$Subscription$PostCommentLikes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Subscription$PostCommentLikes? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeSubscriptionPostCommentLikes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Subscription$PostCommentLikes,
       );
}

class FetchMoreOptions$Subscription$PostCommentLikes
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Subscription$PostCommentLikes({
    required graphql.UpdateQuery updateQuery,
    required Variables$Subscription$PostCommentLikes variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeSubscriptionPostCommentLikes,
       );
}

extension ClientExtension$Subscription$PostCommentLikes
    on graphql.GraphQLClient {
  Stream<graphql.QueryResult<Subscription$PostCommentLikes>>
  subscribe$PostCommentLikes(Options$Subscription$PostCommentLikes options) =>
      this.subscribe(options);

  graphql.ObservableQuery<Subscription$PostCommentLikes>
  watchSubscription$PostCommentLikes(
    WatchOptions$Subscription$PostCommentLikes options,
  ) => this.watchQuery(options);
}

class Subscription$PostCommentLikes$postCommentLikes {
  Subscription$PostCommentLikes$postCommentLikes({
    required this.targetType,
    required this.targetId,
    required this.likesCount,
    required this.likedByMe,
    this.$__typename = 'LikeEvent',
  });

  factory Subscription$PostCommentLikes$postCommentLikes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$targetType = json['targetType'];
    final l$targetId = json['targetId'];
    final l$likesCount = json['likesCount'];
    final l$likedByMe = json['likedByMe'];
    final l$$__typename = json['__typename'];
    return Subscription$PostCommentLikes$postCommentLikes(
      targetType: (l$targetType as String),
      targetId: (l$targetId as String),
      likesCount: (l$likesCount as int),
      likedByMe: (l$likedByMe as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final String targetType;

  final String targetId;

  final int likesCount;

  final bool likedByMe;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$targetType = targetType;
    _resultData['targetType'] = l$targetType;
    final l$targetId = targetId;
    _resultData['targetId'] = l$targetId;
    final l$likesCount = likesCount;
    _resultData['likesCount'] = l$likesCount;
    final l$likedByMe = likedByMe;
    _resultData['likedByMe'] = l$likedByMe;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$targetType = targetType;
    final l$targetId = targetId;
    final l$likesCount = likesCount;
    final l$likedByMe = likedByMe;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$targetType,
      l$targetId,
      l$likesCount,
      l$likedByMe,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Subscription$PostCommentLikes$postCommentLikes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$targetType = targetType;
    final lOther$targetType = other.targetType;
    if (l$targetType != lOther$targetType) {
      return false;
    }
    final l$targetId = targetId;
    final lOther$targetId = other.targetId;
    if (l$targetId != lOther$targetId) {
      return false;
    }
    final l$likesCount = likesCount;
    final lOther$likesCount = other.likesCount;
    if (l$likesCount != lOther$likesCount) {
      return false;
    }
    final l$likedByMe = likedByMe;
    final lOther$likedByMe = other.likedByMe;
    if (l$likedByMe != lOther$likedByMe) {
      return false;
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Subscription$PostCommentLikes$postCommentLikes
    on Subscription$PostCommentLikes$postCommentLikes {
  CopyWith$Subscription$PostCommentLikes$postCommentLikes<
    Subscription$PostCommentLikes$postCommentLikes
  >
  get copyWith =>
      CopyWith$Subscription$PostCommentLikes$postCommentLikes(this, (i) => i);
}

abstract class CopyWith$Subscription$PostCommentLikes$postCommentLikes<TRes> {
  factory CopyWith$Subscription$PostCommentLikes$postCommentLikes(
    Subscription$PostCommentLikes$postCommentLikes instance,
    TRes Function(Subscription$PostCommentLikes$postCommentLikes) then,
  ) = _CopyWithImpl$Subscription$PostCommentLikes$postCommentLikes;

  factory CopyWith$Subscription$PostCommentLikes$postCommentLikes.stub(
    TRes res,
  ) = _CopyWithStubImpl$Subscription$PostCommentLikes$postCommentLikes;

  TRes call({
    String? targetType,
    String? targetId,
    int? likesCount,
    bool? likedByMe,
    String? $__typename,
  });
}

class _CopyWithImpl$Subscription$PostCommentLikes$postCommentLikes<TRes>
    implements CopyWith$Subscription$PostCommentLikes$postCommentLikes<TRes> {
  _CopyWithImpl$Subscription$PostCommentLikes$postCommentLikes(
    this._instance,
    this._then,
  );

  final Subscription$PostCommentLikes$postCommentLikes _instance;

  final TRes Function(Subscription$PostCommentLikes$postCommentLikes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? targetType = _undefined,
    Object? targetId = _undefined,
    Object? likesCount = _undefined,
    Object? likedByMe = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Subscription$PostCommentLikes$postCommentLikes(
      targetType: targetType == _undefined || targetType == null
          ? _instance.targetType
          : (targetType as String),
      targetId: targetId == _undefined || targetId == null
          ? _instance.targetId
          : (targetId as String),
      likesCount: likesCount == _undefined || likesCount == null
          ? _instance.likesCount
          : (likesCount as int),
      likedByMe: likedByMe == _undefined || likedByMe == null
          ? _instance.likedByMe
          : (likedByMe as bool),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Subscription$PostCommentLikes$postCommentLikes<TRes>
    implements CopyWith$Subscription$PostCommentLikes$postCommentLikes<TRes> {
  _CopyWithStubImpl$Subscription$PostCommentLikes$postCommentLikes(this._res);

  TRes _res;

  call({
    String? targetType,
    String? targetId,
    int? likesCount,
    bool? likedByMe,
    String? $__typename,
  }) => _res;
}
