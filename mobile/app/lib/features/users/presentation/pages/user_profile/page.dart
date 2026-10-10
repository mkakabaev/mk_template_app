import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_processor/image_processor.dart';

import 'package:app/di/di.dart';
import 'package:app/features/auth/auth.dart';
import 'package:app/l10n/l10n.dart';
import 'package:app/ui/ui.dart';
import 'package:core/core.dart';

import '../../../domain/entities/user.dart';
import '../../../domain/use_cases/observe_my_user.dart';
import '../../../domain/use_cases/reload_my_user.dart';

import 'bloc.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State createState() => _UserProfilePageState();
}

class _UserProfilePageState extends PageState<UserProfilePage, UserProfilePageBloc, UserProfilePageBlocState> {
  @override
  UserProfilePageBloc createBloc() => UserProfilePageBloc(
    host,
    observeMyUser: getIt<ObserveMyUserUseCase>(),
    reloadMyUser: getIt<ReloadMyUserUseCase>(),
    signOut: getIt<SignOutUseCase>(),
  );

  @override
  Widget buildPage(BuildContext context) {
    final blocState = bloc.state;
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.userProfile),
        actions: [IconButton(onPressed: bloc.openSettings, icon: const Icon(Icons.settings), tooltip: l10n.settings)],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _buildBody(context, blocState)),
          MyButton(title: l10n.signOut, onTap: () => unawaited(bloc.signOut()), margin: const EdgeInsets.all(20)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, UserProfilePageBlocState blocState) {
    final ValueState(value: user, :error, :isLoading) = blocState.user;

    if (user != null) {
      return _buildUser(context, user, isLoading);
    }

    if (error != null) {
      return MyErrorWidget(error: error, onRetry: bloc.reloadUser);
    }

    return const MyLoadingWidget();
  }

  Widget _buildUser(BuildContext context, User user, bool isLoading) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return RefreshIndicator(
      strokeWidth: 4.0,
      onRefresh: bloc.reloadUser,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            child: Column(
              children: [
                const Spacer(flex: 1),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: _UpsideDownAvatar(imageUrl: user.imageUrl),
                ),
                Text(user.fullName, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(user.username, style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.secondary)),
                const Spacer(flex: 6),
                Text(
                  isLoading ? l10n.refreshing : l10n.swipeToRefresh,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.secondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UpsideDownAvatar extends StatefulWidget {
  const _UpsideDownAvatar({required this.imageUrl});

  final String? imageUrl;

  @override
  State<_UpsideDownAvatar> createState() => _UpsideDownAvatarState();
}

class _UpsideDownAvatarState extends State<_UpsideDownAvatar> {
  File? _processedImage;
  Object? _error;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadAvatar());
  }

  @override
  void didUpdateWidget(covariant _UpsideDownAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrl != oldWidget.imageUrl) {
      unawaited(_loadAvatar());
    }
  }

  @override
  void dispose() {
    _loadGeneration++;
    unawaited(_deleteFile(_processedImage));
    super.dispose();
  }

  Future<void> _loadAvatar() async {
    final generation = ++_loadGeneration;
    final imageUrl = widget.imageUrl;
    final previousImage = _processedImage;

    setState(() {
      _processedImage = null;
      _error = null;
    });
    unawaited(_deleteFile(previousImage));

    if (imageUrl == null || imageUrl.isEmpty) {
      return;
    }

    File? downloadedImage;
    File? rotatedImage;
    try {
      downloadedImage = await _downloadToTemporaryFile(imageUrl);
      final outputPath = await IsolateImageProcessor.shared.rotateImageFile(
        inputPath: downloadedImage.path,
        degrees: 180,
      );
      rotatedImage = File(outputPath);

      if (!mounted || generation != _loadGeneration) {
        await _deleteFile(rotatedImage);
        return;
      }
      setState(() => _processedImage = rotatedImage);
    } catch (error) {
      await _deleteFile(rotatedImage);
      if (mounted && generation == _loadGeneration) {
        setState(() => _error = error);
      }
    } finally {
      await _deleteFile(downloadedImage);
    }
  }

  Future<File> _downloadToTemporaryFile(String imageUrl) async {
    final uri = Uri.parse(imageUrl);
    if (uri.scheme != 'http' && uri.scheme != 'https') {
      throw ArgumentError.value(imageUrl, 'imageUrl', 'must use HTTP or HTTPS');
    }

    final client = HttpClient();
    try {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        await response.drain<void>();
        throw HttpException('Avatar request failed with status ${response.statusCode}', uri: uri);
      }

      final input = File('${Directory.systemTemp.path}/avatar_${DateTime.now().microsecondsSinceEpoch}.image');
      final sink = input.openWrite();
      try {
        await response.pipe(sink);
      } catch (_) {
        await sink.close();
        await _deleteFile(input);
        rethrow;
      }
      return input;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _deleteFile(File? file) async {
    try {
      if (file != null && await file.exists()) {
        await file.delete();
      }
    } on FileSystemException {
      // Temporary-file cleanup is best effort.
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageFile = _processedImage;

    Widget? child;

    if (imageFile == null) {
      if (_error == null && widget.imageUrl?.isNotEmpty == true) {
        child = const CircularProgressIndicator();
      } else {
        child = const Icon(Icons.person, size: 100);
      }
    }

    return CircleAvatar(radius: 100, backgroundImage: imageFile == null ? null : FileImage(imageFile), child: child);
  }
}
