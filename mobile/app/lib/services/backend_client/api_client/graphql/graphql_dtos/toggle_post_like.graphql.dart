import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Variables$Mutation$TogglePostLike {
  factory Variables$Mutation$TogglePostLike({required String postId}) =>
      Variables$Mutation$TogglePostLike._({r'postId': postId});

  Variables$Mutation$TogglePostLike._(this._$data);

  factory Variables$Mutation$TogglePostLike.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$postId = data['postId'];
    result$data['postId'] = (l$postId as String);
    return Variables$Mutation$TogglePostLike._(result$data);
  }

  Map<String, dynamic> _$data;

  String get postId => (_$data['postId'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$postId = postId;
    result$data['postId'] = l$postId;
    return result$data;
  }

  CopyWith$Variables$Mutation$TogglePostLike<Variables$Mutation$TogglePostLike>
  get copyWith => CopyWith$Variables$Mutation$TogglePostLike(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$TogglePostLike ||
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

abstract class CopyWith$Variables$Mutation$TogglePostLike<TRes> {
  factory CopyWith$Variables$Mutation$TogglePostLike(
    Variables$Mutation$TogglePostLike instance,
    TRes Function(Variables$Mutation$TogglePostLike) then,
  ) = _CopyWithImpl$Variables$Mutation$TogglePostLike;

  factory CopyWith$Variables$Mutation$TogglePostLike.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$TogglePostLike;

  TRes call({String? postId});
}

class _CopyWithImpl$Variables$Mutation$TogglePostLike<TRes>
    implements CopyWith$Variables$Mutation$TogglePostLike<TRes> {
  _CopyWithImpl$Variables$Mutation$TogglePostLike(this._instance, this._then);

  final Variables$Mutation$TogglePostLike _instance;

  final TRes Function(Variables$Mutation$TogglePostLike) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? postId = _undefined}) => _then(
    Variables$Mutation$TogglePostLike._({
      ..._instance._$data,
      if (postId != _undefined && postId != null) 'postId': (postId as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$TogglePostLike<TRes>
    implements CopyWith$Variables$Mutation$TogglePostLike<TRes> {
  _CopyWithStubImpl$Variables$Mutation$TogglePostLike(this._res);

  TRes _res;

  call({String? postId}) => _res;
}

class Mutation$TogglePostLike {
  Mutation$TogglePostLike({
    required this.togglePostLike,
    this.$__typename = 'Mutation',
  });

  factory Mutation$TogglePostLike.fromJson(Map<String, dynamic> json) {
    final l$togglePostLike = json['togglePostLike'];
    final l$$__typename = json['__typename'];
    return Mutation$TogglePostLike(
      togglePostLike: Mutation$TogglePostLike$togglePostLike.fromJson(
        (l$togglePostLike as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$TogglePostLike$togglePostLike togglePostLike;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$togglePostLike = togglePostLike;
    _resultData['togglePostLike'] = l$togglePostLike.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$togglePostLike = togglePostLike;
    final l$$__typename = $__typename;
    return Object.hashAll([l$togglePostLike, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$TogglePostLike || runtimeType != other.runtimeType) {
      return false;
    }
    final l$togglePostLike = togglePostLike;
    final lOther$togglePostLike = other.togglePostLike;
    if (l$togglePostLike != lOther$togglePostLike) {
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

extension UtilityExtension$Mutation$TogglePostLike on Mutation$TogglePostLike {
  CopyWith$Mutation$TogglePostLike<Mutation$TogglePostLike> get copyWith =>
      CopyWith$Mutation$TogglePostLike(this, (i) => i);
}

abstract class CopyWith$Mutation$TogglePostLike<TRes> {
  factory CopyWith$Mutation$TogglePostLike(
    Mutation$TogglePostLike instance,
    TRes Function(Mutation$TogglePostLike) then,
  ) = _CopyWithImpl$Mutation$TogglePostLike;

  factory CopyWith$Mutation$TogglePostLike.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TogglePostLike;

  TRes call({
    Mutation$TogglePostLike$togglePostLike? togglePostLike,
    String? $__typename,
  });
  CopyWith$Mutation$TogglePostLike$togglePostLike<TRes> get togglePostLike;
}

class _CopyWithImpl$Mutation$TogglePostLike<TRes>
    implements CopyWith$Mutation$TogglePostLike<TRes> {
  _CopyWithImpl$Mutation$TogglePostLike(this._instance, this._then);

  final Mutation$TogglePostLike _instance;

  final TRes Function(Mutation$TogglePostLike) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? togglePostLike = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$TogglePostLike(
      togglePostLike: togglePostLike == _undefined || togglePostLike == null
          ? _instance.togglePostLike
          : (togglePostLike as Mutation$TogglePostLike$togglePostLike),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$TogglePostLike$togglePostLike<TRes> get togglePostLike {
    final local$togglePostLike = _instance.togglePostLike;
    return CopyWith$Mutation$TogglePostLike$togglePostLike(
      local$togglePostLike,
      (e) => call(togglePostLike: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$TogglePostLike<TRes>
    implements CopyWith$Mutation$TogglePostLike<TRes> {
  _CopyWithStubImpl$Mutation$TogglePostLike(this._res);

  TRes _res;

  call({
    Mutation$TogglePostLike$togglePostLike? togglePostLike,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$TogglePostLike$togglePostLike<TRes> get togglePostLike =>
      CopyWith$Mutation$TogglePostLike$togglePostLike.stub(_res);
}

const documentNodeMutationTogglePostLike = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'TogglePostLike'),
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
            name: NameNode(value: 'togglePostLike'),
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
);
Mutation$TogglePostLike _parserFn$Mutation$TogglePostLike(
  Map<String, dynamic> data,
) => Mutation$TogglePostLike.fromJson(data);
typedef OnMutationCompleted$Mutation$TogglePostLike = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$TogglePostLike?,
);

class Options$Mutation$TogglePostLike
    extends graphql.MutationOptions<Mutation$TogglePostLike> {
  Options$Mutation$TogglePostLike({
    String? operationName,
    required Variables$Mutation$TogglePostLike variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TogglePostLike? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$TogglePostLike? onCompleted,
    graphql.OnMutationUpdate<Mutation$TogglePostLike>? update,
    graphql.OnError? onError,
  }) : onCompletedWithParsed = onCompleted,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         onCompleted: onCompleted == null
             ? null
             : (data) => onCompleted(
                 data,
                 data == null ? null : _parserFn$Mutation$TogglePostLike(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationTogglePostLike,
         parserFn: _parserFn$Mutation$TogglePostLike,
       );

  final OnMutationCompleted$Mutation$TogglePostLike? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$TogglePostLike
    extends graphql.WatchQueryOptions<Mutation$TogglePostLike> {
  WatchOptions$Mutation$TogglePostLike({
    String? operationName,
    required Variables$Mutation$TogglePostLike variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$TogglePostLike? typedOptimisticResult,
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
         document: documentNodeMutationTogglePostLike,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$TogglePostLike,
       );
}

extension ClientExtension$Mutation$TogglePostLike on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$TogglePostLike>> mutate$TogglePostLike(
    Options$Mutation$TogglePostLike options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$TogglePostLike> watchMutation$TogglePostLike(
    WatchOptions$Mutation$TogglePostLike options,
  ) => this.watchMutation(options);
}

class Mutation$TogglePostLike$togglePostLike {
  Mutation$TogglePostLike$togglePostLike({
    required this.likesCount,
    required this.likedByMe,
    this.$__typename = 'LikeState',
  });

  factory Mutation$TogglePostLike$togglePostLike.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$likesCount = json['likesCount'];
    final l$likedByMe = json['likedByMe'];
    final l$$__typename = json['__typename'];
    return Mutation$TogglePostLike$togglePostLike(
      likesCount: (l$likesCount as int),
      likedByMe: (l$likedByMe as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final int likesCount;

  final bool likedByMe;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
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
    final l$likesCount = likesCount;
    final l$likedByMe = likedByMe;
    final l$$__typename = $__typename;
    return Object.hashAll([l$likesCount, l$likedByMe, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$TogglePostLike$togglePostLike ||
        runtimeType != other.runtimeType) {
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

extension UtilityExtension$Mutation$TogglePostLike$togglePostLike
    on Mutation$TogglePostLike$togglePostLike {
  CopyWith$Mutation$TogglePostLike$togglePostLike<
    Mutation$TogglePostLike$togglePostLike
  >
  get copyWith =>
      CopyWith$Mutation$TogglePostLike$togglePostLike(this, (i) => i);
}

abstract class CopyWith$Mutation$TogglePostLike$togglePostLike<TRes> {
  factory CopyWith$Mutation$TogglePostLike$togglePostLike(
    Mutation$TogglePostLike$togglePostLike instance,
    TRes Function(Mutation$TogglePostLike$togglePostLike) then,
  ) = _CopyWithImpl$Mutation$TogglePostLike$togglePostLike;

  factory CopyWith$Mutation$TogglePostLike$togglePostLike.stub(TRes res) =
      _CopyWithStubImpl$Mutation$TogglePostLike$togglePostLike;

  TRes call({int? likesCount, bool? likedByMe, String? $__typename});
}

class _CopyWithImpl$Mutation$TogglePostLike$togglePostLike<TRes>
    implements CopyWith$Mutation$TogglePostLike$togglePostLike<TRes> {
  _CopyWithImpl$Mutation$TogglePostLike$togglePostLike(
    this._instance,
    this._then,
  );

  final Mutation$TogglePostLike$togglePostLike _instance;

  final TRes Function(Mutation$TogglePostLike$togglePostLike) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? likesCount = _undefined,
    Object? likedByMe = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$TogglePostLike$togglePostLike(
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

class _CopyWithStubImpl$Mutation$TogglePostLike$togglePostLike<TRes>
    implements CopyWith$Mutation$TogglePostLike$togglePostLike<TRes> {
  _CopyWithStubImpl$Mutation$TogglePostLike$togglePostLike(this._res);

  TRes _res;

  call({int? likesCount, bool? likedByMe, String? $__typename}) => _res;
}
