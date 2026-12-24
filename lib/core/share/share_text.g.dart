// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share_text.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Opens the share sheet of the platform with a text.

@ProviderFor(shareText)
final shareTextProvider = ShareTextProvider._();

/// Opens the share sheet of the platform with a text.

final class ShareTextProvider
    extends $FunctionalProvider<ShareText, ShareText, ShareText>
    with $Provider<ShareText> {
  /// Opens the share sheet of the platform with a text.
  ShareTextProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'shareTextProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$shareTextHash();

  @$internal
  @override
  $ProviderElement<ShareText> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShareText create(Ref ref) {
    return shareText(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShareText value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShareText>(value),
    );
  }
}

String _$shareTextHash() => r'3a7b03dbd5b9f8b805225cea8b835b8153be9c74';
