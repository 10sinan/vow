import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/features/auth/presentation/providers/timezone_providers.dart';

/// Searchable bottom sheet of IANA time zones. Returns the chosen id. Zones
/// that [supported] rejects are left out.
Future<String?> showTimezonePicker(
  BuildContext context, {
  String? selected,
  bool Function(String zone)? supported,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _TimezoneSheet(selected: selected, supported: supported),
);

class _TimezoneSheet extends ConsumerStatefulWidget {
  const new({this.selected, this.supported});

  final String? selected;
  final bool Function(String zone)? supported;

  @override
  ConsumerState<_TimezoneSheet> createState() => _TimezoneSheetState();
}

class _TimezoneSheetState extends ConsumerState<_TimezoneSheet> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final zones = ref.watch(availableTimezonesProvider);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              autofocus: true,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: l10n.timezoneSearchHint,
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: switch (zones) {
              AsyncData(:final value) => () {
                final filtered = value
                    .where((z) => z.toLowerCase().contains(_query))
                    .where(widget.supported ?? (_) => true)
                    .toList();
                if (filtered.isEmpty) {
                  return AppEmptyView(
                    title: l10n.timezoneNoResults,
                    icon: Icons.public_off_rounded,
                  );
                }
                return ListView.builder(
                  controller: scroll,
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final zone = filtered[i];
                    return ListTile(
                      title: Text(zone),
                      selected: zone == widget.selected,
                      trailing: zone == widget.selected
                          ? const Icon(Icons.check_rounded)
                          : null,
                      onTap: () => Navigator.of(context).pop(zone),
                    );
                  },
                );
              }(),
              AsyncError() => AppErrorView(
                onRetry: () => ref.invalidate(availableTimezonesProvider),
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}
