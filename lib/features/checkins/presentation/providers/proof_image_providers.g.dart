// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'proof_image_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Belongs to one session: whoever signs in next finds nothing (§8.2).

@ProviderFor(proofImageCache)
final proofImageCacheProvider = ProofImageCacheProvider._();

/// Belongs to one session: whoever signs in next finds nothing (§8.2).

final class ProofImageCacheProvider
    extends
        $FunctionalProvider<ProofImageCache, ProofImageCache, ProofImageCache>
    with $Provider<ProofImageCache> {
  /// Belongs to one session: whoever signs in next finds nothing (§8.2).
  ProofImageCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'proofImageCacheProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$proofImageCacheHash();

  @$internal
  @override
  $ProviderElement<ProofImageCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProofImageCache create(Ref ref) {
    return proofImageCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProofImageCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProofImageCache>(value),
    );
  }
}

String _$proofImageCacheHash() => r'784780d6fbd44aa9ab20e867fd7bd5c768b6c8d0';

/// The photo at [path], read with the rights of the signed-in user (D15).

@ProviderFor(proofImage)
final proofImageProvider = ProofImageFamily._();

/// The photo at [path], read with the rights of the signed-in user (D15).

final class ProofImageProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List>,
          Uint8List,
          FutureOr<Uint8List>
        >
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  /// The photo at [path], read with the rights of the signed-in user (D15).
  ProofImageProvider._({
    required ProofImageFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'proofImageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$proofImageHash();

  @override
  String toString() {
    return r'proofImageProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List> create(Ref ref) {
    final argument = this.argument as String;
    return proofImage(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProofImageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$proofImageHash() => r'62325e361337c82771c8ec373a985bd8d75cfadb';

/// The photo at [path], read with the rights of the signed-in user (D15).

final class ProofImageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List>, String> {
  ProofImageFamily._()
    : super(
        retry: noRetry,
        name: r'proofImageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The photo at [path], read with the rights of the signed-in user (D15).

  ProofImageProvider call(String path) =>
      ProofImageProvider._(argument: path, from: this);

  @override
  String toString() => r'proofImageProvider';
}
