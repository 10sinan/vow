import 'package:vow/app/config/flavor.dart';
import 'package:vow/bootstrap.dart';
import 'package:vow/firebase_options_dev.dart';

Future<void> main() =>
    bootstrap(Flavor.dev, DefaultFirebaseOptions.currentPlatform);
