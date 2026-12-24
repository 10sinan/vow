import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/auth/presentation/providers/auth_providers.dart';
import 'package:vow/features/friends/domain/entities/friend_relation.dart';
import 'package:vow/features/friends/domain/value_objects/user_search_query.dart';
import 'package:vow/features/friends/presentation/providers/friends_providers.dart';
import 'package:vow/features/friends/presentation/widgets/user_list_view.dart';
import 'package:vow/features/friends/presentation/widgets/user_tile.dart';

/// Finds users by the start of their username (BR-04).
class UserSearchScreen extends ConsumerStatefulWidget {
  const new({super.key});

  static const debounce = Duration(milliseconds: 300);

  @override
  ConsumerState<UserSearchScreen> createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends ConsumerState<UserSearchScreen> {
  final _text = TextEditingController();
  Timer? _timer;
  UserSearchQuery _query = const SearchTooShort();

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    _timer?.cancel();
    final next = UserSearchQuery.parse(text);
    if (next is SearchPrefix) {
      _timer = Timer(
        UserSearchScreen.debounce,
        () => setState(() => _query = next),
      );
    }
    // Also shows or hides the clear button.
    setState(() {
      if (next is! SearchPrefix) _query = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const Key('user-search'),
      appBar: AppBar(
        title: TextField(
          key: const Key('user-search-field'),
          controller: _text,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_text.text.isNotEmpty)
            IconButton(
              tooltip: l10n.searchClear,
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                _text.clear();
                _onChanged('');
              },
            ),
        ],
      ),
      body: switch (_query) {
        SearchTooShort() => AppEmptyView(
          icon: Icons.person_search_rounded,
          title: l10n.searchPromptTitle,
          description: l10n.searchPromptBody,
        ),
        SearchImpossible() => const _NoResults(),
        SearchPrefix(:final value) => _Results(prefix: value),
      },
    );
  }
}

class _NoResults extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyView(
      icon: Icons.search_off_rounded,
      title: l10n.searchEmptyTitle,
      description: l10n.searchEmptyBody,
    );
  }
}

class _Results extends ConsumerWidget {
  const new({required this.prefix});

  final String prefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(userSearchProvider(prefix));
    final relations = ref.watch(usersByRelationProvider).value ?? const {};
    if (users.hasError) {
      return AppErrorView(
        message: failureMessage(AppLocalizations.of(context), users.error!),
        onRetry: () {
          final me = ref.read(activeUidProvider);
          if (me != null) ref.invalidate(friendshipsOfProvider(me));
          ref.invalidate(usersWithPrefixProvider(prefix));
        },
      );
    }
    if (!users.hasValue) return const UserListSkeleton();
    final found = users.requireValue;
    if (found.isEmpty) return const _NoResults();
    FriendRelation relationOf(String uid) => relations.entries
        .firstWhere(
          (e) => e.value.contains(uid),
          orElse: () => const MapEntry(FriendRelation.none, []),
        )
        .key;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      itemCount: found.length,
      itemBuilder: (_, i) => UserTile(
        showFriends: true,
        user: found[i],
        uid: found[i].uid,
        relation: relationOf(found[i].uid),
      ),
    );
  }
}
