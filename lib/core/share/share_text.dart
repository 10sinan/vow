import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'share_text.g.dart';

typedef ShareText = Future<void> Function(String text);

/// Opens the share sheet of the platform with a text.
@Riverpod(keepAlive: true)
ShareText shareText(Ref ref) => (text) async {
  await SharePlus.instance.share(ShareParams(text: text));
};
