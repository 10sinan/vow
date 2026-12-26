// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_desk_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The one place that opens the camera and the gallery.

@ProviderFor(photoDesk)
final photoDeskProvider = PhotoDeskProvider._();

/// The one place that opens the camera and the gallery.

final class PhotoDeskProvider
    extends $FunctionalProvider<PhotoDesk, PhotoDesk, PhotoDesk>
    with $Provider<PhotoDesk> {
  /// The one place that opens the camera and the gallery.
  PhotoDeskProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'photoDeskProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$photoDeskHash();

  @$internal
  @override
  $ProviderElement<PhotoDesk> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhotoDesk create(Ref ref) {
    return photoDesk(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhotoDesk value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhotoDesk>(value),
    );
  }
}

String _$photoDeskHash() => r'28f8be4550e42615533de757b6e645f7f2254719';
