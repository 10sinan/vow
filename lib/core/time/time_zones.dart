import 'package:timezone/data/latest_all.dart' as data;
import 'package:timezone/timezone.dart' as tz;

/// The IANA zones bundled with the app. The platform and the server may know
/// one that is missing here, so every lookup can fail (modules/challenges §11).
abstract final class TimeZones {
  static bool _ready = false;

  static tz.Location? find(String id) {
    if (!_ready) {
      data.initializeTimeZones();
      _ready = true;
    }
    return tz.timeZoneDatabase.locations[id];
  }

  static bool isKnown(String id) => find(id) != null;

  /// What a clock in [zone] shows at [instant]; UTC if the zone is unknown.
  static DateTime wallClock(DateTime instant, String zone) {
    final location = find(zone);
    return location == null
        ? instant.toUtc()
        : tz.TZDateTime.from(instant, location);
  }

  /// Offset of [zone] at [instant]; `null` if the zone is unknown.
  static Duration? offsetAt(DateTime instant, String zone) =>
      find(zone) == null ? null : wallClock(instant, zone).timeZoneOffset;
}
