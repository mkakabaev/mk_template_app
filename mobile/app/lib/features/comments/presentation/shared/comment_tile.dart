import 'package:flutter/material.dart';

import 'package:app/l10n/l10n.dart';

import '../../domain/entities/comment.dart';

class CommentTile extends StatelessWidget {
  final Comment comment;
  final VoidCallback? onLike;

  const CommentTile({super.key, required this.comment, required this.onLike});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;
    final onLike = this.onLike;
    final enabled = onLike != null;

    return ListTile(
      title: Text(comment.username),
      subtitle: Text(comment.body),
      trailing: Semantics(
        label: context.l10n.likesCount(comment.likesCount),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AbsorbPointer(
              absorbing: !enabled,
              child: IconButton(
                tooltip: context.l10n.likesCount(comment.likesCount),
                onPressed: onLike,
                icon: Icon(
                  enabled && comment.likedByMe ? Icons.favorite : Icons.favorite_border,
                  color: enabled ? null : theme.colorScheme.outline.withAlpha(100),
                ),
              ),
            ),
            Text('${comment.likesCount}', style: theme.textTheme.bodySmall?.copyWith(color: secondary)),
          ],
        ),
      ),
    );
  }
}
