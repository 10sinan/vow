// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_ins_data_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(checkInRepository)
final checkInRepositoryProvider = CheckInRepositoryProvider._();

final class CheckInRepositoryProvider
    extends
        $FunctionalProvider<
          CheckInRepository,
          CheckInRepository,
          CheckInRepository
        >
    with $Provider<CheckInRepository> {
  CheckInRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'checkInRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$checkInRepositoryHash();

  @$internal
  @override
  $ProviderElement<CheckInRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CheckInRepository create(Ref ref) {
    return checkInRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CheckInRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CheckInRepository>(value),
    );
  }
}

String _$checkInRepositoryHash() => r'5d05b222116287ea4e91fc86a778fa8e7ed908df';

@ProviderFor(proofPhotoRepository)
final proofPhotoRepositoryProvider = ProofPhotoRepositoryProvider._();

final class ProofPhotoRepositoryProvider
    extends
        $FunctionalProvider<
          ProofPhotoRepository,
          ProofPhotoRepository,
          ProofPhotoRepository
        >
    with $Provider<ProofPhotoRepository> {
  ProofPhotoRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'proofPhotoRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$proofPhotoRepositoryHash();

  @$internal
  @override
  $ProviderElement<ProofPhotoRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProofPhotoRepository create(Ref ref) {
    return proofPhotoRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProofPhotoRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProofPhotoRepository>(value),
    );
  }
}

String _$proofPhotoRepositoryHash() =>
    r'56951be0ccd13696288fad4cc9645f79713da7ac';

@ProviderFor(proofPhotoPicker)
final proofPhotoPickerProvider = ProofPhotoPickerProvider._();

final class ProofPhotoPickerProvider
    extends
        $FunctionalProvider<
          ProofPhotoPicker,
          ProofPhotoPicker,
          ProofPhotoPicker
        >
    with $Provider<ProofPhotoPicker> {
  ProofPhotoPickerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'proofPhotoPickerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$proofPhotoPickerHash();

  @$internal
  @override
  $ProviderElement<ProofPhotoPicker> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProofPhotoPicker create(Ref ref) {
    return proofPhotoPicker(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProofPhotoPicker value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProofPhotoPicker>(value),
    );
  }
}

String _$proofPhotoPickerHash() => r'ad51688a49248030c3db11ad509a51c4352d4884';
