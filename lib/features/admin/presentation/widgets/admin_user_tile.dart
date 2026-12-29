import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/widgets/user_avatar.dart';
import 'package:vow/features/admin/presentation/widgets/admin_format.dart';
import 'package:vow/features/auth/domain/entities/app_user.dart';

/// An account as admins see it, whatever its state.
class AdminUserTile extends ConsumerWidget {
  const new(this.user, {this.onTap, super.key});

  final AppUser user;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final username = user.username;
    // Before the profile is set up there is no name.
    final name = user.displayName.isEmpty
        ? AppLocalizations.of(context).userUnavailable
        : user.displayName;
    return ListTile(
      leading: UserAvatar(name: user.displayName, photoUrl: user.photoUrl),
      title: Text(name),
      subtitle: Text(
        [
          if (username != null) '@$username',
          accountState(context, ref, user),
        ].join('\n'),
      ),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
