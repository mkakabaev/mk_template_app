import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Query$CredentialsHint {
  Query$CredentialsHint({
    required this.credentialsHint,
    this.$__typename = 'Query',
  });

  factory Query$CredentialsHint.fromJson(Map<String, dynamic> json) {
    final l$credentialsHint = json['credentialsHint'];
    final l$$__typename = json['__typename'];
    return Query$CredentialsHint(
      credentialsHint: Query$CredentialsHint$credentialsHint.fromJson(
        (l$credentialsHint as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$CredentialsHint$credentialsHint credentialsHint;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$credentialsHint = credentialsHint;
    _resultData['credentialsHint'] = l$credentialsHint.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$credentialsHint = credentialsHint;
    final l$$__typename = $__typename;
    return Object.hashAll([l$credentialsHint, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CredentialsHint || runtimeType != other.runtimeType) {
      return false;
    }
    final l$credentialsHint = credentialsHint;
    final lOther$credentialsHint = other.credentialsHint;
    if (l$credentialsHint != lOther$credentialsHint) {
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

extension UtilityExtension$Query$CredentialsHint on Query$CredentialsHint {
  CopyWith$Query$CredentialsHint<Query$CredentialsHint> get copyWith =>
      CopyWith$Query$CredentialsHint(this, (i) => i);
}

abstract class CopyWith$Query$CredentialsHint<TRes> {
  factory CopyWith$Query$CredentialsHint(
    Query$CredentialsHint instance,
    TRes Function(Query$CredentialsHint) then,
  ) = _CopyWithImpl$Query$CredentialsHint;

  factory CopyWith$Query$CredentialsHint.stub(TRes res) =
      _CopyWithStubImpl$Query$CredentialsHint;

  TRes call({
    Query$CredentialsHint$credentialsHint? credentialsHint,
    String? $__typename,
  });
  CopyWith$Query$CredentialsHint$credentialsHint<TRes> get credentialsHint;
}

class _CopyWithImpl$Query$CredentialsHint<TRes>
    implements CopyWith$Query$CredentialsHint<TRes> {
  _CopyWithImpl$Query$CredentialsHint(this._instance, this._then);

  final Query$CredentialsHint _instance;

  final TRes Function(Query$CredentialsHint) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? credentialsHint = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CredentialsHint(
      credentialsHint: credentialsHint == _undefined || credentialsHint == null
          ? _instance.credentialsHint
          : (credentialsHint as Query$CredentialsHint$credentialsHint),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );

  CopyWith$Query$CredentialsHint$credentialsHint<TRes> get credentialsHint {
    final local$credentialsHint = _instance.credentialsHint;
    return CopyWith$Query$CredentialsHint$credentialsHint(
      local$credentialsHint,
      (e) => call(credentialsHint: e),
    );
  }
}

class _CopyWithStubImpl$Query$CredentialsHint<TRes>
    implements CopyWith$Query$CredentialsHint<TRes> {
  _CopyWithStubImpl$Query$CredentialsHint(this._res);

  TRes _res;

  call({
    Query$CredentialsHint$credentialsHint? credentialsHint,
    String? $__typename,
  }) => _res;

  CopyWith$Query$CredentialsHint$credentialsHint<TRes> get credentialsHint =>
      CopyWith$Query$CredentialsHint$credentialsHint.stub(_res);
}

const documentNodeQueryCredentialsHint = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'CredentialsHint'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'credentialsHint'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'username'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'password'),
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
Query$CredentialsHint _parserFn$Query$CredentialsHint(
  Map<String, dynamic> data,
) => Query$CredentialsHint.fromJson(data);
typedef OnQueryComplete$Query$CredentialsHint = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$CredentialsHint?,
);

class Options$Query$CredentialsHint
    extends graphql.QueryOptions<Query$CredentialsHint> {
  Options$Query$CredentialsHint({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CredentialsHint? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$CredentialsHint? onComplete,
    graphql.OnQueryError? onError,
  }) : onCompleteWithParsed = onComplete,
       super(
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
                 data == null ? null : _parserFn$Query$CredentialsHint(data),
               ),
         onError: onError,
         document: documentNodeQueryCredentialsHint,
         parserFn: _parserFn$Query$CredentialsHint,
       );

  final OnQueryComplete$Query$CredentialsHint? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$CredentialsHint
    extends graphql.WatchQueryOptions<Query$CredentialsHint> {
  WatchOptions$Query$CredentialsHint({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$CredentialsHint? typedOptimisticResult,
    graphql.Context? context,
    Duration? pollInterval,
    bool? eagerlyFetchResults,
    bool carryForwardDataOnException = true,
    bool fetchResults = false,
  }) : super(
         operationName: operationName,
         fetchPolicy: fetchPolicy,
         errorPolicy: errorPolicy,
         cacheRereadPolicy: cacheRereadPolicy,
         optimisticResult: optimisticResult ?? typedOptimisticResult?.toJson(),
         context: context,
         document: documentNodeQueryCredentialsHint,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$CredentialsHint,
       );
}

class FetchMoreOptions$Query$CredentialsHint extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$CredentialsHint({
    required graphql.UpdateQuery updateQuery,
  }) : super(
         updateQuery: updateQuery,
         document: documentNodeQueryCredentialsHint,
       );
}

extension ClientExtension$Query$CredentialsHint on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$CredentialsHint>> query$CredentialsHint([
    Options$Query$CredentialsHint? options,
  ]) async => await this.query(options ?? Options$Query$CredentialsHint());

  graphql.ObservableQuery<Query$CredentialsHint> watchQuery$CredentialsHint([
    WatchOptions$Query$CredentialsHint? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$CredentialsHint());

  void writeQuery$CredentialsHint({
    required Query$CredentialsHint data,
    bool broadcast = true,
  }) => this.writeQuery(
    graphql.Request(
      operation: graphql.Operation(document: documentNodeQueryCredentialsHint),
    ),
    data: data.toJson(),
    broadcast: broadcast,
  );

  Query$CredentialsHint? readQuery$CredentialsHint({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(
          document: documentNodeQueryCredentialsHint,
        ),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$CredentialsHint.fromJson(result);
  }
}

class Query$CredentialsHint$credentialsHint {
  Query$CredentialsHint$credentialsHint({
    required this.username,
    required this.password,
    this.$__typename = 'CredentialsHint',
  });

  factory Query$CredentialsHint$credentialsHint.fromJson(
    Map<String, dynamic> json,
  ) {
    final l$username = json['username'];
    final l$password = json['password'];
    final l$$__typename = json['__typename'];
    return Query$CredentialsHint$credentialsHint(
      username: (l$username as String),
      password: (l$password as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String username;

  final String password;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$username = username;
    _resultData['username'] = l$username;
    final l$password = password;
    _resultData['password'] = l$password;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$username = username;
    final l$password = password;
    final l$$__typename = $__typename;
    return Object.hashAll([l$username, l$password, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$CredentialsHint$credentialsHint ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$username = username;
    final lOther$username = other.username;
    if (l$username != lOther$username) {
      return false;
    }
    final l$password = password;
    final lOther$password = other.password;
    if (l$password != lOther$password) {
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

extension UtilityExtension$Query$CredentialsHint$credentialsHint
    on Query$CredentialsHint$credentialsHint {
  CopyWith$Query$CredentialsHint$credentialsHint<
    Query$CredentialsHint$credentialsHint
  >
  get copyWith =>
      CopyWith$Query$CredentialsHint$credentialsHint(this, (i) => i);
}

abstract class CopyWith$Query$CredentialsHint$credentialsHint<TRes> {
  factory CopyWith$Query$CredentialsHint$credentialsHint(
    Query$CredentialsHint$credentialsHint instance,
    TRes Function(Query$CredentialsHint$credentialsHint) then,
  ) = _CopyWithImpl$Query$CredentialsHint$credentialsHint;

  factory CopyWith$Query$CredentialsHint$credentialsHint.stub(TRes res) =
      _CopyWithStubImpl$Query$CredentialsHint$credentialsHint;

  TRes call({String? username, String? password, String? $__typename});
}

class _CopyWithImpl$Query$CredentialsHint$credentialsHint<TRes>
    implements CopyWith$Query$CredentialsHint$credentialsHint<TRes> {
  _CopyWithImpl$Query$CredentialsHint$credentialsHint(
    this._instance,
    this._then,
  );

  final Query$CredentialsHint$credentialsHint _instance;

  final TRes Function(Query$CredentialsHint$credentialsHint) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? username = _undefined,
    Object? password = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$CredentialsHint$credentialsHint(
      username: username == _undefined || username == null
          ? _instance.username
          : (username as String),
      password: password == _undefined || password == null
          ? _instance.password
          : (password as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$CredentialsHint$credentialsHint<TRes>
    implements CopyWith$Query$CredentialsHint$credentialsHint<TRes> {
  _CopyWithStubImpl$Query$CredentialsHint$credentialsHint(this._res);

  TRes _res;

  call({String? username, String? password, String? $__typename}) => _res;
}
