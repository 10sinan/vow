import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/admin/presentation/providers/catalog_providers.dart';
import 'package:vow/features/admin/presentation/widgets/catalog_choices.dart';
import 'package:vow/features/admin/presentation/widgets/catalog_form.dart';
import 'package:vow/features/badges/domain/entities/badge.dart';
import 'package:vow/features/challenges/presentation/widgets/challenge_format.dart';

/// S24: a new category, or the one named [slug] (BR-22–24).
class CategoryFormScreen extends ConsumerWidget {
  const new({this.slug, super.key});

  final String? slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return CatalogFormScaffold<CategoryDraft>(
      key: const Key('category-form'),
      title: slug == null ? l10n.adminAddCategory : l10n.adminEditCategory,
      records: ref.watch(categoryRecordsProvider),
      onRetry: () => ref.invalidate(categoryRecordsProvider),
      slug: slug,
      slugOf: (c) => c.slug,
      form: (all, category) => _CategoryForm(
        isNew: category == null,
        initial:
            category ??
            CategoryDraft(order: all.fold(-1, (n, c) => max(n, c.order)) + 1),
      ),
    );
  }
}

class _CategoryForm extends ConsumerStatefulWidget {
  const new({required this.isNew, required this.initial});

  final bool isNew;
  final CategoryDraft initial;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  late CategoryDraft _draft = widget.initial;
  late final _slug = TextEditingController(text: _draft.slug);
  late final _nameTr = TextEditingController(text: _draft.name.tr);
  late final _nameEn = TextEditingController(text: _draft.name.en);
  late final _order = TextEditingController(text: '${_draft.order}');
  String? _taken;

  @override
  void dispose() {
    for (final text in [_slug, _nameTr, _nameEn, _order]) {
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
      listRoute: AppRoutes.adminCategories,
      onTaken: () => _taken = _slug.text.trim(),
      onSave: () => ref
          .read(catalogControllerProvider.notifier)
          .saveCategory(
            _draft.copyWith(
              slug: _slug.text.trim(),
              name: LocalizedText(
                tr: _nameTr.text.trim(),
                en: _nameEn.text.trim(),
              ),
              order: int.parse(_order.text),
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
        CatalogTextField(
          fieldKey: 'name-tr',
          controller: _nameTr,
          label: l10n.adminNameTr,
          maxLength: CatalogLimits.maxName,
          isEnabled: !isBusy,
        ),
        CatalogTextField(
          fieldKey: 'name-en',
          controller: _nameEn,
          label: l10n.adminNameEn,
          maxLength: CatalogLimits.maxName,
          isEnabled: !isBusy,
        ),
        IconField(
          icons: categoryIcons,
          fallback: categoryIcon(''),
          initial: widget.initial.icon,
          isEnabled: !isBusy,
          onChanged: (icon) => _draft = _draft.copyWith(icon: icon),
        ),
        ColorField(
          initial: widget.initial.color,
          isEnabled: !isBusy,
          onChanged: (color) => _draft = _draft.copyWith(color: color),
        ),
        NumberField(
          fieldKey: 'order',
          controller: _order,
          label: l10n.adminOrder,
          hint: l10n.adminOrderHint,
          error: l10n.adminOrderInvalid,
          isEnabled: !isBusy,
        ),
        ActiveSwitch(
          value: _draft.isActive,
          hint: l10n.adminCategoryOffHint,
          isEnabled: !isBusy,
          onChanged: (v) =>
              setState(() => _draft = _draft.copyWith(isActive: v)),
        ),
      ],
    );
  }
}
