import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'timezone_providers.g.dart';

/// Fallback when the platform cannot report a zone (BR-05 default).
const defaultTimezone = 'Europe/Istanbul';

/// The device's IANA time zone (S06 default).
@riverpod
Future<String> deviceTimezone(Ref ref) async {
  try {
    final id = (await FlutterTimezone.getLocalTimezone()).identifier;
    return id.isEmpty ? defaultTimezone : id;
  } on Object {
    return defaultTimezone;
  }
}

/// All IANA zones the platform knows, sorted.
@riverpod
Future<List<String>> availableTimezones(Ref ref) async {
  try {
    final zones = await FlutterTimezone.getAvailableTimezones();
    return zones.map((z) => z.identifier).toSet().toList()..sort();
  } on Object {
    return const [defaultTimezone];
  }
}
