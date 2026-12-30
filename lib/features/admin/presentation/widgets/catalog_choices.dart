import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';

/// Colours a category can have (BR-24), as they are stored, with their names in
/// `adminColorName`.
const categoryColors = {
  '#E4572E': 'brick',
  '#F2A541': 'orange',
  '#7CB342': 'lightGreen',
  '#4C9F70': 'green',
  '#29A0D8': 'lightBlue',
  '#3F6FB5': 'blue',
  '#5C6BC0': 'indigo',
  '#8E5BB5': 'purple',
  '#C2185B': 'cherry',
  '#78909C': 'grey',
};

/// The colour of a stored `#RRGGBB`; `null` if it is none.
Color? catalogColor(String hex) {
  if (!RegExp('^#[0-9A-Fa-f]{6}').hasMatch(hex)) return null;
  return Color(0xFF000000 | int.parse(hex.substring(1, 7), radix: 16));
}

String criteriaLabel(AppLocalizations l10n, BadgeCriteriaType type) =>
    switch (type) {
      BadgeCriteriaType.streak => l10n.adminCriteriaStreak,
      BadgeCriteriaType.challengesCompleted => l10n.adminCriteriaCompleted,
      BadgeCriteriaType.perfectChallenge => l10n.adminCriteriaPerfect,
      BadgeCriteriaType.wins => l10n.adminCriteriaWins,
      BadgeCriteriaType.moderated => l10n.adminCriteriaModerated,
    };

/// One out of [icons]. A stored one that this version does not know stays
/// chosen and looks like [fallback], as it does everywhere else.
class IconField extends StatelessWidget {
  const new({
    required this.icons,
    required this.fallback,
    required this.initial,
    required this.isEnabled,
    required this.onChanged,
    super.key,
  });

  final Map<String, IconData> icons;
  final IconData fallback;
  final String initial;
  final bool isEnabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => _ChoiceField(
    label: AppLocalizations.of(context).adminIcon,
    options: _with(initial, icons.keys),
    initial: initial,
    onChanged: onChanged,
    builder: (name, isSelected, onTap) => IconButton(
      key: Key('icon-$name'),
      isSelected: isSelected,
      style: IconButton.styleFrom(
        side: isSelected
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
            : null,
      ),
      tooltip: AppLocalizations.of(context).adminIconName(name),
      onPressed: isEnabled ? onTap : null,
      icon: Icon(icons[name] ?? fallback),
    ),
  );
}

/// One out of [categoryColors], or the one that is stored already.
class ColorField extends StatelessWidget {
  const new({
    required this.initial,
    required this.isEnabled,
    required this.onChanged,
    super.key,
  });

  final String initial;
  final bool isEnabled;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => _ChoiceField(
    label: AppLocalizations.of(context).adminColor,
    options: _with(initial, categoryColors.keys),
    initial: initial,
    onChanged: onChanged,
    builder: (hex, isSelected, onTap) => IconButton(
      key: Key('color-$hex'),
      isSelected: isSelected,
      tooltip: AppLocalizations.of(context)
          .adminColorName(categoryColors[hex] ?? ''),
      onPressed: isEnabled ? onTap : null,
      icon: CircleAvatar(
        radius: 16,
        backgroundColor: catalogColor(hex),
        child: isSelected
            ? Icon(
                Icons.check_rounded,
                size: 20,
                color:
                    ThemeData.estimateBrightnessForColor(
                          catalogColor(hex) ?? Colors.black,
                        ) ==
                        Brightness.light
                    ? Colors.black87
                    : Colors.white,
              )
            : null,
      ),
    ),
  );
}

List<String> _with(String stored, Iterable<String> known) => [
  if (stored.isNotEmpty && !known.contains(stored)) stored,
  ...known,
];

class _ChoiceField extends StatelessWidget {
  const new({
    required this.label,
    required this.options,
    required this.initial,
    required this.onChanged,
    required this.builder,
  });

  final String label;
  final List<String> options;
  final String initial;
  final ValueChanged<String> onChanged;
  final Widget Function(String option, bool isSelected, VoidCallback onTap)
  builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return FormField<String>(
      initialValue: initial,
      validator: (value) => (value ?? '').isEmpty ? l10n.adminChooseOne : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(label),
          Wrap(
            spacing: AppSpacing.xxs,
            runSpacing: AppSpacing.xxs,
            children: [
              for (final option in options)
                builder(option, option == field.value, () {
                  field.didChange(option);
                  onChanged(option);
                }),
            ],
          ),
          if (field.errorText case final error?)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
