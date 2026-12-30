import 'package:flutter_test/flutter_test.dart';
import 'package:vow/app/l10n/gen/app_localizations.dart';
import 'package:vow/features/auth/domain/entities/user_status.dart';

import '../../../helpers/fakes.dart';
import '../../../helpers/pump_app.dart';
import '../../challenges/presentation/challenge_app.dart';

/// `u1` as an admin, next to `mod`, `u2` and `u3`.
FakeUserRepository adminUsers() =>
    usersWithFriends()..current = appUser(role: GlobalRole.admin);

extension AdminApp on WidgetTester {
  /// Starts the whole app with an admin signed in and opens [location].
  Future<AppLocalizations> openAdmin(
    String location,
    Fakes fakes, {
    FakeUserRepository? users,
  }) => openApp(location, fakes, users: users ?? adminUsers());
}
