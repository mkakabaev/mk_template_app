import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Variables$Query$PostComments {
  factory Variables$Query$PostComments({required String postId}) =>
      Variables$Query$PostComments._({r'postId': postId});

  Variables$Query$PostComments._(this._$data);

  factory Variables$Query$PostComments.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$postId = data['postId'];
    result$data['postId'] = (l$postId as String);
    return Variables$Query$PostComments._(result$data);
  }

  Map<String, dynamic> _$data;

  String get postId => (_$data['postId'] as String);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$postId = postId;
    result$data['postId'] = l$postId;
    return result$data;
  }

  CopyWith$Variables$Query$PostComments<Variables$Query$PostComments>
  get copyWith => CopyWith$Variables$Query$PostComments(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$PostComments ||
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

abstract class CopyWith$Variables$Query$PostComments<TRes> {
  factory CopyWith$Variables$Query$PostComments(
    Variables$Query$PostComments instance,
    TRes Function(Variables$Query$PostComments) then,
  ) = _CopyWithImpl$Variables$Query$PostComments;

  factory CopyWith$Variables$Query$PostComments.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$PostComments;

  TRes call({String? postId});
}

class _CopyWithImpl$Variables$Query$PostComments<TRes>
    implements CopyWith$Variables$Query$PostComments<TRes> {
  _CopyWithImpl$Variables$Query$PostComments(this._instance, this._then);

  final Variables$Query$PostComments _instance;

  final TRes Function(Variables$Query$PostComments) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? postId = _undefined}) => _then(
    Variables$Query$PostComments._({
      ..._instance._$data,
      if (postId != _undefined && postId != null) 'postId': (postId as String),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$PostComments<TRes>
    implements CopyWith$Variables$Query$PostComments<TRes> {
  _CopyWithStubImpl$Variables$Query$PostComments(this._res);

  TRes _res;

  call({String? postId}) => _res;
}

class Query$PostComments {
  Query$PostComments({required this.postComments, this.$__typename = 'Query'});

  factory Query$PostComments.fromJson(Map<String, dynamic> json) {
    final l$postComments = json['postComments'];
    final l$$__typename = json['__typename'];
    return Query$PostComments(
      postComments: Query$PostComments$postComments.fromJson(
        (l$postComments as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$PostComments$postComments postComments;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$postComments = postComments;
    _resultData['postComments'] = l$postComments.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$postComments = postComments;
    final l$$__typename = $__typename;
    return Object.hashAll([l$postComments, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PostComments || runtimeType != other.runtimeType) {
      return false;
    }
    final l$postComments = postComments;
    final lOther$postComments = other.postComments;
    if (l$postComments != lOther$postComments) {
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

extension UtilityExtension$Query$PostComments on Query$PostComments {
  CopyWith$Query$PostComments<Query$PostComments> get copyWith =>
      CopyWith$Query$PostComments(this, (i) => i);
}

abstract class CopyWith$Query$PostComments<TRes> {
  factory CopyWith$Query$PostComments(
    Query$PostComments instance,
    TRes Function(Query$PostComments) then,
  ) = _CopyWithImpl$Query$PostComments;

  factory CopyWith$Query$PostComments.stub(TRes res) =
      _CopyWithStubImpl$Query$PostComments;

  TRes call({
    Query$PostComments$postComments? postComments,
    String? $__typename,
  });
  CopyWith$Query$PostComments$postComments<TRes> get postComments;
}

class _CopyWithImpl$Query$PostComments<TRes>
    implements CopyWith$Query$PostComments<TRes> {
  _CopyWithImpl$Query$PostComments(this._instance, this._then);

  final Query$PostComments _instance;

  final TRes Function(Query$PostComments) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? postComments = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PostComments(
      postComments: postComments == _undefined || postComments == null
          ? _instance.postComments
          : (postComments as Query$PostComments$postComments),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$PostComments$postComments<TRes> get postComments {
    final local$postComments = _instance.postComments;
    return CopyWith$Query$PostComments$postComments(
      local$postComments,
      (e) => call(postComments: e),
    );
  }
}

class _CopyWithStubImpl$Query$PostComments<TRes>
    implements CopyWith$Query$PostComments<TRes> {
  _CopyWithStubImpl$Query$PostComments(this._res);

  TRes _res;

  call({Query$PostComments$postComments? postComments, String? $__typename}) =>
      _res;

  CopyWith$Query$PostComments$postComments<TRes> get postComments =>
      CopyWith$Query$PostComments$postComments.stub(_res);
}

const documentNodeQueryPostComments = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'PostComments'),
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
            name: NameNode(value: 'postComments'),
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
                  name: NameNode(value: 'comments'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: SelectionSetNode(
                    selections: [
                      FieldNode(
                        name: NameNode(value: 'id'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'body'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'postId'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'userId'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'username'),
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
Query$PostComments _parserFn$Query$PostComments(Map<String, dynamic> data) =>
    Query$PostComments.fromJson(data);
typedef OnQueryComplete$Query$PostComments = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$PostComments?,
);

class Options$Query$PostComments
    extends graphql.QueryOptions<Query$PostComments> {
  Options$Query$PostComments({
    String? operationName,
    required Variables$Query$PostComments variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PostComments? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$PostComments? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
         variables: variables.toJson(),
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         pollInterval: pollInterval,
         context: context,
         onComplete: onComplete == null
             ? null
             : (data) => onComplete(
                 data,
                 data == null ? null : _parserFn$Query$PostComments(data),
               ),
         onError: onError,
         document: documentNodeQueryPostComments,
         parserFn: _parserFn$Query$PostComments,
       );

  final OnQueryComplete$Query$PostComments? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$PostComments
    extends graphql.WatchQueryOptions<Query$PostComments> {
  WatchOptions$Query$PostComments({
    String? operationName,
    required Variables$Query$PostComments variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$PostComments? typedOptimisticResult,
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
         document: documentNodeQueryPostComments,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$PostComments,
       );
}

class FetchMoreOptions$Query$PostComments extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$PostComments({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$PostComments variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryPostComments,
       );
}

extension ClientExtension$Query$PostComments on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$PostComments>> query$PostComments(
    Options$Query$PostComments options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$PostComments> watchQuery$PostComments(
    WatchOptions$Query$PostComments options,
  ) => this.watchQuery(options);

  void writeQuery$PostComments({
    required Query$PostComments data,
    required Variables$Query$PostComments variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryPostComments),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$PostComments? readQuery$PostComments({
    required Variables$Query$PostComments variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryPostComments),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$PostComments.fromJson(result);
  }
}

class Query$PostComments$postComments {
  Query$PostComments$postComments({
    required this.comments,
    this.$__typename = 'Comments',
  });

  factory Query$PostComments$postComments.fromJson(Map<String, dynamic> json) {
    final l$comments = json['comments'];
    final l$$__typename = json['__typename'];
    return Query$PostComments$postComments(
      comments: (l$comments as List<dynamic>)
          .map(
            (e) => Query$PostComments$postComments$comments.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$PostComments$postComments$comments> comments;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$comments = comments;
    _resultData['comments'] = l$comments.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$comments = comments;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$comments.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$PostComments$postComments ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$comments = comments;
    final lOther$comments = other.comments;
    if (l$comments.length != lOther$comments.length) {
      return false;
    }
    for (int i = 0; i < l$comments.length; i++) {
      final l$comments$entry = l$comments[i];
      final lOther$comments$entry = lOther$comments[i];
      if (l$comments$entry != lOther$comments$entry) {
        return false;
      }
    }
    final l$$__typename = $__typename;
    final lOther$$__typename = other.$__typename;
    if (l$$__typename != lOther$$__typename) {
      return false;
    }
    return true;
  }
}

extension UtilityExtension$Query$PostComments$postComments
    on Query$PostComments$postComments {
  CopyWith$Query$PostComments$postComments<Query$PostComments$postComments>
  get copyWith => CopyWith$Query$PostComments$postComments(this, (i) => i);
}

abstract class CopyWith$Query$PostComments$postComments<TRes> {
  factory CopyWith$Query$PostComments$postComments(
    Query$PostComments$postComments instance,
    TRes Function(Query$PostComments$postComments) then,
  ) = _CopyWithImpl$Query$PostComments$postComments;

  factory CopyWith$Query$PostComments$postComments.stub(TRes res) =
      _CopyWithStubImpl$Query$PostComments$postComments;

  TRes call({
    List<Query$PostComments$postComments$comments>? comments,
    String? $__typename,
  });
  TRes comments(
    Iterable<Query$PostComments$postComments$comments> Function(
      Iterable<
        CopyWith$Query$PostComments$postComments$comments<
          Query$PostComments$postComments$comments
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$PostComments$postComments<TRes>
    implements CopyWith$Query$PostComments$postComments<TRes> {
  _CopyWithImpl$Query$PostComments$postComments(this._instance, this._then);

  final Query$PostComments$postComments _instance;

  final TRes Function(Query$PostComments$postComments) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? comments = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PostComments$postComments(
      comments: comments == _undefined || comments == null
          ? _instance.comments
          : (comments as List<Query$PostComments$postComments$comments>),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  TRes comments(
    Iterable<Query$PostComments$postComments$comments> Function(
      Iterable<
        CopyWith$Query$PostComments$postComments$comments<
          Query$PostComments$postComments$comments
        >
      >,
    )
    _fn,
  ) => call(
    comments: _fn(
      _instance.comments.map(
        (e) => CopyWith$Query$PostComments$postComments$comments(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$PostComments$postComments<TRes>
    implements CopyWith$Query$PostComments$postComments<TRes> {
  _CopyWithStubImpl$Query$PostComments$postComments(this._res);

  TRes _res;

  call({
    List<Query$PostComments$postComments$comments>? comments,
    String? $__typename,
  }) => _res;

  comments(_fn) => _res;
}

class Query$PostComments$postComments$comments {
  Query$PostComments$postComments$comments({
    required this.id,
    required this.body,
    required this.postId,
    required this.userId,
    required this.username,
    required this.likesCount,
    required this.likedByMe,
    this.$__typename = 'Comment',
  });

  factory Query$PostComments$postComments$comments.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$id = json['id'];
    final l$body = json['body'];
    final l$postId = json['postId'];
    final l$userId = json['userId'];
    final l$username = json['username'];
    final l$likesCount = json['likesCount'];
    final l$likedByMe = json['likedByMe'];
    final l$$__typename = json['__typename'];
    return Query$PostComments$postComments$comments(
      id: (l$id as String),
      body: (l$body as String),
      postId: (l$postId as String),
      userId: (l$userId as String),
      username: (l$username as String),
      likesCount: (l$likesCount as int),
      likedByMe: (l$likedByMe as bool),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String body;

  final String postId;

  final String userId;

  final String username;

  final int likesCount;

  final bool likedByMe;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$body = body;
    _resultData['body'] = l$body;
    final l$postId = postId;
    _resultData['postId'] = l$postId;
    final l$userId = userId;
    _resultData['userId'] = l$userId;
    final l$username = username;
    _resultData['username'] = l$username;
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
    final l$id = id;
    final l$body = body;
    final l$postId = postId;
    final l$userId = userId;
    final l$username = username;
    final l$likesCount = likesCount;
    final l$likedByMe = likedByMe;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$body,
      l$postId,
      l$userId,
      l$username,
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
    if (other is! Query$PostComments$postComments$comments ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$body = body;
    final lOther$body = other.body;
    if (l$body != lOther$body) {
      return false;
    }
    final l$postId = postId;
    final lOther$postId = other.postId;
    if (l$postId != lOther$postId) {
      return false;
    }
    final l$userId = userId;
    final lOther$userId = other.userId;
    if (l$userId != lOther$userId) {
      return false;
    }
    final l$username = username;
    final lOther$username = other.username;
    if (l$username != lOther$username) {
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

extension UtilityExtension$Query$PostComments$postComments$comments
    on Query$PostComments$postComments$comments {
  CopyWith$Query$PostComments$postComments$comments<
    Query$PostComments$postComments$comments
  >
  get copyWith =>
      CopyWith$Query$PostComments$postComments$comments(this, (i) => i);
}

abstract class CopyWith$Query$PostComments$postComments$comments<TRes> {
  factory CopyWith$Query$PostComments$postComments$comments(
    Query$PostComments$postComments$comments instance,
    TRes Function(Query$PostComments$postComments$comments) then,
  ) = _CopyWithImpl$Query$PostComments$postComments$comments;

  factory CopyWith$Query$PostComments$postComments$comments.stub(TRes res) =
      _CopyWithStubImpl$Query$PostComments$postComments$comments;

  TRes call({
    String? id,
    String? body,
    String? postId,
    String? userId,
    String? username,
    int? likesCount,
    bool? likedByMe,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$PostComments$postComments$comments<TRes>
    implements CopyWith$Query$PostComments$postComments$comments<TRes> {
  _CopyWithImpl$Query$PostComments$postComments$comments(
    this._instance,
    this._then,
  );

  final Query$PostComments$postComments$comments _instance;

  final TRes Function(Query$PostComments$postComments$comments) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? body = _undefined,
    Object? postId = _undefined,
    Object? userId = _undefined,
    Object? username = _undefined,
    Object? likesCount = _undefined,
    Object? likedByMe = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$PostComments$postComments$comments(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      body: body == _undefined || body == null
          ? _instance.body
          : (body as String),
      postId: postId == _undefined || postId == null
          ? _instance.postId
          : (postId as String),
      userId: userId == _undefined || userId == null
          ? _instance.userId
          : (userId as String),
      username: username == _undefined || username == null
          ? _instance.username
          : (username as String),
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

class _CopyWithStubImpl$Query$PostComments$postComments$comments<TRes>
    implements CopyWith$Query$PostComments$postComments$comments<TRes> {
  _CopyWithStubImpl$Query$PostComments$postComments$comments(this._res);

  TRes _res;

  call({
    String? id,
    String? body,
    String? postId,
    String? userId,
    String? username,
    int? likesCount,
    bool? likedByMe,
    String? $__typename,
  }) => _res;
}
