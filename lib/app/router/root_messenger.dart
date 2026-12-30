import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'root_messenger.g.dart';

/// Shows snackbars from where there is no screen, such as the route guard.
@Riverpod(keepAlive: true)
GlobalKey<ScaffoldMessengerState> rootMessengerKey(Ref ref) => GlobalKey();
