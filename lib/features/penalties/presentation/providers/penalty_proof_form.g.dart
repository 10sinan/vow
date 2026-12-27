// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'penalty_proof_form.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The photos that prove a social penalty was done, and sending them (S17).
/// [uid] is who the form belongs to.

@ProviderFor(PenaltyProofForm)
final penaltyProofFormProvider = PenaltyProofFormFamily._();

/// The photos that prove a social penalty was done, and sending them (S17).
/// [uid] is who the form belongs to.
final class PenaltyProofFormProvider
    extends $NotifierProvider<PenaltyProofForm, PenaltyProofState> {
  /// The photos that prove a social penalty was done, and sending them (S17).
  /// [uid] is who the form belongs to.
  PenaltyProofFormProvider._({
    required PenaltyProofFormFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'penaltyProofFormProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$penaltyProofFormHash();

  @override
  String toString() {
    return r'penaltyProofFormProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  PenaltyProofForm create() => PenaltyProofForm();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PenaltyProofState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PenaltyProofState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PenaltyProofFormProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$penaltyProofFormHash() => r'66ff1f73f5fa41ad1ac98167ec39ee8a194ea40a';

/// The photos that prove a social penalty was done, and sending them (S17).
/// [uid] is who the form belongs to.

final class PenaltyProofFormFamily extends $Family
    with
        $ClassFamilyOverride<
          PenaltyProofForm,
          PenaltyProofState,
          PenaltyProofState,
          PenaltyProofState,
          (String, String)
        > {
  PenaltyProofFormFamily._()
    : super(
        retry: null,
        name: r'penaltyProofFormProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The photos that prove a social penalty was done, and sending them (S17).
  /// [uid] is who the form belongs to.

  PenaltyProofFormProvider call(String uid, String penaltyId) =>
      PenaltyProofFormProvider._(argument: (uid, penaltyId), from: this);

  @override
  String toString() => r'penaltyProofFormProvider';
}

/// The photos that prove a social penalty was done, and sending them (S17).
/// [uid] is who the form belongs to.

abstract class _$PenaltyProofForm extends $Notifier<PenaltyProofState> {
  late final _$args = ref.$arg as (String, String);
  String get uid => _$args.$1;
  String get penaltyId => _$args.$2;

  PenaltyProofState build(String uid, String penaltyId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PenaltyProofState, PenaltyProofState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PenaltyProofState, PenaltyProofState>,
              PenaltyProofState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
