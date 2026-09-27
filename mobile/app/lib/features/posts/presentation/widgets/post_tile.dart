import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:app/l10n/l10n.dart';

import '../../domain/entities/post.dart';

class PostTile extends StatelessWidget {
  final Post post;
  final VoidCallback onTap;

  const PostTile({super.key, required this.post, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondary = theme.colorScheme.onSurfaceVariant;
    final metaStyle = theme.textTheme.bodySmall?.copyWith(color: secondary);
    final createdAt = post.createdAt;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(post.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(post.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Semantics(
                  label: context.l10n.commentsCount(post.commentsCount),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.mode_comment_outlined, size: 16, color: secondary),
                      const SizedBox(width: 4),
                      Text('${post.commentsCount}', style: metaStyle),
                    ],
                  ),
                ),
                const Spacer(),
                if (createdAt != null) Text(_formatTimestamp(context, createdAt), style: metaStyle),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimestamp(BuildContext context, DateTime createdAt) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.MMMd(locale).add_jm().format(createdAt.toLocal());
  }
}
