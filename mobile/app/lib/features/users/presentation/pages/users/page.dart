import 'package:flutter/material.dart';

import 'package:app/di/di.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/entities/users.dart';
import '../../../domain/use_cases/observe_users.dart';
import '../../../domain/use_cases/reload_users.dart';
import '../../widgets/user_avatar.dart';

import 'bloc.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State createState() => _UsersPageState();
}

class _UsersPageState extends PageState<UsersPage, UsersPageBloc, UsersPageBlocState> {
  @override
  UsersPageBloc createBloc() =>
      UsersPageBloc(host, observeUsers: getIt<ObserveUsersUseCase>(), reloadUsers: getIt<ReloadUsersUseCase>());

  @override
  Widget buildPage(BuildContext context) {
    final blocState = bloc.state;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.users)),
      body: _buildBody(context, blocState),
    );
  }

  Widget _buildBody(BuildContext context, UsersPageBlocState blocState) {
    final ValueState(value: users, :error) = blocState.users;

    if (users != null) {
      return _buildUsers(context, users);
    }

    if (error != null) {
      return MyErrorWidget(error: error, onRetry: bloc.reloadUsers);
    }

    return const MyLoadingWidget();
  }

  Widget _buildUsers(BuildContext context, Users users) {
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: bloc.reloadUsers,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverList.separated(
            itemCount: users.items.length,
            separatorBuilder: (BuildContext context, int index) => const Divider(),
            itemBuilder: (BuildContext context, int index) {
              final user = users.items[index];
              return ListTile(
                leading: UserAvatar(imageUrl: user.imageUrl),
                title: Text(_title(user)),
                subtitle: Text(user.username),
                onTap: () => bloc.openPosts(user),
              );
            },
          ),
        ],
      ),
    );
  }

  String _title(User user) {
    final name = user.fullName;
    if (name.isEmpty) {
      return user.username;
    }
    return name;
  }
}
