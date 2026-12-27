// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'streak_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Someone's streak over all challenges, live.

@ProviderFor(globalStreak)
final globalStreakProvider = GlobalStreakFamily._();

/// Someone's streak over all challenges, live.

final class GlobalStreakProvider
    extends
        $FunctionalProvider<
          AsyncValue<GlobalStreak>,
          GlobalStreak,
          Stream<GlobalStreak>
        >
    with $FutureModifier<GlobalStreak>, $StreamProvider<GlobalStreak> {
  /// Someone's streak over all challenges, live.
  GlobalStreakProvider._({
    required GlobalStreakFamily super.from,
    required String super.argument,
  }) : super(
         retry: noRetry,
         name: r'globalStreakProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$globalStreakHash();

  @override
  String toString() {
    return r'globalStreakProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<GlobalStreak> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<GlobalStreak> create(Ref ref) {
    final argument = this.argument as String;
    return globalStreak(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is GlobalStreakProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$globalStreakHash() => r'7122d84bb0c643e997c9db616dabdee56d5253e7';

/// Someone's streak over all challenges, live.

final class GlobalStreakFamily extends $Family
    with $FunctionalFamilyOverride<Stream<GlobalStreak>, String> {
  GlobalStreakFamily._()
    : super(
        retry: noRetry,
        name: r'globalStreakProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Someone's streak over all challenges, live.

  GlobalStreakProvider call(String uid) =>
      GlobalStreakProvider._(argument: uid, from: this);

  @override
  String toString() => r'globalStreakProvider';
}
