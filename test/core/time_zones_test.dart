import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:vow/core/time/time_zones.dart';

void main() {
  test('the server accepts exactly the zones the app can look up', () {
    final server = (jsonDecode(
      File('functions/src/domain/timezones.json').readAsStringSync(),
    ) as List).cast<String>();
    expect(TimeZones.isKnown('UTC'), isTrue);
    // A placeholder in the data, not a place. If this fails after an update
    // of the timezone package, write the new names to the file.
    final app = tz.timeZoneDatabase.locations.keys.toSet()..remove('Factory');
    expect(server.toSet(), app);
  });
}
