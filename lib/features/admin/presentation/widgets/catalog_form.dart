import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/core/errors/failure.dart';
import 'package:vow/core/errors/failure_message.dart';
import 'package:vow/core/result/result.dart';
import 'package:vow/core/widgets/app_empty_view.dart';
import 'package:vow/core/widgets/app_error_view.dart';
import 'package:vow/core/widgets/app_loading_view.dart';
import 'package:vow/features/admin/domain/entities/catalog.dart';
import 'package:vow/features/admin/presentation/providers/catalog_providers.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/auth/presentation/widgets/validators.dart';

/// Waits for the records: a new one needs to know what is there, an existing
/// one is among them. [form] is built with the record, `null` for a new one,
/// and does not start anew when somebody else changes it.
class CatalogFormScaffold<T> extends StatelessWidget {
  const new({
    required this.title,
    required this.records,
    required this.onRetry,
    required this.slug,
    required this.slugOf,
    required this.form,
    super.key,
  });

  final String title;
  final AsyncValue<List<T>> records;
  final VoidCallback onRetry;
  final String? slug;
  final String Function(T record) slugOf;
  final Widget Function(List<T> all, T? record) form;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: _body(AppLocalizations.of(context)),
  );

  Widget _body(AppLocalizations l10n) {
    if (!records.hasValue) {
      return records.isLoading
          ? const AppLoadingView()
          : AppErrorView(
              message: failureMessage(l10n, records.error!),
              onRetry: onRetry,
            );
    }
    final all = records.requireValue;
    final record = all.where((r) => slugOf(r) == slug).firstOrNull;
    if (slug != null && record == null) {
      return AppEmptyView(
        icon: Icons.search_off_rounded,
        title: l10n.adminRecordGone,
      );
    }
    return form(all, record);
  }
}

/// The fields of a category or badge, with the button and what went wrong.
class CatalogForm extends ConsumerStatefulWidget {
  const new({
    required this.fields,
    required this.onSave,
    required this.listRoute,
    required this.onTaken,
    super.key,
  });

  final List<Widget> fields;
  final Future<Result<void>?> Function() onSave;

  /// Where to go afterwards if the form was opened from outside.
  final String listRoute;

  /// Called when the slug turned out to be taken, before the fields are checked
  /// again.
  final VoidCallback onTaken;

  @override
  ConsumerState<CatalogForm> createState() => _CatalogFormState();
}

class _CatalogFormState extends ConsumerState<CatalogForm> {
  final _form = GlobalKey<FormState>();

  /// Shows every error and goes to the first.
  bool _validate() {
    final wrong = _form.currentState!.validateGranularly();
    if (wrong.isEmpty) return true;
    Scrollable.ensureVisible(wrong.first.context, alignment: 0.1);
    return false;
  }

  Future<void> _save() async {
    if (!_validate()) return;
    final result = await widget.onSave();
    if (!mounted) return;
    switch (result) {
      case null:
        return;
      case Success():
        showSnack(context, AppLocalizations.of(context).adminSaved);
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(widget.listRoute);
        }
      case Err(failure: ConflictFailure()):
        widget.onTaken();
        _validate();
      case Err():
        // Below the form.
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final saving = ref.watch(catalogControllerProvider);
    final error = saving.isLoading ? null : saving.error;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              ...widget.fields,
              if (error != null && error is! ConflictFailure)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    failureMessage(l10n, error),
                    key: const Key('save-error'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              SubmitButton(
                key: const Key('save'),
                label: l10n.save,
                loading: saving.isLoading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The ID, for good once it exists (BR-23).
class SlugField extends StatelessWidget {
  const new({
    required this.controller,
    required this.isNew,
    required this.isBusy,
    required this.taken,
    super.key,
  });

  final TextEditingController controller;
  final bool isNew;
  final bool isBusy;

  /// The slug that turned out to be taken. Asked for when the field is checked,
  /// which happens before the form is built again.
  final String? Function() taken;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      key: const Key('slug'),
      controller: controller,
      enabled: isNew && !isBusy,
      maxLength: isNew ? Slug.maxLength : null,
      autocorrect: false,
      enableSuggestions: false,
      keyboardType: TextInputType.visiblePassword,
      decoration: InputDecoration(
        labelText: l10n.adminSlug,
        helperText: l10n.adminSlugHint,
        helperMaxLines: 3,
        errorMaxLines: 3,
      ),
      validator: (_) {
        final slug = controller.text.trim();
        // One that exists is not checked: nobody could correct it here.
        if (!isNew) return null;
        if (!Slug.isValid(slug)) return l10n.adminSlugInvalid;
        return slug == taken() ? l10n.adminSlugTaken : null;
      },
    );
  }
}

/// A text that every record needs.
class CatalogTextField extends StatelessWidget {
  const new({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.maxLength,
    required this.isEnabled,
    this.isLong = false,
    super.key,
  });

  final String fieldKey;
  final TextEditingController controller;
  final String label;
  final int maxLength;
  final bool isEnabled;
  final bool isLong;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      key: Key(fieldKey),
      controller: controller,
      enabled: isEnabled,
      maxLength: maxLength,
      minLines: isLong ? 2 : 1,
      maxLines: isLong ? 5 : 1,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(labelText: label, errorMaxLines: 3),
      validator: (text) {
        final value = (text ?? '').trim();
        if (value.isEmpty) return l10n.validationRequired;
        // Characters are counted differently above and in the rules.
        return value.length > maxLength ? l10n.textTooLong(maxLength) : null;
      },
    );
  }
}

/// A whole number from [min] to [max], by default all that fit in the field.
class NumberField extends StatelessWidget {
  const new({
    required this.fieldKey,
    required this.controller,
    required this.label,
    required this.error,
    required this.isEnabled,
    this.hint,
    this.min = 0,
    this.max = 999999,
    super.key,
  });

  final String fieldKey;
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String error;
  final bool isEnabled;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) => TextFormField(
    key: Key(fieldKey),
    controller: controller,
    enabled: isEnabled,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(6),
    ],
    decoration: InputDecoration(
      labelText: label,
      helperText: hint,
      helperMaxLines: 3,
      errorMaxLines: 3,
    ),
    validator: (text) {
      final value = int.tryParse(text ?? '');
      return value == null || value < min || value > max ? error : null;
    },
  );
}

/// Instead of deleting it (BR-22).
class ActiveSwitch extends StatelessWidget {
  const new({
    required this.value,
    required this.hint,
    required this.isEnabled,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final String hint;
  final bool isEnabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    key: const Key('is-active'),
    contentPadding: EdgeInsets.zero,
    title: Text(AppLocalizations.of(context).adminActive),
    subtitle: Text(hint),
    value: value,
    onChanged: isEnabled ? onChanged : null,
  );
}
