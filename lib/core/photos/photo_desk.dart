import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What a photo is taken for.
enum PhotoPurpose { avatar, proof }

/// Who asked for a photo, and for what. `target` names the place it belongs
/// to, if a purpose has more than one.
typedef PhotoRequest = ({
  PhotoPurpose purpose,
  String uid,
  String target,
  ImageSource source,
});

typedef LostPhoto = ({PhotoRequest request, Uint8List bytes});

/// Everything that opens the camera or the gallery goes through here.
///
/// Android may close the app meanwhile. After the restart it hands the photo
/// over once, without saying what it was for, and a private proof must never
/// become a public avatar (modules/checkins-review §11). The request is
/// therefore stored on the device before the camera opens, and the photo only
/// goes to whoever made that request.
class PhotoDesk {
  new(this._picker, this._preferences, this._currentUid);

  static const _key = 'photo_request';

  final ImagePicker _picker;
  final SharedPreferences _preferences;

  /// Who is signed in, once that is known.
  final Future<String?> Function() _currentUid;

  Future<void>? _reading;
  LostPhoto? _lost;

  /// `null` if the user backs out.
  Future<XFile?> pick(
    PhotoRequest request, {
    CameraDevice camera = CameraDevice.rear,
  }) async {
    // Not to mix up an unread photo with the one that is about to be taken.
    await _read();
    await _preferences.setString(
      _key,
      jsonEncode({
        'purpose': request.purpose.name,
        'uid': request.uid,
        'target': request.target,
        'source': request.source.name,
      }),
    );
    try {
      return await _picker.pickImage(
        source: request.source,
        preferredCameraDevice: camera,
        // Otherwise iOS asks for full library access just to read metadata.
        requestFullMetadata: false,
      );
    } finally {
      await _preferences.remove(_key);
    }
  }

  /// Hands over the photo from before the restart, once, if it was meant for
  /// this [purpose], [uid] and [target].
  Future<LostPhoto?> takeLost(
    PhotoPurpose purpose, {
    required String uid,
    String target = '',
  }) async {
    await _read();
    // Nothing is awaited from here on, so only one caller gets it.
    final lost = _lost;
    if (lost == null ||
        lost.request.purpose != purpose ||
        lost.request.uid != uid ||
        lost.request.target != target) {
      return null;
    }
    _lost = null;
    return lost;
  }

  /// Drops the photo, because its session has ended.
  void forget() => _lost = null;

  Future<void> _read() => _reading ??= _readOnce();

  Future<void> _readOnce() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final stored = _preferences.getString(_key);
      await _preferences.remove(_key);
      // Also without a request: what stays there would turn up later.
      final file = (await _picker.retrieveLostData()).file;
      final request = _parse(stored);
      if (file == null || request == null) return;
      if (request.uid != await _currentUid()) return;
      _lost = (request: request, bytes: await file.readAsBytes());
    } on Object catch (e) {
      debugPrint('lost photo not read: ${e.runtimeType}');
    }
  }

  static PhotoRequest? _parse(String? stored) {
    if (stored == null) return null;
    final json = jsonDecode(stored);
    if (json is! Map<String, dynamic>) return null;
    final purpose = PhotoPurpose.values.asNameMap()[json['purpose']];
    final source = ImageSource.values.asNameMap()[json['source']];
    final (uid, target) = (json['uid'], json['target']);
    if (purpose == null ||
        source == null ||
        uid is! String ||
        target is! String) {
      return null;
    }
    return (purpose: purpose, uid: uid, target: target, source: source);
  }
}
