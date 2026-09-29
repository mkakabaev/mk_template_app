import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Variables$Subscription$UserPostLikes {
  factory Variables$Subscription$UserPostLikes({required String userId}) =>
      Variables$Subscription$UserPostLikes._({r'userId': userId});

  Variables$Subscription$UserPostLikes._(this._$data);

  factory Variables$Subscription$UserPostLikes.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$userId = data['userId'];
    result$data['userId'] = (l$userId as String);
    return Variables$Subscription$UserPostLikes._(result$data);
  }

  Map<String, dynamic> _$data;

  String get userId => (_$data['userId'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$userId = userId;
    result$data['userId'] = l$userId;
    return result$data;
  }

  CopyWith$Variables$Subscription$UserPostLikes<
    Variables$Subscription$UserPostLikes
  >
  get copyWith => CopyWith$Variables$Subscription$UserPostLikes(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Subscription$UserPostLikes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$userId = userId;
    final lOther$userId = other.userId;
    if (l$userId != lOther$userId) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$userId = userId;
    return Object.hashAll([l$userId]);
  }
}

abstract class CopyWith$Variables$Subscription$UserPostLikes<TRes> {
  factory CopyWith$Variables$Subscription$UserPostLikes(
    Variables$Subscription$UserPostLikes instance,
    TRes Function(Variables$Subscription$UserPostLikes) then,
  ) = _CopyWithImpl$Variables$Subscription$UserPostLikes;

  factory CopyWith$Variables$Subscription$UserPostLikes.stub(TRes res) =
      _CopyWithStubImpl$Variables$Subscription$UserPostLikes;

  TRes call({String? userId});
}

class _CopyWithImpl$Variables$Subscription$UserPostLikes<TRes>
    implements CopyWith$Variables$Subscription$UserPostLikes<TRes> {
  _CopyWithImpl$Variables$Subscription$UserPostLikes(
    this._instance,
    this._then,
  );

  final Variables$Subscription$UserPostLikes _instance;

  final TRes Function(Variables$Subscription$UserPostLikes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? userId = _undefined}) => _then(
    Variables$Subscription$UserPostLikes._({
      ..._instance._$data,
      if (userId != _undefined && userId != null) 'userId': (userId as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Subscription$UserPostLikes<TRes>
    implements CopyWith$Variables$Subscription$UserPostLikes<TRes> {
  _CopyWithStubImpl$Variables$Subscription$UserPostLikes(this._res);

  TRes _res;

  call({String? userId}) => _res;
}

class Subscription$UserPostLikes {
  Subscription$UserPostLikes({required this.userPostLikes});

  factory Subscription$UserPostLikes.fromJson(Map<String, dynamic> json) {
    final l$userPostLikes = json['userPostLikes'];
    return Subscription$UserPostLikes(
      userPostLikes: Subscription$UserPostLikes$userPostLikes.fromJson(
        (l$userPostLikes as Map<String, dynamic>),
      ),
    );
  }

  final Subscription$UserPostLikes$userPostLikes userPostLikes;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$userPostLikes = userPostLikes;
    _resultData['userPostLikes'] = l$userPostLikes.toJson();
    return _resultData;
  }

  @override
  int get hashCode {
    final l$userPostLikes = userPostLikes;
    return Object.hashAll([l$userPostLikes]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Subscription$UserPostLikes ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$userPostLikes = userPostLikes;
    final lOther$userPostLikes = other.userPostLikes;
    if (l$userPostLikes != lOther$userPostLikes) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Subscription$UserPostLikes
    on Subscription$UserPostLikes {
  CopyWith$Subscription$UserPostLikes<Subscription$UserPostLikes>
  get copyWith => CopyWith$Subscription$UserPostLikes(this, (i) => i);
}

abstract class CopyWith$Subscription$UserPostLikes<TRes> {
  factory CopyWith$Subscription$UserPostLikes(
    Subscription$UserPostLikes instance,
    TRes Function(Subscription$UserPostLikes) then,
  ) = _CopyWithImpl$Subscription$UserPostLikes;

  factory CopyWith$Subscription$UserPostLikes.stub(TRes res) =
      _CopyWithStubImpl$Subscription$UserPostLikes;

  TRes call({Subscription$UserPostLikes$userPostLikes? userPostLikes});
  CopyWith$Subscription$UserPostLikes$userPostLikes<TRes> get userPostLikes;
}

class _CopyWithImpl$Subscription$UserPostLikes<TRes>
    implements CopyWith$Subscription$UserPostLikes<TRes> {
  _CopyWithImpl$Subscription$UserPostLikes(this._instance, this._then);

  final Subscription$UserPostLikes _instance;

  final TRes Function(Subscription$UserPostLikes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? userPostLikes = _undefined}) => _then(
    Subscription$UserPostLikes(
      userPostLikes: userPostLikes == _undefined || userPostLikes == null
          ? _instance.userPostLikes
          : (userPostLikes as Subscription$UserPostLikes$userPostLikes),
    ),
  );

  CopyWith$Subscription$UserPostLikes$userPostLikes<TRes> get userPostLikes {
    final local$userPostLikes = _instance.userPostLikes;
    return CopyWith$Subscription$UserPostLikes$userPostLikes(
      local$userPostLikes,
      (e) => call(userPostLikes: e),
    );
  }
}

class _CopyWithStubImpl$Subscription$UserPostLikes<TRes>
    implements CopyWith$Subscription$UserPostLikes<TRes> {
  _CopyWithStubImpl$Subscription$UserPostLikes(this._res);

  TRes _res;

  call({Subscription$UserPostLikes$userPostLikes? userPostLikes}) => _res;

  CopyWith$Subscription$UserPostLikes$userPostLikes<TRes> get userPostLikes =>
      CopyWith$Subscription$UserPostLikes$userPostLikes.stub(_res);
}

const documentNodeSubscriptionUserPostLikes = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.subscription,
      name: NameNode(value: 'UserPostLikes'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'userId')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'userPostLikes'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'userId'),
                value: VariableNode(name: NameNode(value: 'userId')),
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
Subscription$UserPostLikes _parserFn$Subscription$UserPostLikes(
  Map<String, dynamic> data,
) => Subscription$UserPostLikes.fromJson(data);

class Options$Subscription$UserPostLikes
    extends graphql.SubscriptionOptions<Subscription$UserPostLikes> {
  Options$Subscription$UserPostLikes({
    String? operationName,
    required Variables$Subscription$UserPostLikes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Subscription$UserPostLikes? typedOptimisticResult,
    graphql.Context? context,
  }) : super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeSubscriptionUserPostLikes,
         parserFn: _parserFn$Subscription$UserPostLikes,
       );
}

class WatchOptions$Subscription$UserPostLikes
    extends graphql.WatchQueryOptions<Subscription$UserPostLikes> {
  WatchOptions$Subscription$UserPostLikes({
    String? operationName,
    required Variables$Subscription$UserPostLikes variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Subscription$UserPostLikes? typedOptimisticResult,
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
         document: documentNodeSubscriptionUserPostLikes,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Subscription$UserPostLikes,
       );
}

class FetchMoreOptions$Subscription$UserPostLikes
    extends graphql.FetchMoreOptions {
  FetchMoreOptions$Subscription$UserPostLikes({
    required graphql.UpdateQuery updateQuery,
    required Variables$Subscription$UserPostLikes variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeSubscriptionUserPostLikes,
       );
}

extension ClientExtension$Subscription$UserPostLikes on graphql.GraphQLClient {
  Stream<graphql.QueryResult<Subscription$UserPostLikes>>
  subscribe$UserPostLikes(Options$Subscription$UserPostLikes options) =>
      this.subscribe(options);

  graphql.ObservableQuery<Subscription$UserPostLikes>
  watchSubscription$UserPostLikes(
    WatchOptions$Subscription$UserPostLikes options,
  ) => this.watchQuery(options);
}

class Subscription$UserPostLikes$userPostLikes {
  Subscription$UserPostLikes$userPostLikes({
    required this.targetType,
    required this.targetId,
    required this.likesCount,
    required this.likedByMe,
    this.$__typename = 'LikeEvent',
  });

  factory Subscription$UserPostLikes$userPostLikes.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$targetType = json['targetType'];
    final l$targetId = json['targetId'];
    final l$likesCount = json['likesCount'];
    final l$likedByMe = json['likedByMe'];
    final l$$__typename = json['__typename'];
    return Subscription$UserPostLikes$userPostLikes(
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
    if (other is! Subscription$UserPostLikes$userPostLikes ||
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

extension UtilityExtension$Subscription$UserPostLikes$userPostLikes
    on Subscription$UserPostLikes$userPostLikes {
  CopyWith$Subscription$UserPostLikes$userPostLikes<
    Subscription$UserPostLikes$userPostLikes
  >
  get copyWith =>
      CopyWith$Subscription$UserPostLikes$userPostLikes(this, (i) => i);
}

abstract class CopyWith$Subscription$UserPostLikes$userPostLikes<TRes> {
  factory CopyWith$Subscription$UserPostLikes$userPostLikes(
    Subscription$UserPostLikes$userPostLikes instance,
    TRes Function(Subscription$UserPostLikes$userPostLikes) then,
  ) = _CopyWithImpl$Subscription$UserPostLikes$userPostLikes;

  factory CopyWith$Subscription$UserPostLikes$userPostLikes.stub(TRes res) =
      _CopyWithStubImpl$Subscription$UserPostLikes$userPostLikes;

  TRes call({
    String? targetType,
    String? targetId,
    int? likesCount,
    bool? likedByMe,
    String? $__typename,
  });
}

class _CopyWithImpl$Subscription$UserPostLikes$userPostLikes<TRes>
    implements CopyWith$Subscription$UserPostLikes$userPostLikes<TRes> {
  _CopyWithImpl$Subscription$UserPostLikes$userPostLikes(
    this._instance,
    this._then,
  );

  final Subscription$UserPostLikes$userPostLikes _instance;

  final TRes Function(Subscription$UserPostLikes$userPostLikes) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? targetType = _undefined,
    Object? targetId = _undefined,
    Object? likesCount = _undefined,
    Object? likedByMe = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Subscription$UserPostLikes$userPostLikes(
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

class _CopyWithStubImpl$Subscription$UserPostLikes$userPostLikes<TRes>
    implements CopyWith$Subscription$UserPostLikes$userPostLikes<TRes> {
  _CopyWithStubImpl$Subscription$UserPostLikes$userPostLikes(this._res);

  TRes _res;

  call({
    String? targetType,
    String? targetId,
    int? likesCount,
    bool? likedByMe,
    String? $__typename,
  }) => _res;
}
