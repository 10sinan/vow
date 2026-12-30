import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/features/friends/domain/value_objects/user_search_query.dart';

/// A search field for usernames with what it finds below (BR-04).
class UserSearchScaffold extends StatefulWidget {
  const new({required this.results, super.key});

  static const debounce = Duration(milliseconds: 300);

  /// The accounts whose username starts with `prefix`.
  final Widget Function(String prefix) results;

  @override
  State<UserSearchScaffold> createState() => _UserSearchScaffoldState();
}

class _UserSearchScaffoldState extends State<UserSearchScaffold> {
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
        UserSearchScaffold.debounce,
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
        SearchImpossible() => const NoUsersFound(),
        SearchPrefix(:final value) => widget.results(value),
      },
    );
  }
}

class NoUsersFound extends StatelessWidget {
  const new({super.key});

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
