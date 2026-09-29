import 'dart:async';

import 'package:app/services/backend_client/api_client/graphql/scalars.dart';
import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Variables$Query$UserPosts {
  factory Variables$Query$UserPosts({required String userId, int? limit}) =>
      Variables$Query$UserPosts._({
        r'userId': userId,
        if (limit != null) r'limit': limit,
      });

  Variables$Query$UserPosts._(this._$data);

  factory Variables$Query$UserPosts.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$userId = data['userId'];
    result$data['userId'] = (l$userId as String);
    if (data.containsKey('limit')) {
      final l$limit = data['limit'];
      result$data['limit'] = (l$limit as int?);
    }
    return Variables$Query$UserPosts._(result$data);
  }

  Map<String, dynamic> _$data;

  String get userId => (_$data['userId'] as String);

  int? get limit => (_$data['limit'] as int?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$userId = userId;
    result$data['userId'] = l$userId;
    if (_$data.containsKey('limit')) {
      final l$limit = limit;
      result$data['limit'] = l$limit;
    }
    return result$data;
  }

  CopyWith$Variables$Query$UserPosts<Variables$Query$UserPosts> get copyWith =>
      CopyWith$Variables$Query$UserPosts(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Query$UserPosts ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$userId = userId;
    final lOther$userId = other.userId;
    if (l$userId != lOther$userId) {
      return false;
    }
    final l$limit = limit;
    final lOther$limit = other.limit;
    if (_$data.containsKey('limit') != other._$data.containsKey('limit')) {
      return false;
    }
    if (l$limit != lOther$limit) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$userId = userId;
    final l$limit = limit;
    return Object.hashAll([
      l$userId,
      _$data.containsKey('limit') ? l$limit : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Query$UserPosts<TRes> {
  factory CopyWith$Variables$Query$UserPosts(
    Variables$Query$UserPosts instance,
    TRes Function(Variables$Query$UserPosts) then,
  ) = _CopyWithImpl$Variables$Query$UserPosts;

  factory CopyWith$Variables$Query$UserPosts.stub(TRes res) =
      _CopyWithStubImpl$Variables$Query$UserPosts;

  TRes call({String? userId, int? limit});
}

class _CopyWithImpl$Variables$Query$UserPosts<TRes>
    implements CopyWith$Variables$Query$UserPosts<TRes> {
  _CopyWithImpl$Variables$Query$UserPosts(this._instance, this._then);

  final Variables$Query$UserPosts _instance;

  final TRes Function(Variables$Query$UserPosts) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? userId = _undefined, Object? limit = _undefined}) => _then(
    Variables$Query$UserPosts._({
      ..._instance._$data,
      if (userId != _undefined && userId != null) 'userId': (userId as String),
      if (limit != _undefined) 'limit': (limit as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Query$UserPosts<TRes>
    implements CopyWith$Variables$Query$UserPosts<TRes> {
  _CopyWithStubImpl$Variables$Query$UserPosts(this._res);

  TRes _res;

  call({String? userId, int? limit}) => _res;
}

class Query$UserPosts {
  Query$UserPosts({required this.userPosts, this.$__typename = 'Query'});

  factory Query$UserPosts.fromJson(Map<String, dynamic> json) {
    final l$userPosts = json['userPosts'];
    final l$$__typename = json['__typename'];
    return Query$UserPosts(
      userPosts: Query$UserPosts$userPosts.fromJson(
        (l$userPosts as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$UserPosts$userPosts userPosts;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$userPosts = userPosts;
    _resultData['userPosts'] = l$userPosts.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$userPosts = userPosts;
    final l$$__typename = $__typename;
    return Object.hashAll([l$userPosts, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$UserPosts || runtimeType != other.runtimeType) {
      return false;
    }
    final l$userPosts = userPosts;
    final lOther$userPosts = other.userPosts;
    if (l$userPosts != lOther$userPosts) {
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

extension UtilityExtension$Query$UserPosts on Query$UserPosts {
  CopyWith$Query$UserPosts<Query$UserPosts> get copyWith =>
      CopyWith$Query$UserPosts(this, (i) => i);
}

abstract class CopyWith$Query$UserPosts<TRes> {
  factory CopyWith$Query$UserPosts(
    Query$UserPosts instance,
    TRes Function(Query$UserPosts) then,
  ) = _CopyWithImpl$Query$UserPosts;

  factory CopyWith$Query$UserPosts.stub(TRes res) =
      _CopyWithStubImpl$Query$UserPosts;

  TRes call({Query$UserPosts$userPosts? userPosts, String? $__typename});
  CopyWith$Query$UserPosts$userPosts<TRes> get userPosts;
}

class _CopyWithImpl$Query$UserPosts<TRes>
    implements CopyWith$Query$UserPosts<TRes> {
  _CopyWithImpl$Query$UserPosts(this._instance, this._then);

  final Query$UserPosts _instance;

  final TRes Function(Query$UserPosts) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? userPosts = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$UserPosts(
      userPosts: userPosts == _undefined || userPosts == null
          ? _instance.userPosts
          : (userPosts as Query$UserPosts$userPosts),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$UserPosts$userPosts<TRes> get userPosts {
    final local$userPosts = _instance.userPosts;
    return CopyWith$Query$UserPosts$userPosts(
      local$userPosts,
      (e) => call(userPosts: e),
    );
  }
}

class _CopyWithStubImpl$Query$UserPosts<TRes>
    implements CopyWith$Query$UserPosts<TRes> {
  _CopyWithStubImpl$Query$UserPosts(this._res);

  TRes _res;

  call({Query$UserPosts$userPosts? userPosts, String? $__typename}) => _res;

  CopyWith$Query$UserPosts$userPosts<TRes> get userPosts =>
      CopyWith$Query$UserPosts$userPosts.stub(_res);
}

const documentNodeQueryUserPosts = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'UserPosts'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'userId')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'limit')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'userPosts'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'userId'),
                value: VariableNode(name: NameNode(value: 'userId')),
              ),
              ArgumentNode(
                name: NameNode(value: 'limit'),
                value: VariableNode(name: NameNode(value: 'limit')),
              ),
            ],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'posts'),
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
                        name: NameNode(value: 'title'),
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
                        name: NameNode(value: 'userId'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'tags'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'commentsCount'),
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
                        name: NameNode(value: 'createdAt'),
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
Query$UserPosts _parserFn$Query$UserPosts(Map<String, dynamic> data) =>
    Query$UserPosts.fromJson(data);
typedef OnQueryComplete$Query$UserPosts = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$UserPosts?,
);

class Options$Query$UserPosts extends graphql.QueryOptions<Query$UserPosts> {
  Options$Query$UserPosts({
    String? operationName,
    required Variables$Query$UserPosts variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$UserPosts? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$UserPosts? onComplete,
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
                 data == null ? null : _parserFn$Query$UserPosts(data),
               ),
         onError: onError,
         document: documentNodeQueryUserPosts,
         parserFn: _parserFn$Query$UserPosts,
       );

  final OnQueryComplete$Query$UserPosts? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$UserPosts
    extends graphql.WatchQueryOptions<Query$UserPosts> {
  WatchOptions$Query$UserPosts({
    String? operationName,
    required Variables$Query$UserPosts variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$UserPosts? typedOptimisticResult,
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
         document: documentNodeQueryUserPosts,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$UserPosts,
       );
}

class FetchMoreOptions$Query$UserPosts extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$UserPosts({
    required graphql.UpdateQuery updateQuery,
    required Variables$Query$UserPosts variables,
  }) : super(
         updateQuery: updateQuery,
         variables: variables.toJson(),
         document: documentNodeQueryUserPosts,
       );
}

extension ClientExtension$Query$UserPosts on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$UserPosts>> query$UserPosts(
    Options$Query$UserPosts options,
  ) async => await this.query(options);

  graphql.ObservableQuery<Query$UserPosts> watchQuery$UserPosts(
    WatchOptions$Query$UserPosts options,
  ) => this.watchQuery(options);

  void writeQuery$UserPosts({
    required Query$UserPosts data,
    required Variables$Query$UserPosts variables,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryUserPosts),
      variables: variables.toJson(),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$UserPosts? readQuery$UserPosts({
    required Variables$Query$UserPosts variables,
    bool optimistic = true,
  }) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryUserPosts),
        variables: variables.toJson(),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$UserPosts.fromJson(result);
  }
}

class Query$UserPosts$userPosts {
  Query$UserPosts$userPosts({required this.posts, this.$__typename = 'Posts'});

  factory Query$UserPosts$userPosts.fromJson(Map<String, dynamic> json) {
    final l$posts = json['posts'];
    final l$$__typename = json['__typename'];
    return Query$UserPosts$userPosts(
      posts: (l$posts as List<dynamic>)
          .map(
            (e) => Query$UserPosts$userPosts$posts.fromJson(
              (e as Map<String, dynamic>),
            ),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$UserPosts$userPosts$posts> posts;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$posts = posts;
    _resultData['posts'] = l$posts.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$posts = posts;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$posts.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$UserPosts$userPosts ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$posts = posts;
    final lOther$posts = other.posts;
    if (l$posts.length != lOther$posts.length) {
      return false;
    }
    for (int i = 0; i < l$posts.length; i++) {
      final l$posts$entry = l$posts[i];
      final lOther$posts$entry = lOther$posts[i];
      if (l$posts$entry != lOther$posts$entry) {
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

extension UtilityExtension$Query$UserPosts$userPosts
    on Query$UserPosts$userPosts {
  CopyWith$Query$UserPosts$userPosts<Query$UserPosts$userPosts> get copyWith =>
      CopyWith$Query$UserPosts$userPosts(this, (i) => i);
}

abstract class CopyWith$Query$UserPosts$userPosts<TRes> {
  factory CopyWith$Query$UserPosts$userPosts(
    Query$UserPosts$userPosts instance,
    TRes Function(Query$UserPosts$userPosts) then,
  ) = _CopyWithImpl$Query$UserPosts$userPosts;

  factory CopyWith$Query$UserPosts$userPosts.stub(TRes res) =
      _CopyWithStubImpl$Query$UserPosts$userPosts;

  TRes call({
    List<Query$UserPosts$userPosts$posts>? posts,
    String? $__typename,
  });
  TRes posts(
    Iterable<Query$UserPosts$userPosts$posts> Function(
      Iterable<
        CopyWith$Query$UserPosts$userPosts$posts<
          Query$UserPosts$userPosts$posts
        >
      >,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$UserPosts$userPosts<TRes>
    implements CopyWith$Query$UserPosts$userPosts<TRes> {
  _CopyWithImpl$Query$UserPosts$userPosts(this._instance, this._then);

  final Query$UserPosts$userPosts _instance;

  final TRes Function(Query$UserPosts$userPosts) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? posts = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$UserPosts$userPosts(
          posts: posts == _undefined || posts == null
              ? _instance.posts
              : (posts as List<Query$UserPosts$userPosts$posts>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes posts(
    Iterable<Query$UserPosts$userPosts$posts> Function(
      Iterable<
        CopyWith$Query$UserPosts$userPosts$posts<
          Query$UserPosts$userPosts$posts
        >
      >,
    )
    _fn,
  ) => call(
    posts: _fn(
      _instance.posts.map(
        (e) => CopyWith$Query$UserPosts$userPosts$posts(e, (i) => i),
      ),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$UserPosts$userPosts<TRes>
    implements CopyWith$Query$UserPosts$userPosts<TRes> {
  _CopyWithStubImpl$Query$UserPosts$userPosts(this._res);

  TRes _res;

  call({List<Query$UserPosts$userPosts$posts>? posts, String? $__typename}) =>
      _res;

  posts(_fn) => _res;
}

class Query$UserPosts$userPosts$posts {
  Query$UserPosts$userPosts$posts({
    required this.id,
    required this.title,
    required this.body,
    required this.userId,
    required this.tags,
    required this.commentsCount,
    required this.likesCount,
    required this.likedByMe,
    required this.createdAt,
    this.$__typename = 'Post',
  });

  factory Query$UserPosts$userPosts$posts.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$title = json['title'];
    final l$body = json['body'];
    final l$userId = json['userId'];
    final l$tags = json['tags'];
    final l$commentsCount = json['commentsCount'];
    final l$likesCount = json['likesCount'];
    final l$likedByMe = json['likedByMe'];
    final l$createdAt = json['createdAt'];
    final l$$__typename = json['__typename'];
    return Query$UserPosts$userPosts$posts(
      id: (l$id as String),
      title: (l$title as String),
      body: (l$body as String),
      userId: (l$userId as String),
      tags: (l$tags as List<dynamic>).map((e) => (e as String)).toList(),
      commentsCount: (l$commentsCount as int),
      likesCount: (l$likesCount as int),
      likedByMe: (l$likedByMe as bool),
      createdAt: dateTimeFromJson(l$createdAt),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String title;

  final String body;

  final String userId;

  final List<String> tags;

  final int commentsCount;

  final int likesCount;

  final bool likedByMe;

  final DateTime createdAt;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$title = title;
    _resultData['title'] = l$title;
    final l$body = body;
    _resultData['body'] = l$body;
    final l$userId = userId;
    _resultData['userId'] = l$userId;
    final l$tags = tags;
    _resultData['tags'] = l$tags.map((e) => e).toList();
    final l$commentsCount = commentsCount;
    _resultData['commentsCount'] = l$commentsCount;
    final l$likesCount = likesCount;
    _resultData['likesCount'] = l$likesCount;
    final l$likedByMe = likedByMe;
    _resultData['likedByMe'] = l$likedByMe;
    final l$createdAt = createdAt;
    _resultData['createdAt'] = dateTimeToJson(l$createdAt);
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$title = title;
    final l$body = body;
    final l$userId = userId;
    final l$tags = tags;
    final l$commentsCount = commentsCount;
    final l$likesCount = likesCount;
    final l$likedByMe = likedByMe;
    final l$createdAt = createdAt;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$title,
      l$body,
      l$userId,
      Object.hashAll(l$tags.map((v) => v)),
      l$commentsCount,
      l$likesCount,
      l$likedByMe,
      l$createdAt,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$UserPosts$userPosts$posts ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$title = title;
    final lOther$title = other.title;
    if (l$title != lOther$title) {
      return false;
    }
    final l$body = body;
    final lOther$body = other.body;
    if (l$body != lOther$body) {
      return false;
    }
    final l$userId = userId;
    final lOther$userId = other.userId;
    if (l$userId != lOther$userId) {
      return false;
    }
    final l$tags = tags;
    final lOther$tags = other.tags;
    if (l$tags.length != lOther$tags.length) {
      return false;
    }
    for (int i = 0; i < l$tags.length; i++) {
      final l$tags$entry = l$tags[i];
      final lOther$tags$entry = lOther$tags[i];
      if (l$tags$entry != lOther$tags$entry) {
        return false;
      }
    }
    final l$commentsCount = commentsCount;
    final lOther$commentsCount = other.commentsCount;
    if (l$commentsCount != lOther$commentsCount) {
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
    final l$createdAt = createdAt;
    final lOther$createdAt = other.createdAt;
    if (l$createdAt != lOther$createdAt) {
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

extension UtilityExtension$Query$UserPosts$userPosts$posts
    on Query$UserPosts$userPosts$posts {
  CopyWith$Query$UserPosts$userPosts$posts<Query$UserPosts$userPosts$posts>
  get copyWith => CopyWith$Query$UserPosts$userPosts$posts(this, (i) => i);
}

abstract class CopyWith$Query$UserPosts$userPosts$posts<TRes> {
  factory CopyWith$Query$UserPosts$userPosts$posts(
    Query$UserPosts$userPosts$posts instance,
    TRes Function(Query$UserPosts$userPosts$posts) then,
  ) = _CopyWithImpl$Query$UserPosts$userPosts$posts;

  factory CopyWith$Query$UserPosts$userPosts$posts.stub(TRes res) =
      _CopyWithStubImpl$Query$UserPosts$userPosts$posts;

  TRes call({
    String? id,
    String? title,
    String? body,
    String? userId,
    List<String>? tags,
    int? commentsCount,
    int? likesCount,
    bool? likedByMe,
    DateTime? createdAt,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$UserPosts$userPosts$posts<TRes>
    implements CopyWith$Query$UserPosts$userPosts$posts<TRes> {
  _CopyWithImpl$Query$UserPosts$userPosts$posts(this._instance, this._then);

  final Query$UserPosts$userPosts$posts _instance;

  final TRes Function(Query$UserPosts$userPosts$posts) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? title = _undefined,
    Object? body = _undefined,
    Object? userId = _undefined,
    Object? tags = _undefined,
    Object? commentsCount = _undefined,
    Object? likesCount = _undefined,
    Object? likedByMe = _undefined,
    Object? createdAt = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$UserPosts$userPosts$posts(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      title: title == _undefined || title == null
          ? _instance.title
          : (title as String),
      body: body == _undefined || body == null
          ? _instance.body
          : (body as String),
      userId: userId == _undefined || userId == null
          ? _instance.userId
          : (userId as String),
      tags: tags == _undefined || tags == null
          ? _instance.tags
          : (tags as List<String>),
      commentsCount: commentsCount == _undefined || commentsCount == null
          ? _instance.commentsCount
          : (commentsCount as int),
      likesCount: likesCount == _undefined || likesCount == null
          ? _instance.likesCount
          : (likesCount as int),
      likedByMe: likedByMe == _undefined || likedByMe == null
          ? _instance.likedByMe
          : (likedByMe as bool),
      createdAt: createdAt == _undefined || createdAt == null
          ? _instance.createdAt
          : (createdAt as DateTime),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$UserPosts$userPosts$posts<TRes>
    implements CopyWith$Query$UserPosts$userPosts$posts<TRes> {
  _CopyWithStubImpl$Query$UserPosts$userPosts$posts(this._res);

  TRes _res;

  call({
    String? id,
    String? title,
    String? body,
    String? userId,
    List<String>? tags,
    int? commentsCount,
    int? likesCount,
    bool? likedByMe,
    DateTime? createdAt,
    String? $__typename,
  }) => _res;
}
