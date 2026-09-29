import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Variables$Mutation$ToggleCommentLike {
  factory Variables$Mutation$ToggleCommentLike({required String commentId}) =>
      Variables$Mutation$ToggleCommentLike._({r'commentId': commentId});

  Variables$Mutation$ToggleCommentLike._(this._$data);

  factory Variables$Mutation$ToggleCommentLike.fromJson(
    Map<String, dynamic> data,
  ) {
    final result$data = <String, dynamic>{};
    final l$commentId = data['commentId'];
    result$data['commentId'] = (l$commentId as String);
    return Variables$Mutation$ToggleCommentLike._(result$data);
  }

  Map<String, dynamic> _$data;

  String get commentId => (_$data['commentId'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$commentId = commentId;
    result$data['commentId'] = l$commentId;
    return result$data;
  }

  CopyWith$Variables$Mutation$ToggleCommentLike<
    Variables$Mutation$ToggleCommentLike
  >
  get copyWith => CopyWith$Variables$Mutation$ToggleCommentLike(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$ToggleCommentLike ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$commentId = commentId;
    final lOther$commentId = other.commentId;
    if (l$commentId != lOther$commentId) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$commentId = commentId;
    return Object.hashAll([l$commentId]);
  }
}

abstract class CopyWith$Variables$Mutation$ToggleCommentLike<TRes> {
  factory CopyWith$Variables$Mutation$ToggleCommentLike(
    Variables$Mutation$ToggleCommentLike instance,
    TRes Function(Variables$Mutation$ToggleCommentLike) then,
  ) = _CopyWithImpl$Variables$Mutation$ToggleCommentLike;

  factory CopyWith$Variables$Mutation$ToggleCommentLike.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$ToggleCommentLike;

  TRes call({String? commentId});
}

class _CopyWithImpl$Variables$Mutation$ToggleCommentLike<TRes>
    implements CopyWith$Variables$Mutation$ToggleCommentLike<TRes> {
  _CopyWithImpl$Variables$Mutation$ToggleCommentLike(
    this._instance,
    this._then,
  );

  final Variables$Mutation$ToggleCommentLike _instance;

  final TRes Function(Variables$Mutation$ToggleCommentLike) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? commentId = _undefined}) => _then(
    Variables$Mutation$ToggleCommentLike._({
      ..._instance._$data,
      if (commentId != _undefined && commentId != null)
        'commentId': (commentId as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$ToggleCommentLike<TRes>
    implements CopyWith$Variables$Mutation$ToggleCommentLike<TRes> {
  _CopyWithStubImpl$Variables$Mutation$ToggleCommentLike(this._res);

  TRes _res;

  call({String? commentId}) => _res;
}

class Mutation$ToggleCommentLike {
  Mutation$ToggleCommentLike({
    required this.toggleCommentLike,
    this.$__typename = 'Mutation',
  });

  factory Mutation$ToggleCommentLike.fromJson(Map<String, dynamic> json) {
    final l$toggleCommentLike = json['toggleCommentLike'];
    final l$$__typename = json['__typename'];
    return Mutation$ToggleCommentLike(
      toggleCommentLike: Mutation$ToggleCommentLike$toggleCommentLike.fromJson(
        (l$toggleCommentLike as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$ToggleCommentLike$toggleCommentLike toggleCommentLike;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$toggleCommentLike = toggleCommentLike;
    _resultData['toggleCommentLike'] = l$toggleCommentLike.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$toggleCommentLike = toggleCommentLike;
    final l$$__typename = $__typename;
    return Object.hashAll([l$toggleCommentLike, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$ToggleCommentLike ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$toggleCommentLike = toggleCommentLike;
    final lOther$toggleCommentLike = other.toggleCommentLike;
    if (l$toggleCommentLike != lOther$toggleCommentLike) {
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

extension UtilityExtension$Mutation$ToggleCommentLike
    on Mutation$ToggleCommentLike {
  CopyWith$Mutation$ToggleCommentLike<Mutation$ToggleCommentLike>
  get copyWith => CopyWith$Mutation$ToggleCommentLike(this, (i) => i);
}

abstract class CopyWith$Mutation$ToggleCommentLike<TRes> {
  factory CopyWith$Mutation$ToggleCommentLike(
    Mutation$ToggleCommentLike instance,
    TRes Function(Mutation$ToggleCommentLike) then,
  ) = _CopyWithImpl$Mutation$ToggleCommentLike;

  factory CopyWith$Mutation$ToggleCommentLike.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ToggleCommentLike;

  TRes call({
    Mutation$ToggleCommentLike$toggleCommentLike? toggleCommentLike,
    String? $__typename,
  });
  CopyWith$Mutation$ToggleCommentLike$toggleCommentLike<TRes>
  get toggleCommentLike;
}

class _CopyWithImpl$Mutation$ToggleCommentLike<TRes>
    implements CopyWith$Mutation$ToggleCommentLike<TRes> {
  _CopyWithImpl$Mutation$ToggleCommentLike(this._instance, this._then);

  final Mutation$ToggleCommentLike _instance;

  final TRes Function(Mutation$ToggleCommentLike) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? toggleCommentLike = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ToggleCommentLike(
      toggleCommentLike:
          toggleCommentLike == _undefined || toggleCommentLike == null
          ? _instance.toggleCommentLike
          : (toggleCommentLike as Mutation$ToggleCommentLike$toggleCommentLike),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Mutation$ToggleCommentLike$toggleCommentLike<TRes>
  get toggleCommentLike {
    final local$toggleCommentLike = _instance.toggleCommentLike;
    return CopyWith$Mutation$ToggleCommentLike$toggleCommentLike(
      local$toggleCommentLike,
      (e) => call(toggleCommentLike: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$ToggleCommentLike<TRes>
    implements CopyWith$Mutation$ToggleCommentLike<TRes> {
  _CopyWithStubImpl$Mutation$ToggleCommentLike(this._res);

  TRes _res;

  call({
    Mutation$ToggleCommentLike$toggleCommentLike? toggleCommentLike,
    String? $__typename,
  }) => _res;

  CopyWith$Mutation$ToggleCommentLike$toggleCommentLike<TRes>
  get toggleCommentLike =>
      CopyWith$Mutation$ToggleCommentLike$toggleCommentLike.stub(_res);
}

const documentNodeMutationToggleCommentLike = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'ToggleCommentLike'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'commentId')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'toggleCommentLike'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'commentId'),
                value: VariableNode(name: NameNode(value: 'commentId')),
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
Mutation$ToggleCommentLike _parserFn$Mutation$ToggleCommentLike(
  Map<String, dynamic> data,
) => Mutation$ToggleCommentLike.fromJson(data);
typedef OnMutationCompleted$Mutation$ToggleCommentLike =
    FutureOr<void> Function(Map<String, dynamic>?, Mutation$ToggleCommentLike?);

class Options$Mutation$ToggleCommentLike
    extends graphql.MutationOptions<Mutation$ToggleCommentLike> {
  Options$Mutation$ToggleCommentLike({
    String? operationName,
    required Variables$Mutation$ToggleCommentLike variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ToggleCommentLike? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$ToggleCommentLike? onCompleted,
    graphql.OnMutationUpdate<Mutation$ToggleCommentLike>? update,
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
                 data == null
                     ? null
                     : _parserFn$Mutation$ToggleCommentLike(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationToggleCommentLike,
         parserFn: _parserFn$Mutation$ToggleCommentLike,
       );

  final OnMutationCompleted$Mutation$ToggleCommentLike? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$ToggleCommentLike
    extends graphql.WatchQueryOptions<Mutation$ToggleCommentLike> {
  WatchOptions$Mutation$ToggleCommentLike({
    String? operationName,
    required Variables$Mutation$ToggleCommentLike variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$ToggleCommentLike? typedOptimisticResult,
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
         document: documentNodeMutationToggleCommentLike,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$ToggleCommentLike,
       );
}

extension ClientExtension$Mutation$ToggleCommentLike on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$ToggleCommentLike>>
  mutate$ToggleCommentLike(Options$Mutation$ToggleCommentLike options) async =>
      await this.mutate(options);

  graphql.ObservableQuery<Mutation$ToggleCommentLike>
  watchMutation$ToggleCommentLike(
    WatchOptions$Mutation$ToggleCommentLike options,
  ) => this.watchMutation(options);
}

class Mutation$ToggleCommentLike$toggleCommentLike {
  Mutation$ToggleCommentLike$toggleCommentLike({
    required this.likesCount,
    required this.likedByMe,
    this.$__typename = 'LikeState',
  });

  factory Mutation$ToggleCommentLike$toggleCommentLike.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$likesCount = json['likesCount'];
    final l$likedByMe = json['likedByMe'];
    final l$$__typename = json['__typename'];
    return Mutation$ToggleCommentLike$toggleCommentLike(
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
    if (other is! Mutation$ToggleCommentLike$toggleCommentLike ||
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

extension UtilityExtension$Mutation$ToggleCommentLike$toggleCommentLike
    on Mutation$ToggleCommentLike$toggleCommentLike {
  CopyWith$Mutation$ToggleCommentLike$toggleCommentLike<
    Mutation$ToggleCommentLike$toggleCommentLike
  >
  get copyWith =>
      CopyWith$Mutation$ToggleCommentLike$toggleCommentLike(this, (i) => i);
}

abstract class CopyWith$Mutation$ToggleCommentLike$toggleCommentLike<TRes> {
  factory CopyWith$Mutation$ToggleCommentLike$toggleCommentLike(
    Mutation$ToggleCommentLike$toggleCommentLike instance,
    TRes Function(Mutation$ToggleCommentLike$toggleCommentLike) then,
  ) = _CopyWithImpl$Mutation$ToggleCommentLike$toggleCommentLike;

  factory CopyWith$Mutation$ToggleCommentLike$toggleCommentLike.stub(TRes res) =
      _CopyWithStubImpl$Mutation$ToggleCommentLike$toggleCommentLike;

  TRes call({int? likesCount, bool? likedByMe, String? $__typename});
}

class _CopyWithImpl$Mutation$ToggleCommentLike$toggleCommentLike<TRes>
    implements CopyWith$Mutation$ToggleCommentLike$toggleCommentLike<TRes> {
  _CopyWithImpl$Mutation$ToggleCommentLike$toggleCommentLike(
    this._instance,
    this._then,
  );

  final Mutation$ToggleCommentLike$toggleCommentLike _instance;

  final TRes Function(Mutation$ToggleCommentLike$toggleCommentLike) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? likesCount = _undefined,
    Object? likedByMe = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$ToggleCommentLike$toggleCommentLike(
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

class _CopyWithStubImpl$Mutation$ToggleCommentLike$toggleCommentLike<TRes>
    implements CopyWith$Mutation$ToggleCommentLike$toggleCommentLike<TRes> {
  _CopyWithStubImpl$Mutation$ToggleCommentLike$toggleCommentLike(this._res);

  TRes _res;

  call({int? likesCount, bool? likedByMe, String? $__typename}) => _res;
}
