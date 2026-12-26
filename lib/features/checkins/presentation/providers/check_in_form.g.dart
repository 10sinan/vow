// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'check_in_form.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The photos of a check-in that is being written, and sending it (S12).
///
/// Without [original] it is today's check-in of the challenge. Otherwise it
/// changes [original], or adds the proof the moderator asked for; [original]
/// is the version the form was opened with, so its revision is the one the
/// changes are based on (BR-11).

@ProviderFor(CheckInForm)
final checkInFormProvider = CheckInFormFamily._();

/// The photos of a check-in that is being written, and sending it (S12).
///
/// Without [original] it is today's check-in of the challenge. Otherwise it
/// changes [original], or adds the proof the moderator asked for; [original]
/// is the version the form was opened with, so its revision is the one the
/// changes are based on (BR-11).
final class CheckInFormProvider
    extends $NotifierProvider<CheckInForm, CheckInFormState> {
  /// The photos of a check-in that is being written, and sending it (S12).
  ///
  /// Without [original] it is today's check-in of the challenge. Otherwise it
  /// changes [original], or adds the proof the moderator asked for; [original]
  /// is the version the form was opened with, so its revision is the one the
  /// changes are based on (BR-11).
  CheckInFormProvider._({
    required CheckInFormFamily super.from,
    required (String, CheckIn?) super.argument,
  }) : super(
         retry: null,
         name: r'checkInFormProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$checkInFormHash();

  @override
  String toString() {
    return r'checkInFormProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  CheckInForm create() => CheckInForm();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CheckInFormState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CheckInFormState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CheckInFormProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$checkInFormHash() => r'216e5db2357d937992eeab5cdb57a4d9f46228e1';

/// The photos of a check-in that is being written, and sending it (S12).
///
/// Without [original] it is today's check-in of the challenge. Otherwise it
/// changes [original], or adds the proof the moderator asked for; [original]
/// is the version the form was opened with, so its revision is the one the
/// changes are based on (BR-11).

final class CheckInFormFamily extends $Family
    with
        $ClassFamilyOverride<
          CheckInForm,
          CheckInFormState,
          CheckInFormState,
          CheckInFormState,
          (String, CheckIn?)
        > {
  CheckInFormFamily._()
    : super(
        retry: null,
        name: r'checkInFormProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The photos of a check-in that is being written, and sending it (S12).
  ///
  /// Without [original] it is today's check-in of the challenge. Otherwise it
  /// changes [original], or adds the proof the moderator asked for; [original]
  /// is the version the form was opened with, so its revision is the one the
  /// changes are based on (BR-11).

  CheckInFormProvider call(String challengeId, CheckIn? original) =>
      CheckInFormProvider._(argument: (challengeId, original), from: this);

  @override
  String toString() => r'checkInFormProvider';
}

/// The photos of a check-in that is being written, and sending it (S12).
///
/// Without [original] it is today's check-in of the challenge. Otherwise it
/// changes [original], or adds the proof the moderator asked for; [original]
/// is the version the form was opened with, so its revision is the one the
/// changes are based on (BR-11).

abstract class _$CheckInForm extends $Notifier<CheckInFormState> {
  late final _$args = ref.$arg as (String, CheckIn?);
  String get challengeId => _$args.$1;
  CheckIn? get original => _$args.$2;

  CheckInFormState build(String challengeId, CheckIn? original);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CheckInFormState, CheckInFormState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CheckInFormState, CheckInFormState>,
              CheckInFormState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
