import 'package:vow/app/config/flavor.dart';
import 'package:vow/bootstrap.dart';
import 'package:vow/firebase_options_staging.dart';

Future<void> main() =>
    bootstrap(Flavor.staging, DefaultFirebaseOptions.currentPlatform);
