import 'package:material_ui/material_ui.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';

/// S07 placeholder until the dashboard prompt.
class HomeScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: const Key('home'),
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: Center(
        child: Icon(
          Icons.handshake_rounded,
          size: 96,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
