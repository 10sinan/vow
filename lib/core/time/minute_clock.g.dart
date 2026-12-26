// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'minute_clock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The current time, renewed at the start of every minute and when the app
/// comes to the front. Check-in windows and days change on full minutes, so
/// whatever watches this never shows an outdated one.

@ProviderFor(minuteClock)
final minuteClockProvider = MinuteClockProvider._();

/// The current time, renewed at the start of every minute and when the app
/// comes to the front. Check-in windows and days change on full minutes, so
/// whatever watches this never shows an outdated one.

final class MinuteClockProvider
    extends $FunctionalProvider<DateTime, DateTime, DateTime>
    with $Provider<DateTime> {
  /// The current time, renewed at the start of every minute and when the app
  /// comes to the front. Check-in windows and days change on full minutes, so
  /// whatever watches this never shows an outdated one.
  MinuteClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'minuteClockProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$minuteClockHash();

  @$internal
  @override
  $ProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DateTime create(Ref ref) {
    return minuteClock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime>(value),
    );
  }
}

String _$minuteClockHash() => r'0a2fa1ffc46b9c741ecbf516b8b9747610e8ae4b';
