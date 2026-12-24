import 'dart:async';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/app/router/app_routes.dart';
import 'package:vow/app/theme/app_spacing.dart';
import 'package:vow/features/auth/presentation/widgets/submit_button.dart';
import 'package:vow/features/challenges/domain/value_objects/invite_code.dart';

/// S11: enter a code. The preview comes next.
class JoinScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _submit() {
    final code = InviteCode.tryParse(_code.text);
    if (code == null) {
      setState(() => _error = AppLocalizations.of(context).joinCodeInvalid);
      return;
    }
    unawaited(context.push(AppRoutes.joinCode(code)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const Key('join'),
      appBar: AppBar(title: Text(l10n.joinTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(l10n.joinBody),
          const SizedBox(height: AppSpacing.md),
          TextField(
            key: const Key('join-code'),
            controller: _code,
            autofocus: true,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.go,
            // Room for spaces in a pasted code.
            inputFormatters: [LengthLimitingTextInputFormatter(20)],
            decoration: InputDecoration(
              labelText: l10n.joinCodeLabel,
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.lg),
          SubmitButton(
            key: const Key('join-submit'),
            label: l10n.joinShow,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
