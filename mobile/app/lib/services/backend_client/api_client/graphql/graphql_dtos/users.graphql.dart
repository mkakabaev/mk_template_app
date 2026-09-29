import 'dart:async';

import 'package:gql/ast.dart';
import 'package:graphql/client.dart' as graphql;

class Query$Users {
  Query$Users({required this.users, this.$__typename = 'Query'});

  factory Query$Users.fromJson(Map<String, dynamic> json) {
    final l$users = json['users'];
    final l$$__typename = json['__typename'];
    return Query$Users(
      users: Query$Users$users.fromJson((l$users as Map<String, dynamic>)),
      $__typename: (l$$__typename as String),
    );
  }

  final Query$Users$users users;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$users = users;
    _resultData['users'] = l$users.toJson();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$users = users;
    final l$$__typename = $__typename;
    return Object.hashAll([l$users, l$$__typename]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Users || runtimeType != other.runtimeType) {
      return false;
    }
    final l$users = users;
    final lOther$users = other.users;
    if (l$users != lOther$users) {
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

extension UtilityExtension$Query$Users on Query$Users {
  CopyWith$Query$Users<Query$Users> get copyWith =>
      CopyWith$Query$Users(this, (i) => i);
}

abstract class CopyWith$Query$Users<TRes> {
  factory CopyWith$Query$Users(
    Query$Users instance,
    TRes Function(Query$Users) then,
  ) = _CopyWithImpl$Query$Users;

  factory CopyWith$Query$Users.stub(TRes res) = _CopyWithStubImpl$Query$Users;

  TRes call({Query$Users$users? users, String? $__typename});
  CopyWith$Query$Users$users<TRes> get users;
}

class _CopyWithImpl$Query$Users<TRes> implements CopyWith$Query$Users<TRes> {
  _CopyWithImpl$Query$Users(this._instance, this._then);

  final Query$Users _instance;

  final TRes Function(Query$Users) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? users = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$Users(
          users: users == _undefined || users == null
              ? _instance.users
              : (users as Query$Users$users),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  CopyWith$Query$Users$users<TRes> get users {
    final local$users = _instance.users;
    return CopyWith$Query$Users$users(local$users, (e) => call(users: e));
  }
}

class _CopyWithStubImpl$Query$Users<TRes>
    implements CopyWith$Query$Users<TRes> {
  _CopyWithStubImpl$Query$Users(this._res);

  TRes _res;

  call({Query$Users$users? users, String? $__typename}) => _res;

  CopyWith$Query$Users$users<TRes> get users =>
      CopyWith$Query$Users$users.stub(_res);
}

const documentNodeQueryUsers = DocumentNode(
  definitions: [
    OperationDefinitionNode(
      type: OperationType.query,
      name: NameNode(value: 'Users'),
      variableDefinitions: [],
      directives: [],
      selectionSet: SelectionSetNode(
        selections: [
          FieldNode(
            name: NameNode(value: 'users'),
            alias: null,
            arguments: [],
            directives: [],
            selectionSet: SelectionSetNode(
              selections: [
                FieldNode(
                  name: NameNode(value: 'users'),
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
                        name: NameNode(value: 'username'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'firstName'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'lastName'),
                        alias: null,
                        arguments: [],
                        directives: [],
                        selectionSet: null,
                      ),
                      FieldNode(
                        name: NameNode(value: 'image'),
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
Query$Users _parserFn$Query$Users(Map<String, dynamic> data) =>
    Query$Users.fromJson(data);
typedef OnQueryComplete$Query$Users = FutureOr<void> Function(
  Map<String, dynamic>?,
  Query$Users?,
);

class Options$Query$Users extends graphql.QueryOptions<Query$Users> {
  Options$Query$Users({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Users? typedOptimisticResult,
    Duration? pollInterval,
    graphql.Context? context,
    OnQueryComplete$Query$Users? onComplete,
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
                 data == null ? null : _parserFn$Query$Users(data),
               ),
         onError: onError,
         document: documentNodeQueryUsers,
         parserFn: _parserFn$Query$Users,
       );

  final OnQueryComplete$Query$Users? onCompleteWithParsed;

  @override
  List<Object?> get properties => [
    ...super.onComplete == null
        ? super.properties
        : super.properties.where((property) => property != onComplete),
    onCompleteWithParsed,
  ];
}

class WatchOptions$Query$Users extends graphql.WatchQueryOptions<Query$Users> {
  WatchOptions$Query$Users({
    String? operationName,
    graphql.FetchPolicy? fetchPolicy,
    graphql.ErrorPolicy? errorPolicy,
    graphql.CacheRereadPolicy? cacheRereadPolicy,
    Object? optimisticResult,
    Query$Users? typedOptimisticResult,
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
         document: documentNodeQueryUsers,
         pollInterval: pollInterval,
         eagerlyFetchResults: eagerlyFetchResults,
         carryForwardDataOnException: carryForwardDataOnException,
         fetchResults: fetchResults,
         parserFn: _parserFn$Query$Users,
       );
}

class FetchMoreOptions$Query$Users extends graphql.FetchMoreOptions {
  FetchMoreOptions$Query$Users({required graphql.UpdateQuery updateQuery})
    : super(updateQuery: updateQuery, document: documentNodeQueryUsers);
}

extension ClientExtension$Query$Users on graphql.GraphQLClient {
  Future<graphql.QueryResult<Query$Users>> query$Users([
    Options$Query$Users? options,
  ]) async => await this.query(options ?? Options$Query$Users());

  graphql.ObservableQuery<Query$Users> watchQuery$Users([
    WatchOptions$Query$Users? options,
  ]) => this.watchQuery(options ?? WatchOptions$Query$Users());

  void writeQuery$Users({required Query$Users data, bool broadcast = true}) =>
      this.writeQuery(
        graphql.Request(
          operation: graphql.Operation(document: documentNodeQueryUsers),
        ),
        data: data.toJson(),
        broadcast: broadcast,
      );

  Query$Users? readQuery$Users({bool optimistic = true}) {
    final result = this.readQuery(
      graphql.Request(
        operation: graphql.Operation(document: documentNodeQueryUsers),
      ),
      optimistic: optimistic,
    );
    return result == null ? null : Query$Users.fromJson(result);
  }
}

class Query$Users$users {
  Query$Users$users({required this.users, this.$__typename = 'Users'});

  factory Query$Users$users.fromJson(Map<String, dynamic> json) {
    final l$users = json['users'];
    final l$$__typename = json['__typename'];
    return Query$Users$users(
      users: (l$users as List<dynamic>)
          .map(
            (e) =>
                Query$Users$users$users.fromJson((e as Map<String, dynamic>)),
          )
          .toList(),
      $__typename: (l$$__typename as String),
    );
  }

  final List<Query$Users$users$users> users;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$users = users;
    _resultData['users'] = l$users.map((e) => e.toJson()).toList();
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$users = users;
    final l$$__typename = $__typename;
    return Object.hashAll([
      Object.hashAll(l$users.map((v) => v)),
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Users$users || runtimeType != other.runtimeType) {
      return false;
    }
    final l$users = users;
    final lOther$users = other.users;
    if (l$users.length != lOther$users.length) {
      return false;
    }
    for (int i = 0; i < l$users.length; i++) {
      final l$users$entry = l$users[i];
      final lOther$users$entry = lOther$users[i];
      if (l$users$entry != lOther$users$entry) {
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

extension UtilityExtension$Query$Users$users on Query$Users$users {
  CopyWith$Query$Users$users<Query$Users$users> get copyWith =>
      CopyWith$Query$Users$users(this, (i) => i);
}

abstract class CopyWith$Query$Users$users<TRes> {
  factory CopyWith$Query$Users$users(
    Query$Users$users instance,
    TRes Function(Query$Users$users) then,
  ) = _CopyWithImpl$Query$Users$users;

  factory CopyWith$Query$Users$users.stub(TRes res) =
      _CopyWithStubImpl$Query$Users$users;

  TRes call({List<Query$Users$users$users>? users, String? $__typename});
  TRes users(
    Iterable<Query$Users$users$users> Function(
      Iterable<CopyWith$Query$Users$users$users<Query$Users$users$users>>,
    )
    _fn,
  );
}

class _CopyWithImpl$Query$Users$users<TRes>
    implements CopyWith$Query$Users$users<TRes> {
  _CopyWithImpl$Query$Users$users(this._instance, this._then);

  final Query$Users$users _instance;

  final TRes Function(Query$Users$users) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({Object? users = _undefined, Object? $__typename = _undefined}) =>
      _then(
        Query$Users$users(
          users: users == _undefined || users == null
              ? _instance.users
              : (users as List<Query$Users$users$users>),
          $__typename: $__typename == _undefined || $__typename == null
              ? _instance.$__typename
              : ($__typename as String),
        ),
      );

  TRes users(
    Iterable<Query$Users$users$users> Function(
      Iterable<CopyWith$Query$Users$users$users<Query$Users$users$users>>,
    )
    _fn,
  ) => call(
    users: _fn(
      _instance.users.map((e) => CopyWith$Query$Users$users$users(e, (i) => i)),
    ).toList(),
  );
}

class _CopyWithStubImpl$Query$Users$users<TRes>
    implements CopyWith$Query$Users$users<TRes> {
  _CopyWithStubImpl$Query$Users$users(this._res);

  TRes _res;

  call({List<Query$Users$users$users>? users, String? $__typename}) => _res;

  users(_fn) => _res;
}

class Query$Users$users$users {
  Query$Users$users$users({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.image,
    this.$__typename = 'User',
  });

  factory Query$Users$users$users.fromJson(Map<String, dynamic> json) {
    final l$id = json['id'];
    final l$username = json['username'];
    final l$firstName = json['firstName'];
    final l$lastName = json['lastName'];
    final l$image = json['image'];
    final l$$__typename = json['__typename'];
    return Query$Users$users$users(
      id: (l$id as String),
      username: (l$username as String),
      firstName: (l$firstName as String),
      lastName: (l$lastName as String),
      image: (l$image as String?),
      $__typename: (l$$__typename as String),
    );
  }

  final String id;

  final String username;

  final String firstName;

  final String lastName;

  final String? image;

  final String $__typename;

  Map<String, dynamic> toJson() {
    final _resultData = <String, dynamic>{};
    final l$id = id;
    _resultData['id'] = l$id;
    final l$username = username;
    _resultData['username'] = l$username;
    final l$firstName = firstName;
    _resultData['firstName'] = l$firstName;
    final l$lastName = lastName;
    _resultData['lastName'] = l$lastName;
    final l$image = image;
    _resultData['image'] = l$image;
    final l$$__typename = $__typename;
    _resultData['__typename'] = l$$__typename;
    return _resultData;
  }

  @override
  int get hashCode {
    final l$id = id;
    final l$username = username;
    final l$firstName = firstName;
    final l$lastName = lastName;
    final l$image = image;
    final l$$__typename = $__typename;
    return Object.hashAll([
      l$id,
      l$username,
      l$firstName,
      l$lastName,
      l$image,
      l$$__typename,
    ]);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! Query$Users$users$users || runtimeType != other.runtimeType) {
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
    final l$firstName = firstName;
    final lOther$firstName = other.firstName;
    if (l$firstName != lOther$firstName) {
      return false;
    }
    final l$lastName = lastName;
    final lOther$lastName = other.lastName;
    if (l$lastName != lOther$lastName) {
      return false;
    }
    final l$image = image;
    final lOther$image = other.image;
    if (l$image != lOther$image) {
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

extension UtilityExtension$Query$Users$users$users on Query$Users$users$users {
  CopyWith$Query$Users$users$users<Query$Users$users$users> get copyWith =>
      CopyWith$Query$Users$users$users(this, (i) => i);
}

abstract class CopyWith$Query$Users$users$users<TRes> {
  factory CopyWith$Query$Users$users$users(
    Query$Users$users$users instance,
    TRes Function(Query$Users$users$users) then,
  ) = _CopyWithImpl$Query$Users$users$users;

  factory CopyWith$Query$Users$users$users.stub(TRes res) =
      _CopyWithStubImpl$Query$Users$users$users;

  TRes call({
    String? id,
    String? username,
    String? firstName,
    String? lastName,
    String? image,
    String? $__typename,
  });
}

class _CopyWithImpl$Query$Users$users$users<TRes>
    implements CopyWith$Query$Users$users$users<TRes> {
  _CopyWithImpl$Query$Users$users$users(this._instance, this._then);

  final Query$Users$users$users _instance;

  final TRes Function(Query$Users$users$users) _then;

  static const _undefined = <dynamic, dynamic>{};

  TRes call({
    Object? id = _undefined,
    Object? username = _undefined,
    Object? firstName = _undefined,
    Object? lastName = _undefined,
    Object? image = _undefined,
    Object? $__typename = _undefined,
  }) => _then(
    Query$Users$users$users(
      id: id == _undefined || id == null ? _instance.id : (id as String),
      username: username == _undefined || username == null
          ? _instance.username
          : (username as String),
      firstName: firstName == _undefined || firstName == null
          ? _instance.firstName
          : (firstName as String),
      lastName: lastName == _undefined || lastName == null
          ? _instance.lastName
          : (lastName as String),
      image: image == _undefined ? _instance.image : (image as String?),
      $__typename: $__typename == _undefined || $__typename == null
          ? _instance.$__typename
          : ($__typename as String),
    ),
  );
}

class _CopyWithStubImpl$Query$Users$users$users<TRes>
    implements CopyWith$Query$Users$users$users<TRes> {
  _CopyWithStubImpl$Query$Users$users$users(this._res);

  TRes _res;

  call({
    String? id,
    String? username,
    String? firstName,
    String? lastName,
    String? image,
    String? $__typename,
  }) => _res;
}
