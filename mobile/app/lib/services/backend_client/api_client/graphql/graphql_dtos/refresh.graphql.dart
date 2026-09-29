import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Variables$Mutation$Refresh {
  factory Variables$Mutation$Refresh({
    required String refreshToken,
    int? expiresInSeconds,
  }) => Variables$Mutation$Refresh._({
    r'refreshToken': refreshToken,
    if (expiresInSeconds != null) r'expiresInSeconds': expiresInSeconds,
  });

  Variables$Mutation$Refresh._(this._$data);

  factory Variables$Mutation$Refresh.fromJson(Map<String, dynamic> data) {
    final result$data = <String, dynamic>{};
    final l$refreshToken = data['refreshToken'];
    result$data['refreshToken'] = (l$refreshToken as String);
    if (data.containsKey('expiresInSeconds')) {
      final l$expiresInSeconds = data['expiresInSeconds'];
      result$data['expiresInSeconds'] = (l$expiresInSeconds as int?);
    }
    return Variables$Mutation$Refresh._(result$data);
  }

  Map<String, dynamic> _$data;

  String get refreshToken => (_$data['refreshToken'] as String);

  int? get expiresInSeconds => (_$data['expiresInSeconds'] as int?);

  Map<String, dynamic> toJson() {
    final result$data = <String, dynamic>{};
    final l$refreshToken = refreshToken;
    result$data['refreshToken'] = l$refreshToken;
    if (_$data.containsKey('expiresInSeconds')) {
      final l$expiresInSeconds = expiresInSeconds;
      result$data['expiresInSeconds'] = l$expiresInSeconds;
    }
    return result$data;
  }

  CopyWith$Variables$Mutation$Refresh<Variables$Mutation$Refresh>
  get copyWith => CopyWith$Variables$Mutation$Refresh(this, (i) => i);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Variables$Mutation$Refresh ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$refreshToken = refreshToken;
    final lOther$refreshToken = other.refreshToken;
    if (l$refreshToken != lOther$refreshToken) {
      return false;
    }
    final l$expiresInSeconds = expiresInSeconds;
    final lOther$expiresInSeconds = other.expiresInSeconds;
    if (_$data.containsKey('expiresInSeconds') !=
        other._$data.containsKey('expiresInSeconds')) {
      return false;
    }
    if (l$expiresInSeconds != lOther$expiresInSeconds) {
      return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final l$refreshToken = refreshToken;
    final l$expiresInSeconds = expiresInSeconds;
    return Object.hashAll([
      l$refreshToken,
      _$data.containsKey('expiresInSeconds') ? l$expiresInSeconds : const {},
    ]);
  }
}

abstract class CopyWith$Variables$Mutation$Refresh<TRes> {
  factory CopyWith$Variables$Mutation$Refresh(
    Variables$Mutation$Refresh instance,
    TRes Function(Variables$Mutation$Refresh) then,
  ) = _CopyWithImpl$Variables$Mutation$Refresh;

  factory CopyWith$Variables$Mutation$Refresh.stub(TRes res) =
      _CopyWithStubImpl$Variables$Mutation$Refresh;

  TRes call({String? refreshToken, int? expiresInSeconds});
}

class _CopyWithImpl$Variables$Mutation$Refresh<TRes>
    implements CopyWith$Variables$Mutation$Refresh<TRes> {
  _CopyWithImpl$Variables$Mutation$Refresh(this._instance, this._then);

  final Variables$Mutation$Refresh _instance;

  final TRes Function(Variables$Mutation$Refresh) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? refreshToken = _undefined,
    Object? expiresInSeconds = _undefined,
  }) => _then(
    Variables$Mutation$Refresh._({
      ..._instance._$data,
      if (refreshToken != _undefined && refreshToken != null)
        'refreshToken': (refreshToken as String),
      if (expiresInSeconds != _undefined)
        'expiresInSeconds': (expiresInSeconds as int?),
    }),
  );
}

class _CopyWithStubImpl$Variables$Mutation$Refresh<TRes>
    implements CopyWith$Variables$Mutation$Refresh<TRes> {
  _CopyWithStubImpl$Variables$Mutation$Refresh(this._res);

  TRes _res;

  call({String? refreshToken, int? expiresInSeconds}) => _res;
}

class Mutation$Refresh {
  Mutation$Refresh({required this.refresh, this.$__typename = 'Mutation'});

  factory Mutation$Refresh.fromJson(Map<String, dynamic> json) {
    final l$refresh = json['refresh'];
    final l$$__typename = json['__typename'];
    return Mutation$Refresh(
      refresh: Mutation$Refresh$refresh.fromJson(
        (l$refresh as Map<String, dynamic>),
      ),
      $__typename: (l$$__typename as String),
    );
  }

  final Mutation$Refresh$refresh refresh;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$refresh = refresh;
    _resultData['refresh'] = l$refresh.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$refresh = refresh;
    final l$$__typename = $__typename;
    return Object.hashAll([l$refresh, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$Refresh || runtimeType != other.runtimeType) {
      return false;
    }
    final l$refresh = refresh;
    final lOther$refresh = other.refresh;
    if (l$refresh != lOther$refresh) {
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

extension UtilityExtension$Mutation$Refresh on Mutation$Refresh {
  CopyWith$Mutation$Refresh<Mutation$Refresh> get copyWith =>
      CopyWith$Mutation$Refresh(this, (i) => i);
}

abstract class CopyWith$Mutation$Refresh<TRes> {
  factory CopyWith$Mutation$Refresh(
    Mutation$Refresh instance,
    TRes Function(Mutation$Refresh) then,
  ) = _CopyWithImpl$Mutation$Refresh;

  factory CopyWith$Mutation$Refresh.stub(TRes res) =
      _CopyWithStubImpl$Mutation$Refresh;

  TRes call({Mutation$Refresh$refresh? refresh, String? $__typename});
  CopyWith$Mutation$Refresh$refresh<TRes> get refresh;
}

class _CopyWithImpl$Mutation$Refresh<TRes>
    implements CopyWith$Mutation$Refresh<TRes> {
  _CopyWithImpl$Mutation$Refresh(this._instance, this._then);

  final Mutation$Refresh _instance;

  final TRes Function(Mutation$Refresh) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? refresh = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Mutation$Refresh(
          refresh: refresh == _undefined || refresh == null
              ? _instance.refresh
              : (refresh as Mutation$Refresh$refresh),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Mutation$Refresh$refresh<TRes> get refresh {
    final local$refresh = _instance.refresh;
    return CopyWith$Mutation$Refresh$refresh(
      local$refresh,
      (e) => call(refresh: e),
    );
  }
}

class _CopyWithStubImpl$Mutation$Refresh<TRes>
    implements CopyWith$Mutation$Refresh<TRes> {
  _CopyWithStubImpl$Mutation$Refresh(this._res);

  TRes _res;

  call({Mutation$Refresh$refresh? refresh, String? $__typename}) => _res;

  CopyWith$Mutation$Refresh$refresh<TRes> get refresh =>
      CopyWith$Mutation$Refresh$refresh.stub(_res);
}

const documentNodeMutationRefresh = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.mutation,
      name: NameNode(value: 'Refresh'),
      variableDefinitions: [
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'refreshToken')),
          type: NamedTypeNode(name: NameNode(value: 'String'), isNonNull: true),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
        VariableDefinitionNode(
          variable: VariableNode(name: NameNode(value: 'expiresInSeconds')),
          type: NamedTypeNode(name: NameNode(value: 'Int'), isNonNull: false),
          defaultValue: DefaultValueNode(value: null),
          directives: [],
        ),
      ],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'refresh'),
            alias: null,
            arguments: [
              ArgumentNode(
                name: NameNode(value: 'refreshToken'),
                value: VariableNode(name: NameNode(value: 'refreshToken')),
              ),
              ArgumentNode(
                name: NameNode(value: 'expiresInSeconds'),
                value: VariableNode(name: NameNode(value: 'expiresInSeconds')),
              ),
            ],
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
                  name: NameNode(value: 'username'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'accessToken'),
                  alias: null,
                  arguments: [],
                  directives: [],
                  selectionSet: null,
                ),
                FieldNode(
                  name: NameNode(value: 'refreshToken'),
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
Mutation$Refresh _parserFn$Mutation$Refresh(Map<String, dynamic> data) =>
    Mutation$Refresh.fromJson(data);
typedef OnMutationCompleted$Mutation$Refresh = FutureOr<void> Function(
  Map<String, dynamic>?,
  Mutation$Refresh?,
);

class Options$Mutation$Refresh
    extends graphql.MutationOptions<Mutation$Refresh> {
  Options$Mutation$Refresh({
    String? operationName,
    required Variables$Mutation$Refresh variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$Refresh? typedOptimisticResult,
    graphql.Context? context,
    OnMutationCompleted$Mutation$Refresh? onCompleted,
    graphql.OnMutationUpdate<Mutation$Refresh>? update,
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
                 data == null ? null : _parserFn$Mutation$Refresh(data),
               ),
         update: update,
         onError: onError,
         document: documentNodeMutationRefresh,
         parserFn: _parserFn$Mutation$Refresh,
       );

  final OnMutationCompleted$Mutation$Refresh? onCompletedWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onCompleted == null
        ? super.properties
        : super.properties.where((property) => property != onCompleted),
    onCompletedWithParsed,
  ];
}

class WatchOptions$Mutation$Refresh
    extends graphql.WatchQueryOptions<Mutation$Refresh> {
  WatchOptions$Mutation$Refresh({
    String? operationName,
    required Variables$Mutation$Refresh variables,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Mutation$Refresh? typedOptimisticResult,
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
         document: documentNodeMutationRefresh,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Mutation$Refresh,
       );
}

extension ClientExtension$Mutation$Refresh on graphql.GraphQLClient {
  Future<graphql.QueryResult<Mutation$Refresh>> mutate$Refresh(
    Options$Mutation$Refresh options,
  ) async => await this.mutate(options);

  graphql.ObservableQuery<Mutation$Refresh> watchMutation$Refresh(
    WatchOptions$Mutation$Refresh options,
  ) => this.watchMutation(options);
}

class Mutation$Refresh$refresh {
  Mutation$Refresh$refresh({
    required this.id,
    required this.username,
    required this.accessToken,
    required this.refreshToken,
    this.$__typename = 'Token',
  });

  factory Mutation$Refresh$refresh.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$username = json['username'];
    final l$accessToken = json['accessToken'];
    final l$refreshToken = json['refreshToken'];
    final l$$__typename = json['__typename'];
    return Mutation$Refresh$refresh(
      id: (l$id as String),
      username: (l$username as String),
      accessToken: (l$accessToken as String),
      refreshToken: (l$refreshToken as String),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String username;

  final String accessToken;

  final String refreshToken;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$username = username;
    _resultData['username'] = l$username;
    final l$accessToken = accessToken;
    _resultData['accessToken'] = l$accessToken;
    final l$refreshToken = refreshToken;
    _resultData['refreshToken'] = l$refreshToken;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$username = username;
    final l$accessToken = accessToken;
    final l$refreshToken = refreshToken;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$username,
      l$accessToken,
      l$refreshToken,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Mutation$Refresh$refresh ||
        runtimeType != other.runtimeType) {
      return false;
    }
    final l$id = id;
    final lOther$id = other.id;
    if (l$id != lOther$id) {
      return false;
    }
    final l$username = username;
    final lOther$username = other.username;
    if (l$username != lOther$username) {
      return false;
    }
    final l$accessToken = accessToken;
    final lOther$accessToken = other.accessToken;
    if (l$accessToken != lOther$accessToken) {
      return false;
    }
    final l$refreshToken = refreshToken;
    final lOther$refreshToken = other.refreshToken;
    if (l$refreshToken != lOther$refreshToken) {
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

extension UtilityExtension$Mutation$Refresh$refresh
    on Mutation$Refresh$refresh {
  CopyWith$Mutation$Refresh$refresh<Mutation$Refresh$refresh> get copyWith =>
      CopyWith$Mutation$Refresh$refresh(this, (i) => i);
}

abstract class CopyWith$Mutation$Refresh$refresh<TRes> {
  factory CopyWith$Mutation$Refresh$refresh(
    Mutation$Refresh$refresh instance,
    TRes Function(Mutation$Refresh$refresh) then,
  ) = _CopyWithImpl$Mutation$Refresh$refresh;

  factory CopyWith$Mutation$Refresh$refresh.stub(TRes res) =
      _CopyWithStubImpl$Mutation$Refresh$refresh;

  TRes call({
    String? id,
    String? username,
    String? accessToken,
    String? refreshToken,
    String? $__typename,
  });
}

class _CopyWithImpl$Mutation$Refresh$refresh<TRes>
    implements CopyWith$Mutation$Refresh$refresh<TRes> {
  _CopyWithImpl$Mutation$Refresh$refresh(this._instance, this._then);

  final Mutation$Refresh$refresh _instance;

  final TRes Function(Mutation$Refresh$refresh) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? username = _undefined,
    Object? accessToken = _undefined,
    Object? refreshToken = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Mutation$Refresh$refresh(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      username: username == _undefined || username == null
          ? _instance.username
          : (username as String),
      accessToken: accessToken == _undefined || accessToken == null
          ? _instance.accessToken
          : (accessToken as String),
      refreshToken: refreshToken == _undefined || refreshToken == null
          ? _instance.refreshToken
          : (refreshToken as String),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Mutation$Refresh$refresh<TRes>
    implements CopyWith$Mutation$Refresh$refresh<TRes> {
  _CopyWithStubImpl$Mutation$Refresh$refresh(this._res);

  TRes _res;

  call({
    String? id,
    String? username,
    String? accessToken,
    String? refreshToken,
    String? $__typename,
  }) => _res;
}
