import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/admin/presentation/providers/catalog_providers.dart';
import 'package:vow/features/admin/presentation/widgets/catalog_choices.dart';
import 'package:vow/features/admin/presentation/widgets/catalog_form.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/badges/presentation/widgets/badge_showcase.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_card.dart';

/// S24: a new badge, or the one named [slug] (BR-22–24).
class BadgeFormScreen extends ConsumerWidget {
  const new({this.slug, super.key});

  final String? slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return CatalogFormScaffold<BadgeDraft>(
      key: const Key('badge-form'),
      title: slug == null ? l10n.adminAddBadge : l10n.adminEditBadge,
      records: ref.watch(badgeRecordsProvider),
      onRetry: () => ref.invalidate(badgeRecordsProvider),
      slug: slug,
      slugOf: (b) => b.slug,
      form: (_, badge) => _BadgeForm(
        isNew: badge == null,
        initial: badge ?? const BadgeDraft(),
      ),
    );
  }
}

class _BadgeForm extends ConsumerStatefulWidget {
  const new({required this.isNew, required this.initial});

  final bool isNew;
  final BadgeDraft initial;

  @override
  ConsumerState<_BadgeForm> createState() => _BadgeFormState();
}

class _BadgeFormState extends ConsumerState<_BadgeForm> {
  late BadgeDraft _draft = widget.initial;
  late final _slug = TextEditingController(text: _draft.slug);
  late final _nameTr = TextEditingController(text: _draft.name.tr);
  late final _nameEn = TextEditingController(text: _draft.name.en);
  late final _descriptionTr = TextEditingController(
    text: _draft.description.tr,
  );
  late final _descriptionEn = TextEditingController(
    text: _draft.description.en,
  );
  late final _threshold = TextEditingController(text: '${_draft.threshold}');
  String? _taken;

  @override
  void dispose() {
    for (final text in [
      _slug,
      _nameTr,
      _nameEn,
      _descriptionTr,
      _descriptionEn,
      _threshold,
    ]) {
      text.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isBusy = ref.watch(
      catalogControllerProvider.select((saving) => saving.isLoading),
    );
    return CatalogForm(
      listRoute: AppRoutes.adminBadges,
      onTaken: () => _taken = _slug.text.trim(),
      onSave: () => ref
          .read(catalogControllerProvider.notifier)
          .saveBadge(
            _draft.copyWith(
              slug: _slug.text.trim(),
              name: LocalizedText(
                tr: _nameTr.text.trim(),
                en: _nameEn.text.trim(),
              ),
              description: LocalizedText(
                tr: _descriptionTr.text.trim(),
                en: _descriptionEn.text.trim(),
              ),
              threshold: int.parse(_threshold.text),
            ),
            isNew: widget.isNew,
          ),
      fields: [
        SlugField(
          controller: _slug,
          isNew: widget.isNew,
          isBusy: isBusy,
          taken: () => _taken,
        ),
        for (final (key, controller, label, isLong) in [
          ('name-tr', _nameTr, l10n.adminNameTr, false),
          ('name-en', _nameEn, l10n.adminNameEn, false),
          ('description-tr', _descriptionTr, l10n.adminDescriptionTr, true),
          ('description-en', _descriptionEn, l10n.adminDescriptionEn, true),
        ])
          CatalogTextField(
            fieldKey: key,
            controller: controller,
            label: label,
            maxLength: isLong
                ? CatalogLimits.maxDescription
                : CatalogLimits.maxName,
            isEnabled: !isBusy,
            isLong: isLong,
          ),
        IconField(
          icons: badgeIcons,
          fallback: badgeIcon(''),
          initial: widget.initial.icon,
          isEnabled: !isBusy,
          onChanged: (icon) => _draft = _draft.copyWith(icon: icon),
        ),
        _tier(l10n, isEnabled: !isBusy),
        if (widget.isNew)
          ..._criteria(l10n, isEnabled: !isBusy)
        else
          _FixedCriteria(widget.initial),
        ActiveSwitch(
          value: _draft.isActive,
          hint: l10n.adminBadgeOffHint,
          isEnabled: !isBusy,
          onChanged: (v) =>
              setState(() => _draft = _draft.copyWith(isActive: v)),
        ),
      ],
    );
  }

  Widget _tier(AppLocalizations l10n, {required bool isEnabled}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SectionHeader(l10n.adminTier),
      Wrap(
        spacing: AppSpacing.xs,
        children: [
          for (final tier in BadgeTier.values)
            ChoiceChip(
              key: Key('tier-${tier.name}'),
              label: Text(tierLabel(l10n, tier)),
              selected: _draft.tier == tier,
              onSelected: isEnabled
                  ? (_) => setState(() => _draft = _draft.copyWith(tier: tier))
                  : null,
            ),
        ],
      ),
    ],
  );

  List<Widget> _criteria(AppLocalizations l10n, {required bool isEnabled}) => [
    RadioGroup<BadgeCriteriaType>(
      groupValue: _draft.criteria,
      onChanged: (v) => setState(() => _draft = _draft.copyWith(criteria: v)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(l10n.adminCriteria),
          for (final type in BadgeCriteriaType.values)
            RadioListTile(
              key: Key('criteria-${type.name}'),
              contentPadding: EdgeInsets.zero,
              value: type,
              enabled: isEnabled,
              title: Text(criteriaLabel(l10n, type)),
            ),
        ],
      ),
    ),
    NumberField(
      fieldKey: 'threshold',
      controller: _threshold,
      label: l10n.adminThreshold,
      hint: l10n.adminCriteriaHint,
      error: l10n.adminThresholdInvalid(CatalogLimits.maxThreshold),
      min: 1,
      max: CatalogLimits.maxThreshold,
      isEnabled: isEnabled,
    ),
  ];
}

class _FixedCriteria extends StatelessWidget {
  const new(this.badge);

  final BadgeDraft badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = badge.criteria;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.adminCriteria),
        Text(
          type == null
              ? l10n.adminCriteriaUnknown
              : l10n.adminCriteriaValue(
                  criteriaLabel(l10n, type),
                  badge.threshold,
                ),
        ),
        Text(
          l10n.adminCriteriaHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
