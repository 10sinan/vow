import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// The current time. Tests override it.
@Riverpod(keepAlive: true)
DateTime Function() clock(Ref ref) => DateTime.now;
