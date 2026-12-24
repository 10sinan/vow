import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/challenges/domain/entities/challenge_member.dart';
import 'package:vow/features/friends/presentation/widgets/user_tile.dart';
import 'package:vow/features/profile/presentation/providers/user_providers.dart';

/// Somebody in a challenge, with notes such as their role below the name.
class PersonRow extends ConsumerWidget {
  const new({
    required this.person,
    this.uid,
    this.notes = const [],
    this.trailing,
    super.key,
  });

  final PersonSnapshot person;

  /// Makes the row open the profile; previews do not know it.
  final String? uid;
  final List<String> notes;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final uid = this.uid;
    final isMe = uid != null && uid == ref.watch(activeUidProvider);
    final name = person.isDeleted ? l10n.deletedUser : person.displayName;
    return InkWell(
      onTap: uid == null || person.isDeleted
          ? null
          : () => context.push(AppRoutes.user(uid)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            UserAvatar(name: person.displayName, photoUrl: person.photoUrl),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMe ? l10n.youLabel(name) : name,
                    style: person.isDeleted
                        ? muted
                        : theme.textTheme.titleMedium,
                  ),
                  for (final note in notes) Text(note, style: muted),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// A [PersonRow] for somebody without a record in the challenge.
class LivePersonRow extends ConsumerWidget {
  const new({
    required this.uid,
    this.notes = const [],
    this.trailing,
    super.key,
  });

  final String uid;
  final List<String> notes;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider(uid));
    if (profile.isLoading && !profile.hasValue) return const UserTileSkeleton();
    final user = profile.value;
    return PersonRow(
      uid: uid,
      person: profile.hasValue
          ? PersonSnapshot(
              username: user?.username,
              displayName: user?.displayName ?? '',
              photoUrl: user?.photoUrl,
            )
          // Could not be loaded, which does not mean that they are gone.
          : PersonSnapshot(
              username: '',
              displayName: AppLocalizations.of(context).userUnavailable,
            ),
      notes: notes,
      trailing: trailing,
    );
  }
}
