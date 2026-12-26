import 'package:image_picker/image_picker.dart';
import 'package:vow/core/photos/photo_desk.dart';

/// The [ImagePicker] behind the avatar: photos taken for something else never
/// come out of it.
class AvatarImagePicker extends ImagePicker {
  new(this._desk, this._currentUid);

  final PhotoDesk _desk;

  /// Profile setup asks for a photo too, so this is whoever is signed in.
  final Future<String?> Function() _currentUid;

  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async => await _desk.pick((
    purpose: PhotoPurpose.avatar,
    uid: await _currentUid() ?? '',
    target: '',
    source: source,
  ), camera: preferredCameraDevice);

  @override
  Future<LostDataResponse> retrieveLostData() async {
    // Also asked while signed out: the photo must not wait for the next user.
    final lost = await _desk.takeLost(
      PhotoPurpose.avatar,
      uid: await _currentUid() ?? '',
    );
    return lost == null
        ? LostDataResponse.empty()
        : LostDataResponse(file: XFile.fromData(lost.bytes));
  }
}
